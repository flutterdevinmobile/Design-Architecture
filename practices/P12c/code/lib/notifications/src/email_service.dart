// P12c Step 2: the email service. It reads notes from the broker and records the id of every note it
// emails, so a note handed over twice is emailed once - unless the service stops between sending that
// email and recording it.
import 'dart:async';

import 'package:postgres/postgres.dart';

import '../notifications.dart';
import 'broker.dart';
import 'outbox.dart';

/// The email service's own record of the notes it has acted on - its inbox.
abstract interface class EmailLog {
  /// True the first time this note id is recorded, false every time after.
  FutureOr<bool> record(int noteId, String reservationId);
}

/// Sends the note's email unless this note was handled before. True if an email went out.
///
/// The note id decides, not the broker's entry id: a note the relay published twice arrives as two
/// entries with one note id, and must still be one email.
Future<bool> handle(Delivery delivery, EmailLog emails, NotificationSender sender) async {
  final note = delivery.note;
  if (!await emails.record(note.id, note.reservationId)) {
    print('Note ${note.id} again: already handled, no second email.');
    return false;
  }
  await sender.sendConfirmation(note.confirmation());
  print('Email for ${note.reservationId} sent (note ${note.id}).');
  return true;
}

/// The emails table, on one transaction of the email service's own connection.
class PostgresEmailLog implements EmailLog {
  PostgresEmailLog(this._db);

  final Session _db;

  @override
  Future<bool> record(int noteId, String reservationId) async {
    // The primary key answers: a row comes back only if this note id was not there yet.
    final rows = await _db.execute(
        Sql.named('INSERT INTO emails (note_id, reservation_id) VALUES (@note, @reservation) '
            'ON CONFLICT (note_id) DO NOTHING RETURNING note_id'),
        parameters: {'note': noteId, 'reservation': reservationId});
    return rows.isNotEmpty;
  }
}

/// Reads the broker every 200 ms on its own connections, for as long as the app runs.
class EmailService {
  // database is the email service's own pool of one hotel connection - never the one a request
  // holds - and broker its own connection to the broker.
  EmailService(this._database, this._broker, this._sender);

  final SessionExecutor _database;
  final RedisStreamBroker _broker;
  final NotificationSender _sender;

  // Started, not awaited: the loop runs beside the requests until the process ends.
  void start() => unawaited(_run());

  Future<int> passOnce() async {
    var handled = 0;
    for (final delivery in await _broker.read()) {
      await _database.runTx(
          (transaction) => handle(delivery, PostgresEmailLog(transaction), _sender));
      // Acknowledged only after the commit. Killed before this line, the note stays pending with
      // the broker and is handed back after the restart - and the emails table, not the broker,
      // decides whether that means a second email.
      await _broker.acknowledge(delivery);
      handled++;
    }
    return handled;
  }

  Future<void> _run() async {
    var failing = false;
    var ready = false;
    while (true) {
      final int handled;
      try {
        if (!ready) {
          await _broker.ensureGroup();
          ready = true;
        }
        handled = await passOnce();
      } catch (error) {
        // The loop's own boundary: every failure is caught here, so the email service never dies.
        if (!failing) print('Email service: ${describe(error)} - trying again every second.');
        failing = true;
        ready = false;
        await _broker.reconnect();
        await Future<void>.delayed(const Duration(seconds: 1));
        continue;
      }
      if (failing) {
        print('Email service: reading again.');
        failing = false;
      }
      if (handled == 0) await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }
}
