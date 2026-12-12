// P12c Step 2: the message broker - Redis Streams, on the broker service in docker-compose.yml.
//
// A stream is a log with acknowledgements. Every note published stays in it; a reader is handed the
// notes it has not been handed yet; and a note handed over but never acknowledged is handed back when
// the same reader asks again from the start - which is what saves an email whose reader was killed.
import 'dart:async';
import 'dart:io';

import 'package:redis/redis.dart';

import 'outbox.dart';

const stream = 'notes';
const group = 'email'; // one group per kind of reader; today the email service is the only one
// A fixed name: after a restart this reader is handed back what it never acknowledged.
const consumer = 'hotel';

// The longest the broker is given to connect, and to answer one command. package:redis has no
// timeouts and no retries of its own, so a broker that is down shows up here, at once, in the relay's
// and the email service's own loops - which say so once and try every second.
const brokerTimeout = Duration(seconds: 2);

/// One note as the broker handed it over. entryId is the broker's id for this copy: a note published
/// twice is two entries carrying the same note id.
class Delivery {
  const Delivery(this.entryId, this.note);

  final String entryId;
  final Note note;
}

/// Publish, read and acknowledge, and nothing else: the only file that knows the broker is Redis.
class RedisStreamBroker implements Publisher {
  // Where the broker is. Nothing connects until the first command, so the app starts even while the
  // broker is down.
  RedisStreamBroker(this._host, this._port);

  final String _host;
  final int _port;
  Command? _redis; // the open connection; null before the first command and after reconnect

  Future<void> ensureGroup() async {
    // From id 0, so notes published before the email service first started are read too. The group
    // already existing is the normal case after the first start.
    try {
      await _send(['XGROUP', 'CREATE', stream, group, '0', 'MKSTREAM']);
    } on RedisError catch (error) {
      if (!error.e.startsWith('BUSYGROUP')) rethrow;
    }
  }

  @override
  Future<void> publish(Note note) async {
    // With appendfsync always, XADD answers only once the note is on the broker's disk.
    await _send(['XADD', stream, '*', 'note', '${note.id}', 'event', note.event, 'reservation',
        note.reservationId, 'payload', note.payload]);
  }

  Future<List<Delivery>> read() async {
    // This reader's own unacknowledged notes first (id 0), then new ones (">"). No BLOCK: the email
    // service asks again every 200 ms, which every course language can do the same way.
    for (final start in ['0', '>']) {
      final deliveries = deliveriesIn(await _send(
          ['XREADGROUP', 'GROUP', group, consumer, 'COUNT', '10', 'STREAMS', stream, start]));
      if (deliveries.isNotEmpty) return deliveries;
    }
    return [];
  }

  Future<void> acknowledge(Delivery delivery) async {
    await _send(['XACK', stream, group, delivery.entryId]);
  }

  /// After any error: drop the connection, so the next command opens a new one and a broker that was
  /// restarted is simply connected to afresh. Never throws.
  @override
  Future<void> reconnect() async {
    final old = _redis;
    _redis = null;
    if (old == null) return;
    try {
      await old.get_connection().close();
    } catch (_) {
      // The connection is already broken: there is nothing left to close.
    }
  }

  // One command, on the open connection or a new one. A reply that is an error - BUSYGROUP, NOGROUP -
  // stays a RedisError. Anything else that fails is the broker not answering: no connection, a broken
  // one ("stream is closed", "StreamSink is closed"), or no reply within brokerTimeout.
  //
  // Every command's Future is awaited here, at once. A Future that fails while nothing listens to it
  // is an uncaught error, and an uncaught error stops a Dart program.
  Future<Object?> _send(List<Object> command) async {
    try {
      final redis = _redis ??= await _connect();
      return await redis.send_object(command).timeout(brokerTimeout);
    } on RedisError {
      rethrow;
    } catch (error) {
      throw BrokerUnavailable(error);
    }
  }

  Future<Command> _connect() async {
    final socket = await Socket.connect(_host, _port, timeout: brokerTimeout);
    return RedisConnection().connectWithSocket(socket);
  }
}

/// XREADGROUP's answer as package:redis hands it over: one [stream, entries] pair per stream, each
/// entry [entry id, [field, value, field, value ...]].
///
/// Two shapes mean "nothing here". No new notes at all comes back as [null], and an entry deleted
/// after it was handed over comes back with its fields as [null]. Both are skipped.
List<Delivery> deliveriesIn(Object? answer) => [
      for (final streamAndEntries in (answer as List).whereType<List>())
        for (final entry in (streamAndEntries[1] as List).cast<List>())
          if (_fieldsOf(entry[1] as List) case final fields when fields.isNotEmpty)
            Delivery(
                entry[0] as String,
                Note(int.parse(fields['note']!), fields['event']!, fields['reservation']!,
                    fields['payload']!)),
    ];

// [field, value, field, value ...] as a map; [null] - a deleted entry - as an empty one.
Map<String, String> _fieldsOf(List flat) => {
      for (var index = 0; index + 1 < flat.length; index += 2)
        flat[index] as String: flat[index + 1] as String,
    };
