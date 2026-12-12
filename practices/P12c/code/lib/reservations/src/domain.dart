import 'package:hotel_booking/rooms/rooms.dart';

// The stay: check-in day included, check-out day excluded (half-open).
class DateRange {
  DateRange(this.checkIn, this.checkOut);

  final DateTime checkIn;
  final DateTime checkOut;

  bool isValid() => checkOut.isAfter(checkIn);

  // P12b: the deposit is charged per night. 12-14 Nov is two nights: the 12th and the 13th.
  int nights() => checkOut.difference(checkIn).inDays;

  // Two stays overlap when they share at least one night.
  bool overlaps(DateRange other) =>
      checkIn.isBefore(other.checkOut) && other.checkIn.isBefore(checkOut);
}

class Guest {
  Guest(this.name, this.email);

  final String name;
  final String email;
}

enum ReservationStatus {
  // P12c: held while the saga is still taking the deposit and asking the front desk. Not booked yet,
  // but the room is held: nobody else can book those nights until it is Confirmed or Cancelled.
  pending('Pending'),
  confirmed('Confirmed'),
  cancelled('Cancelled');

  const ReservationStatus(this.value);

  // The status as the API and the reservations table write it.
  final String value;
}

// The statuses that hold a room. Pending is the semantic lock: the database does not know what it
// means, so every query that asks "is this room free?" has to count it.
const holdsTheRoom = {ReservationStatus.pending, ReservationStatus.confirmed};

class Reservation {
  Reservation(this.id, this.guest, this.room, this.stay, [this.status = ReservationStatus.pending]);

  final String id;
  final Guest guest;
  final Room room;
  final DateRange stay;
  ReservationStatus status;
  // P12c Step 5: what the guest asked for (null: nothing), and one counter per machine that changed it.
  String? specialRequest;
  Map<String, int> version = {};

  // A reservation blocks a request when it holds the same room and shares a night.
  bool blocks(Room room, DateRange stay) =>
      holdsTheRoom.contains(status) && this.room == room && this.stay.overlaps(stay);

  // P12c: the saga's last step. Only a held reservation can be confirmed.
  bool confirm() {
    if (status != ReservationStatus.pending) return false;
    status = ReservationStatus.confirmed;
    return true;
  }

  // P12c: the saga decided "not booked", so the held room is let go.
  bool release() {
    if (status != ReservationStatus.pending) return false;
    status = ReservationStatus.cancelled;
    return true;
  }

  // The guest's own cancel: only a Confirmed reservation.
  bool cancel() {
    if (status != ReservationStatus.confirmed) return false;
    status = ReservationStatus.cancelled;
    return true;
  }
}
