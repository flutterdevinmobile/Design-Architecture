import '../payments.dart';

// The guests' cards, as db/payments.sql creates them in the card company's database, in cents: 500 EUR
// each, and 100 for Ali.
const startingBalances = {
  'maya@example.com': 500 * 100,
  'omar@example.com': 500 * 100,
  'nora@example.com': 500 * 100,
  'ali@example.com': 100 * 100,
};

// The card company in a map, for the demo, the race and the tests. Same answers as
// PostgresCardCompany: one decision per request id, a refund of nothing voids the charge id.
//
// No lock, and none is needed: Dart runs one request's code at a time on this isolate, and there is no
// await inside a call.
class InMemoryCardCompany implements CardCompany {
  // Starts from a copy of balances, so startingBalances itself never changes.
  InMemoryCardCompany(Map<String, int> balances, [Set<String>? closed])
      : balances = {...balances},
        closed = {...?closed};

  final Map<String, int> balances; // guest email -> what her card holds, in cents
  final Set<String> closed; // the guests whose card is closed
  final Map<String, (String, int)> charges = {}; // request id -> (kind, amount in cents)
  final List<String> calls = []; // every call, in order: what a test reads

  @override
  ChargeStatus charge(String requestId, String reservationId, String guestEmail, int amountCents) {
    calls.add('charge $requestId');
    if (charges[requestId] case (final kind, _)) {
      return kind == 'charge' ? ChargeStatus.charged : ChargeStatus.declined;
    }
    final balance = balances[guestEmail];
    if (balance == null || balance < amountCents || closed.contains(guestEmail)) {
      charges[requestId] = ('declined', 0);
      return ChargeStatus.declined;
    }
    balances[guestEmail] = balance - amountCents;
    charges[requestId] = ('charge', amountCents);
    return ChargeStatus.charged;
  }

  @override
  RefundStatus refund(String requestId, String chargeRequest, String reservationId,
      String guestEmail, int amountCents) {
    calls.add('refund $requestId');
    final charged = charges[chargeRequest];
    if (charged == null) {
      charges[chargeRequest] = ('void', 0);
      return RefundStatus.refunded;
    }
    if (charged.$1 != 'charge' || charges.containsKey(requestId)) return RefundStatus.refunded;
    if (closed.contains(guestEmail)) return RefundStatus.refused;
    balances[guestEmail] = balances[guestEmail]! + amountCents;
    charges[requestId] = ('refund', amountCents);
    return RefundStatus.refunded;
  }
}
