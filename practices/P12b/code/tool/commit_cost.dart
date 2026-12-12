// P12b Step 4: what two-phase commit costs on your laptop.
//
// The same small job - one row in the hotel database, one row in the payments database - done 200 times
// each way, on scratch tables of its own:
//
//   one after the other   INSERT, COMMIT in the hotel database; then INSERT, COMMIT in payments
//   two-phase commit      INSERT in both; PREPARE TRANSACTION in both; the decision row;
//                         COMMIT PREPARED in both
//
// The two ways take turns, so a laptop that slows down halfway slows both alike. The first 20 of each
// are a warm-up and are not counted. The scratch tables are dropped at the end; the hotel's own tables
// are never touched.
//
//   dart run tool/commit_cost.dart   (HOTEL_DB_PORT and HOTEL_PAYMENTS_PORT if 5432 or 5434 is taken)
import 'dart:io';

import 'package:postgres/postgres.dart';

const rounds = 200;
const warmUp = 20;

// One way of doing the job, given both connections and the job's number.
typedef Way = Future<void> Function(Connection hotel, Connection payments, int job);

// A plain connection, outside any transaction of package:postgres's own: every statement goes to
// the server as written, BEGIN and COMMIT included, so what is timed is exactly the SQL below and
// nothing the driver adds.
Future<Connection> connect(String portVariable, String defaultPort, String database) =>
    Connection.open(
        Endpoint(
            host: 'localhost',
            port: int.parse(Platform.environment[portVariable] ?? defaultPort),
            database: database,
            username: 'hotel',
            password: 'hotel'),
        settings: const ConnectionSettings(sslMode: SslMode.disable));

Future<void> oneAfterTheOther(Connection hotel, Connection payments, int job) async {
  await hotel.execute('BEGIN');
  await hotel.execute(Sql.named('INSERT INTO cost_bookings VALUES (@job)'),
      parameters: {'job': job});
  await hotel.execute('COMMIT');
  await payments.execute('BEGIN');
  await payments.execute(Sql.named('INSERT INTO cost_payments VALUES (@job)'),
      parameters: {'job': job});
  await payments.execute('COMMIT');
}

Future<void> twoPhase(Connection hotel, Connection payments, int job) async {
  await hotel.execute('BEGIN');
  await hotel.execute(Sql.named('INSERT INTO cost_bookings VALUES (@job)'),
      parameters: {'job': job});
  await hotel.execute("PREPARE TRANSACTION 'cost-booking-$job'");
  await payments.execute('BEGIN');
  await payments.execute(Sql.named('INSERT INTO cost_payments VALUES (@job)'),
      parameters: {'job': job});
  await payments.execute("PREPARE TRANSACTION 'cost-payment-$job'");
  await hotel.execute(Sql.named("INSERT INTO cost_decisions VALUES (@job, 'commit')"),
      parameters: {'job': job});
  await hotel.execute("COMMIT PREPARED 'cost-booking-$job'");
  await payments.execute("COMMIT PREPARED 'cost-payment-$job'");
}

// A run that was stopped halfway can leave a promise behind, and a promise holds its table: the
// DROP TABLE below would wait for it forever. Undo any the last run left.
Future<void> forgetOldRuns(Connection connection) async {
  final rows =
      await connection.execute("SELECT gid FROM pg_prepared_xacts WHERE gid LIKE 'cost-%'");
  for (final [gid] in rows) {
    await connection.execute("ROLLBACK PREPARED '$gid'");
  }
}

// The median and the 95th percentile: the time 190 of the 200 jobs stayed under.
({double median, double slow}) summary(List<double> milliseconds) {
  final ordered = [...milliseconds]..sort();
  final middle = ordered.length ~/ 2;
  return (
    median: (ordered[middle - 1] + ordered[middle]) / 2,
    slow: ordered[ordered.length * 95 ~/ 100 - 1],
  );
}

Future<void> main() async {
  final hotel = await connect('HOTEL_DB_PORT', '5432', 'hotel');
  final payments = await connect('HOTEL_PAYMENTS_PORT', '5434', 'payments');
  await forgetOldRuns(hotel);
  await forgetOldRuns(payments);
  await hotel.execute('DROP TABLE IF EXISTS cost_bookings, cost_decisions');
  await hotel.execute('CREATE TABLE cost_bookings (id int PRIMARY KEY)');
  await hotel.execute('CREATE TABLE cost_decisions (id int PRIMARY KEY, decision text NOT NULL)');
  await payments.execute('DROP TABLE IF EXISTS cost_payments');
  await payments.execute('CREATE TABLE cost_payments (id int PRIMARY KEY)');

  final ways = <String, Way>{'one after the other': oneAfterTheOther, 'two-phase commit': twoPhase};
  // Milliseconds, one list per way.
  final timings = {for (final name in ways.keys) name: <double>[]};
  var job = 0;
  for (var turn = 0; turn < warmUp + rounds; turn++) {
    for (final MapEntry(key: name, value: run) in ways.entries) {
      job++;
      final watch = Stopwatch()..start();
      await run(hotel, payments, job);
      if (turn >= warmUp) timings[name]!.add(watch.elapsedMicroseconds / 1000);
    }
  }

  await hotel.execute('DROP TABLE cost_bookings, cost_decisions');
  await payments.execute('DROP TABLE cost_payments');
  await hotel.close();
  await payments.close();

  print('Booking and deposit, $rounds times each way, after $warmUp to warm up:');
  final medians = <String, double>{};
  for (final MapEntry(key: name, value: milliseconds) in timings.entries) {
    final (:median, :slow) = summary(milliseconds);
    medians[name] = median;
    print('  ${name.padRight(20)}  median ${median.toStringAsFixed(1)} ms   '
        '95th percentile ${slow.toStringAsFixed(1)} ms');
  }
  final extra = medians['two-phase commit']! - medians['one after the other']!;
  print('Two-phase commit adds ${extra.toStringAsFixed(1)} ms to the median booking.');
}
