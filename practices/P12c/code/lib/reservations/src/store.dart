import 'package:hotel_booking/rooms/rooms.dart';

import 'booking.dart';
import 'domain.dart';
import 'versions.dart';

// P12c Step 5: one clash kept for the front desk - what was stored, and the edit that clashed with it.
typedef Clash = ({
  String reservationId,
  String? keptText,
  Map<String, int> keptVersion,
  String? otherText,
  Map<String, int> otherVersion,
});

// Keeps reservations in a list and answers at once. PostgresReservationStore has the same interface.
class InMemoryReservationStore implements ReservationStore {
  final List<Reservation> _rows = [];
  // P12c Step 5: the clashes kept, in the order they were noticed.
  final List<Clash> clashes = [];

  @override
  int get count => _rows.length;

  @override
  bool hasOverlap(Room room, DateRange stay) => _rows.any((row) => row.blocks(room, stay));

  // Safe here for the same reason save is: nothing else can run between the read and the use.
  @override
  String nextReservationId() => 'R${101 + _rows.length}';

  // No lock, and none is needed: Dart runs one request's code at a time on this isolate, and there
  // is no await between the check and the add, so no other request can run in the middle of this
  // method. This check is the list store's version of the exclusion constraint.
  @override
  void save(Reservation reservation) {
    if (_rows.any((row) => row.blocks(reservation.room, reservation.stay))) {
      throw OverlapRejected(
          '${reservation.room.number} already has a confirmed reservation for these nights.');
    }
    _rows.add(reservation);
  }

  @override
  Reservation? find(String id) {
    for (final row in _rows) {
      if (row.id == id) return row;
    }
    return null;
  }

  @override
  int countConfirmed(Room room, DateRange stay) => _rows
      .where((row) => row.status == ReservationStatus.confirmed && row.blocks(room, stay))
      .length;

  @override
  SpecialRequestState? lockSpecialRequest(String reservationId) {
    final row = find(reservationId);
    if (row == null) return null;
    return SpecialRequestState(row.status, row.specialRequest, {...row.version});
  }

  @override
  void writeSpecialRequest(String reservationId, String? requestText, Map<String, int> version) {
    find(reservationId)!
      ..specialRequest = requestText
      ..version = {...version};
  }

  @override
  void keepClash(String reservationId, SpecialRequestState kept, String? otherText,
      Map<String, int> otherVersion) {
    final Clash clash = (
      reservationId: reservationId,
      keptText: kept.text,
      keptVersion: kept.version,
      otherText: otherText,
      otherVersion: otherVersion,
    );
    // The same tablet edit sent twice is one clash.
    if (!clashes.any((seen) => _sameClash(seen, clash))) clashes.add(clash);
  }
}

// Dart compares two maps by identity, so the versions are compared counter by counter.
bool _sameClash(Clash a, Clash b) =>
    a.reservationId == b.reservationId &&
    a.keptText == b.keptText &&
    a.otherText == b.otherText &&
    _sameCounters(a.keptVersion, b.keptVersion) &&
    _sameCounters(a.otherVersion, b.otherVersion);

bool _sameCounters(Map<String, int> a, Map<String, int> b) =>
    a.length == b.length && a.entries.every((entry) => b[entry.key] == entry.value);
