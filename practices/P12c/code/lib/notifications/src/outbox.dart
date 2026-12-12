// P12c Step 2: the outbox. The note that somebody still has to be told is written in the booking's
// own transaction, and a relay publishes it to the broker - first publish, then mark it sent.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:postgres/postgres.dart';

import '../notifications.dart';

const confirmedEvent = 'BookingConfirmed';

// SQLSTATE classes that mean the database could not be reached: 08 connection exception, 57 operator
// intervention (shutting down, starting up). The same rule as the card company's.
const unreachableClasses = ['08', '57'];

/// One row of the outbox: what happened, and what the email service needs to write about it.
///
/// payload is the JSON text exactly as PostgreSQL stores it, and travels through the broker
/// unchanged.
class Note {
  const Note(this.id, this.event, this.reservationId, this.payload);

  final int id;
  final String event;
  final String reservationId;
  final String payload;

  Confirmation confirmation() {
    final fields = jsonDecode(payload) as Map<String, dynamic>;
    return Confirmation(reservationId, fields['guestEmail'] as String, fields['room'] as String,
        _dayOf(fields['checkIn'] as String), _dayOf(fields['checkOut'] as String));
  }
}

/// Keeps the NotificationSender promise by writing a row, not by sending anything.
///
/// It writes on the session it is given - the booking's own - so the note and the booking commit
/// together or not at all. There is no try/catch here on purpose: a note that cannot be written must
/// fail the booking, or the booking would commit with nothing remembering that an email is owed.
class OutboxNotificationSender implements NotificationSender {
  OutboxNotificationSender(this._db);

  final Session _db;

  @override
  Future<void> sendConfirmation(Confirmation confirmation) async {
    await _db.execute(
        Sql.named('INSERT INTO outbox (event, reservation_id, payload) '
            'VALUES (@event, @id, @payload:jsonb)'),
        parameters: {
          'event': confirmedEvent,
          'id': confirmation.reservationId,
          'payload': {
            'reservationId': confirmation.reservationId,
            'guestEmail': confirmation.guestEmail,
            'room': confirmation.roomNumber,
            'checkIn': _textOf(confirmation.checkIn),
            'checkOut': _textOf(confirmation.checkOut),
          },
        });
  }
}

/// One pass of the relay over the outbox table, inside one transaction.
abstract interface class Outbox {
  FutureOr<Note?> lockNextUnsent();

  FutureOr<void> markSent(int noteId);
}

/// Where the relay publishes. publish throws [BrokerUnavailable] when the broker cannot be reached;
/// reconnect drops the connection, so the next call opens a new one, and never throws.
abstract interface class Publisher {
  FutureOr<void> publish(Note note);

  FutureOr<void> reconnect();
}

/// The broker did not answer: no connection could be opened, it broke, or no reply came within the
/// timeout. A reply the broker did give - an error such as NOGROUP - is not this.
class BrokerUnavailable implements Exception {
  BrokerUnavailable(this.cause);

  final Object cause;

  @override
  String toString() => 'BrokerUnavailable: $cause';
}

/// Publishes the oldest unsent note, then marks it sent. False when there was none.
///
/// The order is the whole point. Marking first and crashing would lose the note for ever; publishing
/// first and crashing only sends it twice - and the email service skips a note it has already
/// handled. beforeMark is where Step 2's crash switch stops the app.
Future<bool> relayOne(Outbox outbox, Publisher broker, void Function(int noteId) beforeMark) async {
  final note = await outbox.lockNextUnsent();
  if (note == null) return false;
  await broker.publish(note); // 1. tell the broker
  beforeMark(note.id);
  await outbox.markSent(note.id); // 2. only then write down that it was told
  return true;
}

/// The relay's view of the outbox table for one pass: one transaction, one note.
class PostgresOutbox implements Outbox {
  PostgresOutbox(this._db);

  final Session _db;

  @override
  Future<Note?> lockNextUnsent() async {
    // FOR UPDATE SKIP LOCKED: the row stays locked until this pass commits, and a second relay (a
    // second app instance) skips it instead of publishing it at the same moment.
    final rows = await _db.execute('SELECT id, event, reservation_id, payload::text FROM outbox '
        'WHERE NOT sent ORDER BY id LIMIT 1 FOR UPDATE SKIP LOCKED');
    if (rows.isEmpty) return null;
    final [id, event, reservationId, payload] = rows.first;
    return Note(id as int, event as String, reservationId as String, payload as String);
  }

  @override
  Future<void> markSent(int noteId) async {
    await _db.execute(Sql.named('UPDATE outbox SET sent = true WHERE id = @id'),
        parameters: {'id': noteId});
  }
}

/// Runs relayOne every 200 ms on its own connection, for as long as the app runs.
///
/// A relay that stopped at its first error would be the lost email again, so an error is printed
/// and the next pass simply tries again.
class OutboxRelay {
  // database is the relay's own pool of one hotel connection - never the one a request holds.
  OutboxRelay(this._database, this._broker, this._beforeMark);

  final SessionExecutor _database;
  final Publisher _broker;
  final void Function(int noteId) _beforeMark;

  // Started, not awaited: the loop runs beside the requests until the process ends.
  void start() => unawaited(_run());

  Future<bool> passOnce() => _database.runTx(
      (transaction) => relayOne(PostgresOutbox(transaction), _broker, _beforeMark));

  Future<void> _run() async {
    var failing = false;
    while (true) {
      final bool published;
      try {
        published = await passOnce();
      } catch (error) {
        // The loop's own boundary: every failure is caught here, so the relay never dies.
        // Said once, not every second: the relay keeps trying quietly until it works again.
        if (!failing) print('Relay: ${describe(error)} - trying again every second.');
        failing = true;
        await _broker.reconnect();
        await Future<void>.delayed(const Duration(seconds: 1));
        continue;
      }
      if (failing) {
        print('Relay: publishing again.');
        failing = false;
      }
      if (!published) {
        // Nothing to send; after a note, look again at once.
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
  }
}

/// What went wrong, in words that are the same in every course language.
///
/// A broker or a database that cannot be reached is named plainly - the drivers' own messages differ
/// from language to language and come in the laptop's language. Anything else is a real fault, and
/// its own message is shown on one line, so a missing table still says which table.
String describe(Object error) {
  if (error is BrokerUnavailable) return 'the broker did not answer';
  if (_databaseDidNotAnswer(error)) return 'the hotel database did not answer';
  final oneLine = '$error'.split(RegExp(r'\s+')).where((word) => word.isNotEmpty).join(' ');
  return oneLine.length > 200 ? oneLine.substring(0, 200) : oneLine;
}

// No SQLSTATE - a connection that could not be opened, broke, or did not start in time - or a
// SQLSTATE of class 08 or 57. A SocketException or a TimeoutException here is the hotel database's:
// the broker's own become BrokerUnavailable in broker.dart.
bool _databaseDidNotAnswer(Object error) => switch (error) {
      ServerException(:final code) =>
        code == null || unreachableClasses.contains(code.substring(0, 2)),
      PgException() || SocketException() || TimeoutException() => true,
      _ => false,
    };

// A date as the payload writes it: 2026-11-12.
String _textOf(DateTime day) => day.toIso8601String().substring(0, 10);

// The payload's date back as the midnight UTC the rest of the app uses for a day.
DateTime _dayOf(String text) => DateTime.parse('${text}T00:00:00Z');
