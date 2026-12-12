import 'dart:async';

import 'package:hotel_booking/notifications/notifications.dart';
import 'package:hotel_booking/rooms/rooms.dart';

import 'domain.dart';
import 'versions.dart';

// P12b: what a booking takes from the guest's card, per night, in cents: 120 EUR. The deposit is not
// given back when a guest cancels: that is the hotel's rule (docs/adr-008-sagas-and-one-database.md).
const depositPerNightCents = 120 * 100;

/// The store refused a save because it would give the room two Confirmed reservations covering the
/// same night.
///
/// Every store promises this, and the promise is part of [ReservationStore]. How a store keeps it
/// is its own business: the list store checks inside save, and PostgreSQL refuses the INSERT with
/// the exclusion constraint reservations_no_overlap. BookingService turns it into Unavailable - the
/// same answer the pre-check gives - so a guest never sees a database error.
class OverlapRejected implements Exception {
  OverlapRejected(this.message);

  final String message;

  @override
  String toString() => 'OverlapRejected: $message';
}

// What BookingService needs from storage: a list in memory answers at once, a database
// answers later (a Future). FutureOr allows both, and BookingService awaits the answer.
abstract interface class ReservationStore {
  FutureOr<int> get count;

  FutureOr<bool> hasOverlap(Room room, DateRange stay);

  /// The id for the next reservation.
  ///
  /// The store owns this, because only the store can hand out an id that no other request can
  /// also be given. Counting the rows and adding one cannot: two requests that count before either
  /// has saved both get R101, and the second INSERT then fails on the primary key instead of on the
  /// booking rule. PostgreSQL answers from a sequence; the list store counts, which is safe there
  /// because nothing can run in the middle of it.
  FutureOr<String> nextReservationId();

  /// Writes the reservation.
  ///
  /// Throws [OverlapRejected] if writing it would give the room two Confirmed reservations
  /// covering the same night. The pre-check in hold usually catches that first; this promise is
  /// what makes the rule true when two requests check at the same moment.
  FutureOr<void> save(Reservation reservation);

  // Returns null when no reservation has that id.
  FutureOr<Reservation?> find(String id);

  /// Confirmed reservations only: a Pending one holds the room but is not booked yet.
  FutureOr<int> countConfirmed(Room room, DateRange stay);

  // P12c Step 5: the special request, read under a row lock, and the two ways to write it.
  FutureOr<SpecialRequestState?> lockSpecialRequest(String reservationId);

  FutureOr<void> writeSpecialRequest(
      String reservationId, String? requestText, Map<String, int> version);

  FutureOr<void> keepClash(String reservationId, SpecialRequestState kept, String? otherText,
      Map<String, int> otherVersion);
}

// Held with the new reservation's id, or why not: InvalidDates or Unavailable.
class BookingResult {
  BookingResult(this.outcome, [this.reservationId]);

  final String outcome;
  final String? reservationId;

  @override
  String toString() => reservationId == null ? outcome : '$outcome $reservationId';
}

// Owns the booking rule. Uses only the public contracts of Rooms and Notifications.
//
// P12c: a booking is no longer one call. The saga in api_saga.dart holds the room (hold), takes the
// deposit from the card company, then confirms (confirm) - or lets the room go (release). Each of the
// three runs in a transaction of its own.
class BookingService {
  BookingService(this.rooms, this.store, this.frontDesk, this.notifications,
      {this.slowStep = Duration.zero});

  final List<Room> rooms;
  final ReservationStore store;
  final FrontDesk frontDesk;
  final NotificationSender notifications;
  final Duration slowStep;

  Future<List<Room>> findFreeRooms(DateRange stay) async => [
        for (final room in rooms)
          if (!await store.hasOverlap(room, stay)) room,
      ];

  // Saga step 1: write the reservation as Pending, which holds the room. Nothing is paid yet.
  Future<BookingResult> hold(Guest guest, Room room, DateRange stay) async {
    if (!stay.isValid()) return BookingResult('InvalidDates');
    if (!await frontDesk.inService(room) || await store.hasOverlap(room, stay)) {
      return BookingResult('Unavailable');
    }

    // A pause that lets other requests run while this one waits.
    await Future<void>.delayed(slowStep);

    final reservation = Reservation(await store.nextReservationId(), guest, room, stay); // Pending
    try {
      await store.save(reservation);
    } on OverlapRejected {
      // Another request saved an overlapping reservation after our check and before our save. The
      // check was honest when it ran; it had simply stopped being true. The guest gets the same
      // answer either way.
      return BookingResult('Unavailable');
    }
    return BookingResult('Held', reservation.id);
  }

  // Saga step 3, asked first: is the held room still in service? The front desk has the last word.
  Future<bool> canConfirm(String reservationId) async {
    final reservation = await store.find(reservationId);
    return reservation != null && await frontDesk.inService(reservation.room);
  }

  // Saga step 3: the reservation is Confirmed, and its confirmation is written in the same
  // transaction - the outbox row. A note that cannot be written fails the step.
  Future<void> confirm(String reservationId) async {
    final reservation = await store.find(reservationId);
    if (reservation == null || !reservation.confirm()) {
      throw StateError('There is no held reservation $reservationId to confirm.');
    }
    // Notifications gets its own message: the five fields it needs, not the Reservation.
    await notifications.sendConfirmation(Confirmation(reservation.id, reservation.guest.email,
        reservation.room.number, reservation.stay.checkIn, reservation.stay.checkOut));
  }

  // The saga decided "not booked": the held room is let go. Already let go is fine.
  Future<void> release(String reservationId) async {
    (await store.find(reservationId))?.release();
  }

  Future<bool> cancel(String reservationId) async =>
      (await store.find(reservationId))?.cancel() ?? false;

  // P12: one reservation, as whichever database this service was given has it.
  Future<Reservation?> findReservation(String reservationId) async => store.find(reservationId);

  // P12c Step 5: compare the version the edit was based on with the stored one, counter by counter.
  Future<SpecialRequestEdit> editSpecialRequest(
      String reservationId, String? text, Map<String, int> basedOn) async {
    final current = await store.lockSpecialRequest(reservationId);
    if (current == null || current.status != ReservationStatus.confirmed) {
      return const SpecialRequestEdit('NotFound');
    }
    if ((basedOn[machine] ?? 0) > (current.version[machine] ?? 0)) {
      return const SpecialRequestEdit('Ahead'); // only this machine counts its own changes
    }
    final comparison = compare(basedOn, current.version);
    if (comparison == Comparison.same || comparison == Comparison.newer) {
      final version = advance(basedOn, current.version);
      await store.writeSpecialRequest(reservationId, text, version);
      return SpecialRequestEdit('Applied', text, version);
    }
    if (comparison == Comparison.older) {
      if (current.text == text) {
        // The same edit again, after its reply was lost: it is already stored.
        return SpecialRequestEdit('Applied', current.text, current.version);
      }
      return const SpecialRequestEdit('Stale');
    }
    await store.keepClash(reservationId, current, text, basedOn);
    return const SpecialRequestEdit('Clash');
  }
}
