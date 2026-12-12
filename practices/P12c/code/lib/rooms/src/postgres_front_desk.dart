import 'package:postgres/postgres.dart';

import '../rooms.dart';

// P12c: reads rooms.in_service on the caller's session, so the answer is part of that transaction.
class PostgresFrontDesk implements FrontDesk {
  PostgresFrontDesk(this._db);

  final Session _db;

  @override
  Future<bool> inService(Room room) async {
    final rows = await _db.execute(Sql.named('SELECT in_service FROM rooms WHERE number = @room'),
        parameters: {'room': room.number});
    return rows.isNotEmpty && rows.first.first == true;
  }
}
