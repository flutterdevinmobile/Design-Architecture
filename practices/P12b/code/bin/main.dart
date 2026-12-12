// P08 · Hotel booking: the P07 API with a Redis cache for the free-room search.
// P12: reads that may be a moment old go to a replica of PostgreSQL.
// P12b: a booking takes a deposit in a second database, and the two commit together or not at all.
// dart run bin/main.dart          -> the API on http://localhost:5080 (first: docker compose up -d)
// dart run bin/main.dart --demo   -> the P06 demo, with the data in lists
// dart run bin/main.dart --race   -> two guests book the same room at the same moment
// HOTEL_CRASH_BETWEEN_PHASES=1 stops the app after a booking's commit decision is written and
// before either database is told (P12b Step 5).
import 'dart:async';
import 'dart:io';

import 'package:hotel_booking/api.dart';
import 'package:hotel_booking/api_cache.dart';
import 'package:hotel_booking/api_commit.dart'
    show Outcome, PostgresDecisionLog, PostgresParticipant, TwoPhaseCommit;
import 'package:hotel_booking/api_reads.dart';
import 'package:hotel_booking/notifications/src/email.dart';
import 'package:hotel_booking/notifications/src/queued.dart';
import 'package:hotel_booking/payments/src/in_memory.dart';
import 'package:hotel_booking/payments/src/postgres.dart';
import 'package:hotel_booking/reservations/reservations.dart';
import 'package:hotel_booking/reservations/src/postgres_idempotency_store.dart';
import 'package:hotel_booking/reservations/src/postgres_store.dart';
import 'package:hotel_booking/reservations/src/store.dart';
import 'package:hotel_booking/rooms/rooms.dart';
import 'package:hotel_booking/rooms/src/catalog.dart';
import 'package:hotel_booking/rooms/src/postgres_catalog.dart';
import 'package:postgres/postgres.dart'
    show
        Connection,
        ConnectionSettings,
        Endpoint,
        PgException,
        Pool,
        PoolSettings,
        Session,
        SslMode;
import 'package:redis/redis.dart' show RedisConnection;
import 'package:shelf/shelf.dart' show Response;
import 'package:shelf/shelf_io.dart';

final r7 = Room('R7', 'Standard');
final r8 = Room('R8', 'Deluxe');
final maya = Guest('Maya', 'maya@example.com');
final omar = Guest('Omar', 'omar@example.com');
final nora = Guest('Nora', 'nora@example.com');

// The wiring: the only app code that imports the src/ files of the modules.
final catalog = InMemoryRoomCatalog([r7, r8]);

DateRange nov(int checkIn, int checkOut) =>
    DateRange(DateTime.utc(2026, 11, checkIn), DateTime.utc(2026, 11, checkOut));

String names(List<Room> rooms) => rooms.map((room) => room.number).join(', ');

// Dart prints booleans as true/false; the course output says True, so the demo spells it out.
String boolText(bool value) => value ? 'True' : 'False';

Future<void> main(List<String> args) async {
  if (args.contains('--race')) {
    await runRace();
  } else if (args.contains('--demo')) {
    await runDemo();
  } else {
    await runApi();
  }
}

Future<void> runApi() async {
  // The wiring for the web app: PostgreSQL, its replica and Redis from docker-compose.yml
  // (HOTEL_DB_PORT, HOTEL_REPLICA_PORT and HOTEL_REDIS_PORT only if 5432, 5433 or 6379 is taken).
  final port = int.parse(Platform.environment['HOTEL_DB_PORT'] ?? '5432');
  final hotel = Endpoint(
      host: 'localhost', port: port, database: 'hotel', username: 'hotel', password: 'hotel');
  // P12b: a statement may wait as long as PostgreSQL makes it wait. package:postgres cancels one
  // after five minutes unless told otherwise, and in Step 5 a booking waits on a promise for as
  // long as you take in psql. It takes no 0 for "never", so the limit is a day.
  const statementLimit = Duration(days: 1);
  final pool = Pool.withEndpoints([hotel],
      settings: PoolSettings(sslMode: SslMode.disable, queryTimeout: statementLimit));
  final rooms = await PostgresRoomCatalog(pool).all();
  // P12: the same tables on the replica, through a second pool: one pool is one database. It
  // connects on the first read, not now, so the app starts even while the replica is down.
  final replicaPort = int.parse(Platform.environment['HOTEL_REPLICA_PORT'] ?? '5433');
  final replica = Pool.withEndpoints([
    Endpoint(
        host: 'localhost',
        port: replicaPort,
        database: 'hotel',
        username: 'hotel',
        password: 'hotel')
  ], settings: PoolSettings(sslMode: SslMode.disable, connectTimeout: const Duration(seconds: 1)));
  // P12: how long a guest's own reads stay on the primary after she writes. It must be far longer
  // than the lag you measured in Step 2; HOTEL_READ_YOUR_WRITES_SECONDS changes it.
  final ownWrites = ReadYourWrites(DateTime.now,
      Duration(seconds: int.parse(Platform.environment['HOTEL_READ_YOUR_WRITES_SECONDS'] ?? '5')));
  // P10: the mail server is slow, and the booking no longer waits for it. HOTEL_EMAIL_SECONDS
  // makes the sender as slow as a real one; the queue is what keeps that out of the request.
  final email = EmailNotificationSender(
      sendSeconds: double.parse(Platform.environment['HOTEL_EMAIL_SECONDS'] ?? '0'));
  final notifications = QueuedNotificationSender(
    email,
    capacity: int.parse(Platform.environment['HOTEL_QUEUE_CAPACITY'] ?? '10'),
    workers: int.parse(Platform.environment['HOTEL_WORKERS'] ?? '1'),
  );
  final stats = Stats();
  final redisPort = int.parse(Platform.environment['HOTEL_REDIS_PORT'] ?? '6379');
  // One connection for the whole app; connecting stops here if Redis is not running.
  final redis = await RedisConnection().connect('localhost', redisPort);
  final cache = AvailabilityCache(RedisKeyValueStore(redis));
  // Step 1 widens the gap between the check and the save, so the race happens on every run.
  final slowStep =
      Duration(milliseconds: (double.parse(Platform.environment['HOTEL_SLOW_STEP'] ?? '0') * 1000).round());

  // P12b: the payments database, a second PostgreSQL that commits on its own. A stopped one must
  // answer at once, so a booking is refused in two seconds rather than hanging (connectTimeout is
  // for connecting; once connected, a statement may wait on a lock, as on the hotel database). Each
  // request that takes a deposit opens a connection of its own and closes it at the end:
  // package:postgres's pool hands out any connection it has not yet seen close, without asking the
  // database first, so after the payments database was stopped and started again - as Step 3
  // does - a pooled connection could fail the next booking.
  final paymentsDatabase = Endpoint(
      host: 'localhost',
      port: int.parse(Platform.environment['HOTEL_PAYMENTS_PORT'] ?? '5434'),
      database: 'payments',
      username: 'hotel',
      password: 'hotel');
  Future<Connection> payments() => Connection.open(paymentsDatabase,
      settings: const ConnectionSettings(
          sslMode: SslMode.disable,
          connectTimeout: Duration(seconds: 2),
          queryTimeout: statementLimit));
  // P12b: the coordinator's own way in to each database. COMMIT PREPARED and the decision never
  // wait for a connection a request is holding - the pool above has one, and a request keeps it
  // until runTx ends, so borrowing it would deadlock the first booking - and nothing connects until
  // it is needed. Each statement gets a fresh connection, so a database that was restarted is
  // simply connected to afresh.
  Future<Connection> hotelCommits() => Connection.open(hotel,
      settings: const ConnectionSettings(sslMode: SslMode.disable, queryTimeout: statementLimit));
  final paymentsCommits = payments;

  // Step 5: the coordinator dies after the decision is written and before anybody is told.
  // exit stops the process at once, the way a crash does: nothing unwinds, no finally block runs,
  // nothing is sent.
  void betweenPhases(String transaction) {
    if (Platform.environment['HOTEL_CRASH_BETWEEN_PHASES'] == '1') {
      print('HOTEL_CRASH_BETWEEN_PHASES: booking-$transaction and payment-$transaction are '
          'prepared and the decision is written; stopping before either database is told.');
      exit(1);
    }
  }

  final coordinator = TwoPhaseCommit(PostgresDecisionLog(hotelCommits), betweenPhases);

  // One request: a fresh store, counted for GET /stats; save what changed at the end. P11 wraps it
  // in one transaction on one pooled connection, shared by the reservations and the idempotency
  // keys, and commits only when the answer is 2xx - so a refused booking leaves no key behind, and
  // a crash midway leaves neither the key nor the booking. runTx rolls back by itself when the work
  // throws.
  // P12b adds a second transaction, in the payments database, begun only when a deposit is
  // taken - so a cancel or a read never needs the payments database. Closing its connection at the
  // end rolls it back, unless it was prepared.
  //
  // The pool has one connection, and a transaction keeps it until the end, so requests to this
  // instance take turns: a second request waits for the first one's COMMIT or ROLLBACK. A second
  // attempt with the same key therefore meets the first one's committed key, never a half-made one.
  Future<Response> unitOfWork(
      FutureOr<Response> Function(BookingService service, IdempotencyStore keys) work) async {
    final deposits = PostgresPaymentService(payments);
    try {
      return await pool.runTx((transaction) async {
        final store = PostgresReservationStore(transaction, rooms);
        final keys = PostgresIdempotencyStore(transaction);
        final answer = await work(
            BookingService(rooms, CountingReservationStore(store, stats), deposits, notifications,
                slowStep: slowStep),
            keys);
        await store.saveChanges();
        if (answer.statusCode < 200 || answer.statusCode >= 300) {
          await transaction.rollback(); // and the payments transaction, if any, when it is closed
          return answer;
        }
        final takenFor = deposits.takenFor;
        // A cancel, or a retry answered from its key: only the hotel database changed, and runTx
        // commits it.
        if (takenFor == null) return answer;
        // P12b: two databases changed. They commit together, or neither does.
        final outcome = await coordinator.commit(takenFor, [
          PostgresParticipant('booking', transaction, hotelCommits),
          PostgresParticipant('payment', deposits.transaction, paymentsCommits),
        ]);
        // Aborted leaves runTx by throwing, the way failed work does. Returning would not do:
        // when the hotel database said no to PREPARE TRANSACTION, runTx throws that refusal once
        // the work returns, and the guest would get a 500.
        if (outcome == Outcome.aborted) throw const NothingBooked();
        // Committed, by COMMIT PREPARED on the coordinator's own connections. PREPARE TRANSACTION
        // ended the request's transaction, so the COMMIT runTx sends now finds nothing open:
        // PostgreSQL answers it with a warning, and the promise is not touched.
        return answer;
      });
    } on NothingBooked {
      return problem(503, 'NotBooked',
          'The two databases could not both promise to commit, so nothing was booked.');
    } finally {
      await deposits.close();
    }
  }

  // P12b: a read never books, so it never takes a deposit. An account book with no accounts in it
  // would decline one if a read ever asked.
  final readsTakeNoDeposits = InMemoryPaymentService({});

  // P12: one read, on the database the API asked for. No transaction and nothing to save: a read
  // changes nothing, so the store is given the pool itself, and each query borrows a connection and
  // hands it straight back.
  Future<Response> readOn(
          Session database, FutureOr<Response> Function(BookingService service) work) async =>
      work(BookingService(
          rooms,
          CountingReservationStore(PostgresReservationStore(database, rooms), stats),
          readsTakeNoDeposits,
          notifications));

  // If the replica fails to answer - stopped, restarting, refusing connections - the read is asked again on
  // the primary, which always has the answer, and Hotel-Read-From says so.
  Future<ReadAnswer> reads(
      ReadFrom wanted, FutureOr<Response> Function(BookingService service) work) async {
    if (wanted == ReadFrom.replica) {
      try {
        return ReadAnswer(await readOn(replica, work), ReadFrom.replica);
      } catch (error) {
        if (!cameFromPostgres(error)) rethrow;
        final reason = error is PgException ? error.message : '$error';
        print('The replica did not answer ($reason); reading from the primary.');
      }
    }
    return ReadAnswer(await readOn(pool, work), ReadFrom.primary);
  }

  // Step 4 starts a second instance with HOTEL_PORT=5081, against the same database.
  final apiPort = int.parse(Platform.environment['HOTEL_PORT'] ?? '5080');
  // P10 Step 6: drain the queue before the worker stops, so a polite shutdown owes nobody an
  // email. Nothing here helps with a killed process: see docs/queue-trace.md.
  ProcessSignal.sigint.watch().listen((_) async {
    print('Draining the notification queue...');
    await notifications.close(drain: true);
    final left = notifications.counts();
    print('Notification worker stopped. accepted=${left.accepted} completed=${left.completed} queued=${left.queued}');
    exit(0);
  });

  await serve(
      createApi(rooms, unitOfWork, reads, ownWrites, stats, cache,
          notificationCounts: notifications.counts),
      'localhost', apiPort);
  print('Listening on http://localhost:$apiPort');
}

Future<void> runDemo() async {
  final store = InMemoryReservationStore();
  final email = EmailNotificationSender();
  final service =
      BookingService(catalog.all(), store, InMemoryPaymentService(startingBalances), email);

  print('Free rooms 12-14 Nov: ${names(await service.findFreeRooms(nov(12, 14)))}');
  print('Maya books R7 12-14 Nov: ${await service.reserve(maya, r7, nov(12, 14))}');
  print('Omar books R7 13-15 Nov: ${await service.reserve(omar, r7, nov(13, 15))}');
  print('Nora books R7 14-16 Nov: ${await service.reserve(nora, r7, nov(14, 16))}');
  print('Omar books R8 15-15 Nov: ${await service.reserve(omar, r8, nov(15, 15))}');
  print('Free rooms 12-14 Nov: ${names(await service.findFreeRooms(nov(12, 14)))}');
  print('Maya cancels R101: ${boolText(await service.cancel('R101'))}');
  print('Free rooms 12-14 Nov: ${names(await service.findFreeRooms(nov(12, 14)))}');
  print('Confirmation emails sent: ${email.sent}');
}

Future<void> runRace() async {
  final store = InMemoryReservationStore();
  // Each request now spends half a second between checking and saving.
  final service = BookingService(
    catalog.all(),
    store,
    InMemoryPaymentService(startingBalances),
    EmailNotificationSender(),
    slowStep: const Duration(milliseconds: 500),
  );
  final stay = nov(12, 14);

  print('Maya and Omar both book R7 for 12-14 Nov at the same moment...');
  final mayaRequest = service.reserve(maya, r7, stay);
  // Omar clicks a moment after Maya
  await Future<void>.delayed(const Duration(milliseconds: 100));
  final omarRequest = service.reserve(omar, r7, stay);
  final results = await Future.wait([mayaRequest, omarRequest]);

  print('Maya: ${results[0]}');
  print('Omar: ${results[1]}');
  final confirmed = store.countConfirmed(r7, stay);
  print('Confirmed reservations for R7 on 12-14 Nov: $confirmed');
  print(
    confirmed > 1
        ? 'Double booking! Both requests checked before either one saved.'
        : 'Only one guest has R7.',
  );
}

// P12: whether a failure came from talking to PostgreSQL. What PostgreSQL refuses, and a connection
// package:postgres loses midway, arrive as a PgException; a connection that cannot be opened at all
// fails with the operating system's SocketException; and a reader still waiting for the pool's
// connection when connectTimeout runs out gets a TimeoutException. Anything else is a bug.
bool cameFromPostgres(Object error) => error is PgException || error is SocketException || error is TimeoutException;

// P12b: how the unit of work leaves runTx when the two databases could not both promise. runTx
// rolls back when the work throws - after an abort nothing is left open to roll back - and
// rethrows what was thrown, so the 503 is answered outside runTx.
class NothingBooked implements Exception {
  const NothingBooked();
}
