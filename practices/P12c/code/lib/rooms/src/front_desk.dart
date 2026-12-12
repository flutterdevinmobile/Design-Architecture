import '../rooms.dart';

// P12c: the rooms out of service, as a set of room numbers. Empty means every room is in service.
class InMemoryFrontDesk implements FrontDesk {
  InMemoryFrontDesk([Set<String>? outOfService]) : outOfService = {...?outOfService};

  final Set<String> outOfService;

  @override
  bool inService(Room room) => !outOfService.contains(room.number);
}
