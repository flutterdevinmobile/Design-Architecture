// P12c Step 2: the outbox, the relay and the email service, with the database and the broker replaced
// by lists - so the order of publish and mark, and what a second delivery does, can be checked
// without Docker.
// Run them with the other tests from the hotel-booking folder:  dart test
import 'package:hotel_booking/notifications/notifications.dart';
import 'package:hotel_booking/notifications/src/broker.dart';
import 'package:hotel_booking/notifications/src/email_service.dart';
import 'package:hotel_booking/notifications/src/outbox.dart';
import 'package:test/test.dart';

// As PostgreSQL writes a jsonb value back: keys in its own order, a space after each colon and comma.
const payload = '{"room": "R7", "checkIn": "2026-11-12", "checkOut": "2026-11-14", '
    '"guestEmail": "maya@example.com", "reservationId": "R101"}';

// The outbox table as a list. events records every call, in order, so a test can read the order.
class ListOutbox implements Outbox {
  ListOutbox(this.events);

  final List<String> events;
  final List<Note> notes = [const Note(9001, confirmedEvent, 'R101', payload)];
  final Set<int> sent = {};

  @override
  Note? lockNextUnsent() => notes.where((note) => !sent.contains(note.id)).firstOrNull;

  @override
  void markSent(int noteId) {
    events.add('mark $noteId');
    sent.add(noteId);
  }
}

class ListBroker implements Publisher {
  ListBroker(this.events);

  final List<String> events;
  final List<int> published = [];

  @override
  void publish(Note note) {
    events.add('publish ${note.id}');
    published.add(note.id);
  }

  @override
  void reconnect() {}
}

// Stands in for the process dying: nothing after it runs.
class Crash implements Exception {
  Crash(this.message);

  final String message;
}

void crash(int noteId) => throw Crash('stopped after publishing note $noteId');

class SetEmailLog implements EmailLog {
  final Set<int> handled = {};

  // A set answers whether the note id was new to it - the primary key's answer.
  @override
  bool record(int noteId, String reservationId) => handled.add(noteId);
}

class CountingSender implements NotificationSender {
  int sent = 0;

  @override
  void sendConfirmation(Confirmation confirmation) => sent++;
}

void main() {
  test('the relay publishes a note before it marks it sent', () async {
    final events = <String>[];
    final outbox = ListOutbox(events);
    final broker = ListBroker(events);

    expect(await relayOne(outbox, broker, (noteId) {}), isTrue);
    expect(await relayOne(outbox, broker, (noteId) {}), isFalse, reason: 'nothing left to send');

    expect(events, ['publish 9001', 'mark 9001']);
  });

  test('a relay that dies before marking publishes the note again', () async {
    final events = <String>[];
    final outbox = ListOutbox(events);
    final broker = ListBroker(events);

    // Published, then the process dies.
    await expectLater(relayOne(outbox, broker, crash), throwsA(isA<Crash>()));
    await relayOne(outbox, broker, (noteId) {}); // the restarted relay finds it unsent

    expect(broker.published, [9001, 9001], reason: 'at least once: the note went out twice');
    expect(outbox.sent, {9001});
  });

  test('a note handed over twice sends one email', () async {
    final emails = SetEmailLog();
    final sender = CountingSender();
    const note = Note(9001, confirmedEvent, 'R101', payload);

    final first = await handle(const Delivery('1796038504950-0', note), emails, sender);
    // The same note, in a second entry.
    final second = await handle(const Delivery('1796038505152-0', note), emails, sender);

    expect((first, second), (true, false));
    expect(sender.sent, 1);
  });
}
