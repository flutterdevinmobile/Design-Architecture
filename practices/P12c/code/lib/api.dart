/// The HTTP API: the endpoints that turn HTTP requests into BookingService calls and back, GET /stats
/// with what the searches cost, and the cache for the search.
/// It lives outside the four modules and uses only their public contracts. bin/main.dart decides
/// which store the endpoints use, through the unit of work and the reads - and, from P12c, books
/// through the saga.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart' show md5;
import 'package:shelf/shelf.dart';
import 'package:shelf_router/shelf_router.dart';

import 'api_cache.dart';
import 'api_reads.dart';
import 'api_saga.dart' show BookingSaga, Outcome, SagaAnswer;
import 'notifications/notifications.dart';
import 'reservations/reservations.dart';
import 'rooms/rooms.dart';

/// Runs one request's work with a BookingService and the store of idempotency keys, saves whatever
/// changed, and commits when the work returns.
///
/// The work answers with the whole HTTP response. From P12c only a cancel and a special request use
/// it: a booking is a saga of several transactions, run by api_saga.dart.
typedef UnitOfWork = Future<Response> Function(
    FutureOr<Response> Function(BookingService service, IdempotencyStore keys) work);

const fields = ['guestName', 'guestEmail', 'room', 'checkIn', 'checkOut'];
const bodyDetail = 'The body must be JSON with guestName, guestEmail, room, checkIn and checkOut.';
const dateDetail = 'checkIn and checkOut must be dates such as 2026-11-12.';
// P12c Step 5: the longest special request the database takes (the CHECK in db/init.sql).
const specialRequestLimit = 200;
// P12c Step 5: a counter in a version is a 32-bit whole number in every course language (format: int32).
const maxCounter = 2147483647;
const editDetail =
    'The body must be JSON with specialRequest (text of 1 to 200 characters, or null) and '
    'basedOn (the version you read, such as {"A": 1}).';

// The four counters of GET /stats. A plain ++ is exact: Dart runs every request on one isolate.
class Stats {
  int searches = 0;
  int databaseQueries = 0;
  int cacheHits = 0;
  int cacheMisses = 0;

  Map<String, int> toJson() => {
        'searches': searches,
        'databaseQueries': databaseQueries,
        'cacheHits': cacheHits,
        'cacheMisses': cacheMisses,
      };
}

// Passes every call on to the real store and counts it: each call is one question to the database.
class CountingReservationStore implements ReservationStore {
  CountingReservationStore(this._store, this._stats);

  final ReservationStore _store;
  final Stats _stats;

  @override
  FutureOr<int> get count {
    _stats.databaseQueries++;
    return _store.count;
  }

  @override
  FutureOr<bool> hasOverlap(Room room, DateRange stay) {
    _stats.databaseQueries++;
    return _store.hasOverlap(room, stay);
  }

  @override
  FutureOr<String> nextReservationId() {
    _stats.databaseQueries++;
    return _store.nextReservationId();
  }

  @override
  FutureOr<void> save(Reservation reservation) {
    _stats.databaseQueries++;
    return _store.save(reservation);
  }

  @override
  FutureOr<Reservation?> find(String id) {
    _stats.databaseQueries++;
    return _store.find(id);
  }

  @override
  FutureOr<int> countConfirmed(Room room, DateRange stay) {
    _stats.databaseQueries++;
    return _store.countConfirmed(room, stay);
  }

  @override
  FutureOr<SpecialRequestState?> lockSpecialRequest(String reservationId) {
    _stats.databaseQueries++;
    return _store.lockSpecialRequest(reservationId);
  }

  @override
  FutureOr<void> writeSpecialRequest(
      String reservationId, String? requestText, Map<String, int> version) {
    _stats.databaseQueries++;
    return _store.writeSpecialRequest(reservationId, requestText, version);
  }

  @override
  FutureOr<void> keepClash(String reservationId, SpecialRequestState kept, String? otherText,
      Map<String, int> otherVersion) {
    _stats.databaseQueries++;
    return _store.keepClash(reservationId, kept, otherText, otherVersion);
  }
}

Response json(int status, Object? body) =>
    Response(status, body: jsonEncode(body), headers: {'content-type': 'application/json'});

// Problem details (RFC 9457): every error has the same three keys.
Response problem(int status, String title, String detail) => Response(status,
    body: jsonEncode({'title': title, 'status': status, 'detail': detail}),
    headers: {'content-type': 'application/problem+json'});

// P11: the fingerprint of what this request asked for. The fields are joined with | in this exact
// order, and nothing that changes between attempts goes in - so two attempts at one booking hash
// the same, and a different booking does not.
String requestHash(
        String guestName, String guestEmail, String room, String checkIn, String checkOut) =>
    md5.convert(utf8.encode([guestName, guestEmail, room, checkIn, checkOut].join('|'))).toString();

// A date written exactly like 2026-11-12, otherwise null.
DateTime? parseDate(Object? text) {
  if (text is! String || !RegExp(r'^[0-9]{4}-[0-9]{2}-[0-9]{2}$').hasMatch(text)) return null;
  final day = DateTime.tryParse('${text}T00:00:00Z');
  return day != null && day.toIso8601String().startsWith(text) ? day : null;
}

// Turns the saga's answer into an HTTP status code and a JSON body (L04).
Response toHttp(SagaAnswer answer) {
  if (answer.outcome == Outcome.booked) {
    // The confirmation is a row in the same commit as the booking (the outbox): it cannot fail apart.
    return json(
        201, {'id': answer.reservationId, 'status': 'Confirmed', 'notificationFailed': false});
  }
  if (answer.outcome == Outcome.depositDeclined) {
    return problem(402, 'DepositDeclined',
        'The card company declined the deposit for this stay. Nothing was taken.');
  }
  if (answer.outcome == Outcome.roomWithdrawn) {
    return problem(
        409,
        'RoomWithdrawn',
        'The room went out of service before the booking could be confirmed. '
            'Any deposit taken is being refunded.');
  }
  if (answer.outcome == Outcome.depositUnconfirmed) {
    return problem(
        503,
        'DepositUnconfirmed',
        'The card company did not answer, so nothing was booked. '
            'Any deposit it took will be refunded.');
  }
  if (answer.inProgress) {
    return problem(409, 'BookingInProgress',
            'This booking is still being made. Send the same request again in a moment.')
        .change(headers: {'Retry-After': '1'});
  }
  if (answer.keyReused) {
    return problem(422, 'IdempotencyKeyReused', 'This key was used for a different request.');
  }
  if (answer.refused == 'Unavailable') {
    return problem(409, 'Unavailable',
        'The room is booked, or out of service, for at least one night of this stay.');
  }
  return problem(400, 'InvalidDates', 'checkOut must be after checkIn.');
}

// P12c Step 5: what happened to one special-request edit.
Response editToHttp(SpecialRequestEdit edit, String reservationId) {
  if (edit.outcome == 'Applied') {
    return json(200,
        {'id': reservationId, 'specialRequest': edit.text, 'version': edit.version});
  }
  if (edit.outcome == 'Stale') {
    return problem(409, 'VersionStale',
        "Your copy is older than the reservation's: read it again, then make your change.");
  }
  if (edit.outcome == 'Clash') {
    return problem(
        409,
        'EditClash',
        "This change and the reservation's were made without seeing each other. "
            'Both are kept; the front desk will decide.');
  }
  if (edit.outcome == 'Ahead') {
    return problem(
        400, 'InvalidRequest', 'basedOn counts changes on machine A that machine A never made.');
  }
  return problem(404, 'NotFound', 'There is no confirmed reservation $reservationId.');
}

// The special request and the version it was based on, or null if the body is not that. A
// special request is counted in characters, as PostgreSQL's char_length counts them.
({String? text, Map<String, int> basedOn})? parseEdit(Object? body) {
  if (body is! Map || !body.containsKey('specialRequest') || !body.containsKey('basedOn')) {
    return null;
  }
  final text = body['specialRequest'];
  final basedOn = body['basedOn'];
  // null is the only way to say "nothing": an empty text is refused, not stored as a second "nothing".
  if (text != null && (text is! String || text.isEmpty || text.runes.length > specialRequestLimit)) return null;
  if (basedOn is! Map || !basedOn.values.every((count) => count is int && count >= 0 && count <= maxCounter)) return null;
  return (text: text as String?, basedOn: Map<String, int>.from(basedOn));
}

// P12: names the database that answered a read, so a reader can see where her answer came from.
const readFromHeader = 'Hotel-Read-From';

Response answered(ReadAnswer read) => read.answer.change(headers: {readFromHeader: read.from.name});

// A date as the API writes it: 2026-11-12.
String day(DateTime date) => date.toIso8601String().substring(0, 10);

Handler createApi(List<Room> rooms, BookingSaga saga, UnitOfWork unitOfWork, ReadWork reads,
    ReadYourWrites ownWrites, Stats stats, AvailabilityCache cache,
    {NotificationCounts Function()? notificationCounts}) {
  final router = Router();

  router.get('/openapi.yaml', (Request request) {
    return Response.ok(File('docs/openapi.yaml').readAsStringSync(),
        headers: {'content-type': 'application/yaml'});
  });

  router.get('/stats', (Request request) {
    final counted = stats.toJson();
    final queue = notificationCounts?.call();
    if (queue != null) {
      counted['notificationsAccepted'] = queue.accepted;
      counted['notificationsRejected'] = queue.rejected;
      counted['notificationsCompleted'] = queue.completed;
      counted['notificationsQueued'] = queue.queued;
    }
    return json(200, counted);
  });

  router.get('/rooms/availability', (Request request) async {
    final query = request.url.queryParameters;
    final checkIn = parseDate(query['checkIn']);
    final checkOut = parseDate(query['checkOut']);
    if (checkIn == null || checkOut == null) return problem(400, 'InvalidDates', dateDetail);
    final stay = DateRange(checkIn, checkOut);
    if (!stay.isValid()) return problem(400, 'InvalidDates', 'checkOut must be after checkIn.');
    final limitText = query['limit'] ?? '20';
    final limit = int.tryParse(limitText) ?? 0;
    if (!RegExp(r'^[0-9]{1,3}$').hasMatch(limitText) || limit < 1 || limit > 100) {
      return problem(400, 'InvalidRequest', 'limit must be a whole number from 1 to 100.');
    }

    // Cursor pagination (L04): the rooms after the last one the client has seen, in text order.
    Response page(List<Room> free) {
      final after = query['after'] ?? '';
      final rest = free.where((room) => room.number.compareTo(after) > 0).toList()
        ..sort((a, b) => a.number.compareTo(b.number));
      final shown = rest.take(limit).toList();
      return json(200, {
        'checkIn': query['checkIn'],
        'checkOut': query['checkOut'],
        'rooms': [
          for (final room in shown) {'number': room.number, 'type': room.type}
        ],
        'next': rest.length > shown.length ? shown.last.number : null,
      });
    }

    stats.searches++;
    // Cache-aside (L04): Redis first; only on a miss ask PostgreSQL, then keep a copy.
    final key = await cache.key(query['checkIn']!, query['checkOut']!);
    final cached = await cache.get(key);
    if (cached != null) {
      stats.cacheHits++;
      final numbers = cached.split(',');
      return page(rooms.where((room) => numbers.contains(room.number)).toList());
    }
    stats.cacheMisses++;
    // P12: a search may be a moment old, so it reads the replica - unless this guest has just
    // written, in which case it reads the primary and caches what the primary says.
    return answered(await reads(ownWrites.choose(request), (service) async {
      final free = await service.findFreeRooms(stay);
      await cache.set(key, (free.map((room) => room.number).toList()..sort()).join(','));
      return page(free);
    }));
  });

  // P12: one reservation - the guest's booking page. It reads the replica, except for a guest who
  // has just written: she reads the primary, which certainly has her booking.
  router.get('/reservations/<id>', (Request request, String id) async {
    return answered(await reads(ownWrites.choose(request), (service) async {
      final found = await service.findReservation(id);
      // A booking still being made is not shown yet: P12b's readers were promised Confirmed or Cancelled,
      // with nothing to fall back on for a status they do not know.
      if (found == null || found.status == ReservationStatus.pending) {
        return problem(404, 'NotFound', 'There is no reservation $id.');
      }
      return json(200, {
        'id': found.id,
        'room': found.room.number,
        'checkIn': day(found.stay.checkIn),
        'checkOut': day(found.stay.checkOut),
        'status': found.status.value,
        'specialRequest': found.specialRequest,
        'version': found.version,
      });
    }));
  });

  router.post('/reservations', (Request request) async {
    if (request.mimeType != 'application/json') return problem(400, 'InvalidRequest', bodyDetail);
    Object? json;
    try {
      json = jsonDecode(await request.readAsString());
    } on FormatException {
      return problem(400, 'InvalidRequest', bodyDetail);
    }
    final body = json is Map ? json : const {};
    if (!fields.every((field) => body[field] is String && body[field] != '')) {
      return problem(400, 'InvalidRequest', bodyDetail);
    }
    final checkIn = parseDate(body['checkIn']);
    final checkOut = parseDate(body['checkOut']);
    if (checkIn == null || checkOut == null) return problem(400, 'InvalidDates', dateDetail);
    final room = rooms.where((room) => room.number == body['room']).firstOrNull;
    if (room == null) return problem(400, 'UnknownRoom', 'There is no room ${body['room']}.');

    final guest = Guest(body['guestName'] as String, body['guestEmail'] as String);
    final stay = DateRange(checkIn, checkOut);
    // P11: no Idempotency-Key header means exactly the P10 behaviour. P12c: the saga claims the key
    // in its first transaction, and answers a repeat from the run the key produced.
    final hash = requestHash(body['guestName'] as String, body['guestEmail'] as String,
        body['room'] as String, body['checkIn'] as String, body['checkOut'] as String);
    final answer = toHttp(await saga.book(guest, room, stay,
        key: request.headers['idempotency-key'], requestHash: hash));
    if (answer.statusCode == 201) {
      return ownWrites.remember(answer); // P12: her next reads go to the primary for a while
    }
    return answer;
  });

  router.delete('/reservations/<id>', (Request request, String id) async {
    final answer = await unitOfWork((service, _) async => await service.cancel(id)
        ? Response(204)
        : problem(404, 'NotFound', 'There is no confirmed reservation $id.'));
    if (answer.statusCode == 204) {
      await cache.invalidate(); // after the unit of work: the cancel is saved in PostgreSQL
      return ownWrites.remember(answer); // P12: as for a booking
    }
    return answer;
  });

  // P12c Step 5: the guest's special request, with the version it was based on.
  router.put('/reservations/<id>/special-request', (Request request, String id) async {
    final edit = parseEdit(await _jsonOf(request));
    if (edit == null) return problem(400, 'InvalidRequest', editDetail);
    final answer = await unitOfWork((service, _) async =>
        editToHttp(await service.editSpecialRequest(id, edit.text, edit.basedOn), id));
    if (answer.statusCode == 200) {
      // P12: her next read must show her new version, not the replica's old one.
      return ownWrites.remember(answer);
    }
    return answer;
  });

  return router.call;
}

// The request's body as JSON, or null when it is not JSON at all.
Future<Object?> _jsonOf(Request request) async {
  if (request.mimeType != 'application/json') return null;
  try {
    return jsonDecode(await request.readAsString());
  } on FormatException {
    return null;
  }
}
