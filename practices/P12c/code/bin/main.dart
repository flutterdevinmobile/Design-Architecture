// P08 · Hotel booking: the P07 API with a Redis cache for the free-room search.
// P12: reads that may be a moment old go to a replica of PostgreSQL.
// P12c: the confirmation is a row in the booking's own transaction (the outbox); a relay publishes it
// to the broker and the email service sends it and records the note's id, so a repeat is skipped. A
// booking is a saga: hold the room, take the deposit from the card company, confirm - and make amends
// when a later step is refused.
// dart run bin/main.dart          -> the API on http://localhost:5080 (first: docker compose up -d)
// dart run bin/main.dart --demo   -> the P06 demo, with the data in lists
// dart run bin/main.dart --race   -> two guests book the same room at the same moment
// HOTEL_CRASH_BEFORE_MARK=1 stops the app after the relay has published a note and before it marks
// it sent (P12c Step 2).
// HOTEL_CRASH_AFTER_CHARGE=1 stops the app after the card company has taken a deposit and before the
// saga writes that down (P12c Step 4).
import 'dart:async';
import 'dart:io';

import 'package:hotel_booking/api.dart';
import 'package:hotel_booking/api_cache.dart';
import 'package:hotel_booking/api_reads.dart';
import 'package:hotel_booking/api_saga.dart';
import 'package:hotel_booking/notifications/notifications.dart';
import 'package:hotel_booking/notifications/src/broker.dart';
import 'package:hotel_booking/notifications/src/email.dart';
import 'package:hotel_booking/notifications/src/email_service.dart';
import 'package:hotel_booking/notifications/src/outbox.dart';
import 'package:hotel_booking/payments/src/in_memory.dart';
import 'package:hotel_booking/payments/src/postgres.dart';
import 'package:hotel_booking/reservations/reservations.dart';
import 'package:hotel_booking/reservations/src/idempotency_store.dart';
import 'package:hotel_booking/reservations/src/postgres_idempotency_store.dart';
import 'package:hotel_booking/reservations/src/postgres_store.dart';
import 'package:hotel_booking/reservations/src/store.dart';
import 'package:hotel_booking/rooms/rooms.dart';
import 'package:hotel_booking/rooms/src/catalog.dart';
import 'package:hotel_booking/rooms/src/front_desk.dart';
import 'package:hotel_booking/rooms/src/postgres_catalog.dart';
import 'package:hotel_booking/rooms/src/postgres_front_desk.dart';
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
  // after five minutes unless told otherwise, and a booking may wait on a row lock - a card held by
  // somebody else - for as long as that lasts. It takes no 0 for "never", so the limit is a day.
  const statementLimit = Duration(days: 1);
  // The requests' pool. It has one connection, and a transaction keeps it until the end, so the
  // requests to this instance take turns at the hotel database.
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
  // P10: the mail server is slow, and the booking does not wait for it. HOTEL_EMAIL_SECONDS makes
  // the sender as slow as a real one. From P12c the email service calls it, not the booking.
  final email = EmailNotificationSender(
      sendSeconds: double.parse(Platform.environment['HOTEL_EMAIL_SECONDS'] ?? '0'));
  final stats = Stats();
  final redisPort = int.parse(Platform.environment['HOTEL_REDIS_PORT'] ?? '6379');
  // P12c: a cache that stops answering fails within 2 seconds and is not retried, as the broker does,
  // so a booking never waits long for the search cache. One connection for the whole app, opened
  // again after a failure, so a cache that was restarted is found again.
  final cacheStore = RedisKeyValueStore('localhost', redisPort);
  await cacheStore.ping(); // stop here if Redis is not running
  final cache = AvailabilityCache(cacheStore);
  // Step 1 widens the gap between the check and the save, so the race happens on every run.
  final slowStep =
      Duration(milliseconds: (double.parse(Platform.environment['HOTEL_SLOW_STEP'] ?? '0') * 1000).round());

  // P12c: a pool of one connection to the hotel database for one of the app's own jobs - the relay,
  // the email service, the recovery at start - so none of them ever waits for the connection a
  // request is holding, and no request waits for theirs.
  Pool<void> ownPool() => Pool.withEndpoints([hotel],
      settings: PoolSettings(sslMode: SslMode.disable, queryTimeout: statementLimit));

  // P12c Step 2: the relay and the email service, each on its own connections - one to the hotel
  // database, one to the broker. The broker file gives the broker two seconds for anything and
  // retries nothing: a broker that is down shows up in their own loops, which say so once and try
  // every second.
  final brokerPort = int.parse(Platform.environment['HOTEL_BROKER_PORT'] ?? '6380');

  // Step 2: the relay dies after the broker has the note and before the outbox says so. exit stops
  // the process at once, the way a crash does: nothing unwinds, no finally block runs.
  void beforeMark(int noteId) {
    if (Platform.environment['HOTEL_CRASH_BEFORE_MARK'] == '1') {
      print('HOTEL_CRASH_BEFORE_MARK: note $noteId is published and not marked sent - stopping now.');
      exit(1);
    }
  }

  final relay = OutboxRelay(ownPool(), RedisStreamBroker('localhost', brokerPort), beforeMark);
  final emails = EmailService(ownPool(), RedisStreamBroker('localhost', brokerPort), email);

  // P12c Step 3: the card company's database. A stopped one must answer at once, so a booking is
  // refused in two seconds rather than hanging (connectTimeout is for connecting; once connected, a
  // statement may wait on a lock, as on the hotel database).
  final paymentsDatabase = Endpoint(
      host: 'localhost',
      port: int.parse(Platform.environment['HOTEL_PAYMENTS_PORT'] ?? '5434'),
      database: 'payments',
      username: 'hotel',
      password: 'hotel');
  final card = PostgresCardCompany(() => Connection.open(paymentsDatabase,
      settings: const ConnectionSettings(
          sslMode: SslMode.disable,
          connectTimeout: Duration(seconds: 2),
          queryTimeout: statementLimit)));

  // P12c: one step of the saga is one hotel transaction - the reservations, the keys and saga_runs
  // on one session. It commits when work returns; an exception rolls everything back. A step holds a
  // connection only inside its own transaction, never across a call to the card company.
  Hotel hotelOn(Pool<void> database) {
    Future<T> hotelWork<T>(FutureOr<T> Function(HotelWork work) work) =>
        database.runTx((transaction) async {
          final store = PostgresReservationStore(transaction, rooms);
          final service = BookingService(rooms, CountingReservationStore(store, stats),
              PostgresFrontDesk(transaction), OutboxNotificationSender(transaction),
              slowStep: slowStep);
          final done = await work(
              HotelWork(service, PostgresIdempotencyStore(transaction), PostgresSagaLog(transaction)));
          await store.saveChanges();
          return done;
        });
    return hotelWork;
  }

  // Step 4: the card company has taken the money, and the saga has not written it down yet.
  void afterCharge(String chargeRequest) {
    if (Platform.environment['HOTEL_CRASH_AFTER_CHARGE'] == '1') {
      print('HOTEL_CRASH_AFTER_CHARGE: $chargeRequest is charged and the run still says '
          'room_reserved - stopping now.');
      exit(1);
    }
  }

  // P12c: the search cache must not decide a booking. A cache that cannot be reached is said once per
  // step and skipped: the answer it could not clear expires by itself within 30 seconds.
  Future<void> roomsChanged() async {
    try {
      await cache.invalidate();
    } on CacheUnavailable {
      print('Search cache: not cleared - a search can be up to 30 seconds old.');
    }
  }

  final saga =
      BookingSaga(hotelOn(pool), card, afterCharge: afterCharge, roomsChanged: roomsChanged);

  // A cancel or a special request: one hotel transaction, committed when work returns - so a 409
  // EditClash keeps the clash it wrote down. runTx rolls back by itself when the work throws.
  Future<Response> unitOfWork(
          FutureOr<Response> Function(BookingService service, IdempotencyStore keys) work) =>
      pool.runTx((transaction) async {
        final store = PostgresReservationStore(transaction, rooms);
        final answer = await work(
            BookingService(rooms, CountingReservationStore(store, stats),
                PostgresFrontDesk(transaction), OutboxNotificationSender(transaction)),
            PostgresIdempotencyStore(transaction));
        await store.saveChanges();
        return answer;
      });

  // P12: one read, on the database the API asked for. No transaction and nothing to save: a read
  // changes nothing, so the store is given the pool itself, and each query borrows a connection and
  // hands it straight back.
  Future<Response> readOn(
          Session database, FutureOr<Response> Function(BookingService service) work) async =>
      work(BookingService(
          rooms,
          CountingReservationStore(PostgresReservationStore(database, rooms), stats),
          PostgresFrontDesk(database),
          OutboxNotificationSender(database)));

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

  // P12c Step 4: before the app takes a single request, every booking a crash left halfway is carried
  // on from what saga_runs says - the same code a request runs, so a resumed charge is the same
  // charge. It runs on a pool of its own, closed when it is done.
  final recovery = ownPool();
  final resumed = await BookingSaga(hotelOn(recovery), card,
          afterCharge: afterCharge, roomsChanged: roomsChanged)
      .resumeUnfinished();
  await recovery.close();
  for (final (reservationId, found, ended) in resumed) {
    print('Recovery: $reservationId was ${found.value}, now ${ended.value}.');
  }

  relay.start();
  emails.start();

  // Step 4 of P09 starts a second instance with HOTEL_PORT=5081, against the same database.
  final apiPort = int.parse(Platform.environment['HOTEL_PORT'] ?? '5080');
  // P12c: the queue in memory is gone, so its four counters on GET /stats stay 0 (deprecated in the
  // contract). The emails table is the record of what was sent now. Nothing is drained when the app
  // stops either: what is owed is in the outbox, and survives the stop.
  await serve(
      createApi(rooms, saga, unitOfWork, reads, ownWrites, stats, cache,
          notificationCounts: () => const NotificationCounts(0, 0, 0, 0)),
      'localhost',
      apiPort);
  print('Listening on http://localhost:$apiPort');
}

// P12c: the same saga on lists and maps. Nothing is a transaction in memory, so the work simply
// runs; the demo and the race have no crash to recover from.
BookingSaga inMemorySaga(BookingService service) {
  final keys = InMemoryIdempotencyStore();
  final runs = InMemorySagaLog();
  Future<T> hotelWork<T>(FutureOr<T> Function(HotelWork work) work) async =>
      work(HotelWork(service, keys, runs));
  return BookingSaga(hotelWork, InMemoryCardCompany(startingBalances));
}

Future<void> runDemo() async {
  final store = InMemoryReservationStore();
  final email = EmailNotificationSender();
  final service = BookingService(catalog.all(), store, InMemoryFrontDesk(), email);
  final saga = inMemorySaga(service);

  print('Free rooms 12-14 Nov: ${names(await service.findFreeRooms(nov(12, 14)))}');
  print('Maya books R7 12-14 Nov: ${await saga.book(maya, r7, nov(12, 14))}');
  print('Omar books R7 13-15 Nov: ${await saga.book(omar, r7, nov(13, 15))}');
  print('Nora books R7 14-16 Nov: ${await saga.book(nora, r7, nov(14, 16))}');
  print('Omar books R8 15-15 Nov: ${await saga.book(omar, r8, nov(15, 15))}');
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
    InMemoryFrontDesk(),
    EmailNotificationSender(),
    slowStep: const Duration(milliseconds: 500),
  );
  final saga = inMemorySaga(service);
  final stay = nov(12, 14);

  print('Maya and Omar both book R7 for 12-14 Nov at the same moment...');
  final mayaRequest = saga.book(maya, r7, stay);
  // Omar clicks a moment after Maya
  await Future<void>.delayed(const Duration(milliseconds: 100));
  final omarRequest = saga.book(omar, r7, stay);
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
