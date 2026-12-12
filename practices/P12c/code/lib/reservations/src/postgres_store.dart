import 'package:hotel_booking/rooms/rooms.dart';
import 'package:postgres/postgres.dart' hide DateRange; // the stay is our own DateRange

import 'booking.dart';
import 'domain.dart';
import 'versions.dart';

// The name of the exclusion constraint in db/init.sql, and PostgreSQL's SQLSTATE for "a row
// conflicted with an exclusion constraint". The store recognises exactly this one violation and
// leaves every other error alone.
const noOverlapConstraint = 'reservations_no_overlap';
const exclusionViolation = '23P01';

// P11: PostgreSQL's SQLSTATE for "deadlock detected": it cancelled this statement to break a cycle.
const deadlockDetected = '40P01';

// Reservations that hold a room - Pending or Confirmed - and share at least one night with a stay.
final holdingOverlaps = 'FROM reservations WHERE room = @room '
    'AND status IN (${holdsTheRoom.map((status) => "'${status.value}'").join(', ')}) '
    'AND check_in < @checkOut:date AND @checkIn:date < check_out';

// Keeps reservations in PostgreSQL. bin/main.dart creates one per request (a unit of work): it
// remembers the reservations it hands out, and saveChanges writes their changes.
//
// P11: db is no longer the pool but the one session holding the request's transaction, shared with
// PostgresIdempotencyStore. Both have the same execute method, so only save had to change.
class PostgresReservationStore implements ReservationStore {
  PostgresReservationStore(this._db, this._rooms);

  final Session _db;
  final List<Room> _rooms;
  // Each found reservation and the status it had in the database.
  final Map<Reservation, ReservationStatus> _loaded = {};

  @override
  Future<int> get count => _number('SELECT count(*) FROM reservations', {});

  @override
  Future<bool> hasOverlap(Room room, DateRange stay) async =>
      await _number('SELECT count(*) $holdingOverlaps', _overlapValues(room, stay)) > 0;

  // nextval never hands the same number to two callers, and it does not wait for, or roll back
  // with, the transaction that asked for it. That is exactly what an id needs.
  @override
  Future<String> nextReservationId() async {
    final rows = await _db.execute("SELECT nextval('reservation_ids')");
    return 'R${rows.first.first}';
  }

  // INSERT now: the constraint answers here, not at the end of the request.
  @override
  Future<void> save(Reservation reservation) async {
    try {
      await _insert(reservation);
    } on ServerException catch (error) {
      if (error.code != deadlockDetected) rethrow;
      // P11: two bookings of the same room for the same nights, INSERTing at the same moment, can
      // deadlock inside the exclusion constraint: each waits to see whether the other's row
      // commits, and PostgreSQL cancels one of them. The transaction is back at the savepoint,
      // before this INSERT, so running it once more is safe: this time it waits for the other
      // booking to finish, then is refused (409) or goes through (201).
      await _insert(reservation);
    }
  }

  // P11: a SAVEPOINT, so a refused INSERT rolls back only this statement. P09 needed none, because
  // each statement ran on its own; inside the request's transaction a refused INSERT would abort
  // everything after it, including the release of the idempotency key.
  Future<void> _insert(Reservation reservation) async {
    await _db.execute('SAVEPOINT save_reservation');
    try {
      // special_request and version are left to their defaults: NULL, and {} - no edits yet.
      await _db.execute(
          Sql.named('INSERT INTO reservations '
              '(id, guest_name, guest_email, room, check_in, check_out, status) '
              'VALUES (@id, @name, @email, @room, @checkIn:date, @checkOut:date, @status)'),
          parameters: {
            'id': reservation.id,
            'name': reservation.guest.name,
            'email': reservation.guest.email,
            'room': reservation.room.number,
            'checkIn': reservation.stay.checkIn,
            'checkOut': reservation.stay.checkOut,
            'status': reservation.status.value,
          });
    } on ServerException catch (error) {
      if (error.code == exclusionViolation && error.constraintName == noOverlapConstraint) {
        await _db.execute('ROLLBACK TO SAVEPOINT save_reservation');
        throw OverlapRejected(
            '${reservation.room.number} already has a confirmed reservation for these nights.');
      }
      if (error.code == deadlockDetected) {
        await _db.execute('ROLLBACK TO SAVEPOINT save_reservation');
      }
      rethrow; // a deadlock, a duplicate id, or anything else: not a double booking
    }
    await _db.execute('RELEASE SAVEPOINT save_reservation');
  }

  // Returns null when no reservation has that id.
  @override
  Future<Reservation?> find(String id) async {
    // One object per row in a transaction: asked twice, find hands back the same Reservation, so
    // what saveChanges writes back is never decided by which of two copies happens to be written
    // last.
    for (final loaded in _loaded.keys) {
      if (loaded.id == id) return loaded;
    }
    final rows = await _db.execute(
        Sql.named('SELECT guest_name, guest_email, room, check_in, check_out, status, '
            'special_request, version FROM reservations WHERE id = @id'),
        parameters: {'id': id});
    if (rows.isEmpty) return null;
    final [guestName, guestEmail, roomNumber, checkIn, checkOut, status, specialRequest, version] =
        rows.first;
    final room = _rooms.firstWhere((room) => room.number == roomNumber);
    // P12c: every status is mapped - a Pending row loaded here must not be written back Confirmed.
    final reservation = Reservation(id, Guest(guestName as String, guestEmail as String), room,
        DateRange(checkIn as DateTime, checkOut as DateTime), statusOf(status))
      ..specialRequest = specialRequest as String?
      ..version = countersOf(version);
    _loaded[reservation] = reservation.status;
    return reservation;
  }

  @override
  Future<int> countConfirmed(Room room, DateRange stay) => _number(
      'SELECT count(*) $holdingOverlaps AND status = @status',
      {..._overlapValues(room, stay), 'status': ReservationStatus.confirmed.value});

  @override
  Future<SpecialRequestState?> lockSpecialRequest(String reservationId) async {
    // FOR UPDATE: two edits of one booking at the same moment are compared one after the other,
    // each against what the other left - never both against the same old version.
    final rows = await _db.execute(
        Sql.named('SELECT status, special_request, version FROM reservations WHERE id = @id '
            'FOR UPDATE'),
        parameters: {'id': reservationId});
    if (rows.isEmpty) return null;
    final [status, text, version] = rows.first;
    return SpecialRequestState(statusOf(status), text as String?, countersOf(version));
  }

  @override
  Future<void> writeSpecialRequest(
      String reservationId, String? requestText, Map<String, int> version) async {
    await _db.execute(
        Sql.named('UPDATE reservations SET special_request = @request, version = @version:jsonb '
            'WHERE id = @id'),
        parameters: {'request': requestText, 'version': version, 'id': reservationId});
  }

  @override
  Future<void> keepClash(String reservationId, SpecialRequestState kept, String? otherText,
      Map<String, int> otherVersion) async {
    // ON CONFLICT DO NOTHING: the tablet sending the same edit twice is still one clash.
    await _db.execute(
        Sql.named('INSERT INTO clashes '
            '(reservation_id, kept_request, kept_version, other_request, other_version) '
            'VALUES (@id, @kept, @keptVersion:jsonb, @other, @otherVersion:jsonb) '
            'ON CONFLICT DO NOTHING'),
        parameters: {
          'id': reservationId,
          'kept': kept.text,
          'keptVersion': kept.version,
          'other': otherText,
          'otherVersion': otherVersion,
        });
  }

  // The end of the request: write the status of every loaded reservation that changed - exactly
  // the status the domain gave it.
  Future<void> saveChanges() async {
    for (final MapEntry(key: reservation, value: statusInDatabase) in _loaded.entries) {
      if (reservation.status != statusInDatabase) {
        await _db.execute(Sql.named('UPDATE reservations SET status = @status WHERE id = @id'),
            parameters: {'status': reservation.status.value, 'id': reservation.id});
      }
    }
  }

  Map<String, Object> _overlapValues(Room room, DateRange stay) =>
      {'room': room.number, 'checkIn': stay.checkIn, 'checkOut': stay.checkOut};

  Future<int> _number(String sql, Map<String, Object> values) async =>
      (await _db.execute(Sql.named(sql), parameters: values)).first.first as int;
}

// The status a row of the reservations table holds: Pending, Confirmed or Cancelled.
ReservationStatus statusOf(Object? text) =>
    ReservationStatus.values.firstWhere((status) => status.value == text);

// A version as the jsonb column holds it, such as {"A": 1, "B": 2}: package:postgres reads it as a map.
Map<String, int> countersOf(Object? version) => Map<String, int>.from(version as Map);
