import '../payments.dart';

// P12b: the four guests' accounts, as db/payments.sql creates them in the payments database, in
// cents: 500 EUR each, and 100 for Ali.
const startingBalances = {
  'maya@example.com': 500 * 100,
  'omar@example.com': 500 * 100,
  'nora@example.com': 500 * 100,
  'ali@example.com': 100 * 100,
};

// The payments database in a map, for the demo, the race and the tests.
//
// It has no transactions, like InMemoryReservationStore: a deposit taken for a booking that the
// store then refuses stays taken here. In PostgreSQL the unit of work rolls the two back together.
//
// No lock, and none is needed: Dart runs one request's code at a time on this isolate, and there is
// no await between reading a balance and changing it.
class InMemoryPaymentService implements PaymentService {
  // Starts from a copy of balances, so startingBalances itself never changes.
  InMemoryPaymentService(Map<String, int> balances) : balances = {...balances};

  final Map<String, int> balances; // guest email -> what her account holds, in cents
  final Map<String, int> taken = {}; // reservation id -> the deposit taken for it, in cents

  @override
  PaymentStatus takeDeposit(String reservationId, String guestEmail, int amountCents) {
    final balance = balances[guestEmail];
    if (balance == null || balance < amountCents) return PaymentStatus.declined;
    balances[guestEmail] = balance - amountCents;
    taken[reservationId] = amountCents;
    return PaymentStatus.paid;
  }
}
