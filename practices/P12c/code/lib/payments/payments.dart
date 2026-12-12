/// Payments: the card company the hotel takes deposits through. This file is the module's public
/// contract.
///
/// P12c: the money is with a card company now - another company's system. It commits every charge and
/// refund at once and offers exactly two calls, each carrying a request id the hotel made. It will
/// never hold a transaction open for the hotel, so two-phase commit is off the table and the booking is
/// a saga.
library;

import 'dart:async';

enum ChargeStatus {
  charged,
  declined,
  // The card company did not answer: nothing is known about the money.
  unavailable,
}

enum RefundStatus {
  refunded,
  // The card company said no - the card is closed - and asking again will not change that.
  refused,
  unavailable,
}

/// A request id the card company has seen is answered from its own record and never acted on twice,
/// so the hotel may send the same call as often as it likes. Amounts are in cents.
///
/// A map in memory answers at once, a database answers later (a Future), so every answer is FutureOr -
/// the same deal ReservationStore makes.
abstract interface class CardCompany {
  /// Takes the amount from the guest's card. Declined: nothing was taken, and this request id will
  /// always answer Declined.
  FutureOr<ChargeStatus> charge(
      String requestId, String reservationId, String guestEmail, int amountCents);

  /// Gives back what [chargeRequest] took. A charge the card company never received is voided
  /// instead, so it can never be taken later; that answers Refunded too - nothing is owed.
  FutureOr<RefundStatus> refund(String requestId, String chargeRequest, String reservationId,
      String guestEmail, int amountCents);
}
