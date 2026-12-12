/// Rooms: which rooms the hotel sells, and which are in service. This file is the module's public
/// contract.
library;

import 'dart:async';

class Room {
  Room(this.number, this.type);

  final String number;
  final String type;

  // Dart compares objects by identity until a class says what equal means.
  @override
  bool operator ==(Object other) => other is Room && other.number == number && other.type == type;

  @override
  int get hashCode => Object.hash(number, type);
}

// Rooms' public contract: which rooms the hotel sells. A list answers at once, the database later.
abstract interface class RoomCatalog {
  FutureOr<List<Room>> all();
}

// P12c: the front desk knows which rooms are out of service today - a burst pipe, a broken lock. It is
// asked live, every time: a room can go out of service while a booking of it is being made.
abstract interface class FrontDesk {
  FutureOr<bool> inService(Room room);
}
