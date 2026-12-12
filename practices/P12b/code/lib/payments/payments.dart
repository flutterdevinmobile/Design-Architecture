/// Payments: deposits and whether they were paid. This file is the module's public contract.
library;

import 'dart:async';

enum PaymentStatus {
  paid,
  declined,
  // P12b: the payments database did not answer, so nothing is known about the money.
  unavailable,
}

// P12b: a booking takes its deposit through it. The amount is in cents.
//
// A map in memory answers at once, a database answers later (a Future), so the answer is FutureOr -
// the same deal ReservationStore makes.
abstract interface class PaymentService {
  /// Takes the deposit for one reservation from the guest's account.
  ///
  /// Declined when the guest has no account or not enough money in it; nothing is taken then.
  FutureOr<PaymentStatus> takeDeposit(String reservationId, String guestEmail, int amountCents);
}
