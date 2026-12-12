/// Reservations: who has which room for which nights. Owns the booking rule, from P11 the
/// idempotency keys that make a booking safe to retry, and from P12c the special request with its
/// version vector. This file is the module's public contract.
library;

export 'src/booking.dart';
export 'src/domain.dart';
export 'src/idempotency.dart';
export 'src/versions.dart';
