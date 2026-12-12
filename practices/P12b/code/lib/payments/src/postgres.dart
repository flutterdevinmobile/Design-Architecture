import 'dart:async';
import 'dart:io';

import 'package:postgres/postgres.dart';

import '../payments.dart';

// P12b: takes deposits in the payments database, in the request's own transaction there.
//
// bin/main.dart creates one per request, as it does a PostgresReservationStore. The transaction
// begins with the first deposit, on a connection of its own, so a cancel or a read never connects
// to the payments database. Nothing here commits: the unit of work decides that, for both
// databases together.
class PostgresPaymentService implements PaymentService {
  // connect opens a new connection to the payments database; bin/main.dart says where it is.
  PostgresPaymentService(this._connect);

  final Future<Connection> Function() _connect;
  Connection? _connection; // the request's transaction here, from the first deposit on

  // P12b: the reservation this request took a deposit for. The unit of work reads it to know
  // that the request changed two databases, and names the two-phase commit after it.
  String? takenFor;

  @override
  Future<PaymentStatus> takeDeposit(
      String reservationId, String guestEmail, int amountCents) async {
    try {
      final payments = await _begin();
      // Only an account with enough money matches, so a guest who cannot pay changes nothing.
      // The CHECK (balance >= 0) in db/payments.sql would refuse it too; this way it is an
      // answer rather than an error.
      final taken = await payments.execute(
          Sql.named('UPDATE accounts SET balance = balance - @amount:numeric '
              'WHERE guest_email = @email AND balance >= @amount:numeric'),
          parameters: {'amount': euros(amountCents), 'email': guestEmail});
      if (taken.affectedRows == 0) return PaymentStatus.declined;
      await payments.execute(
          Sql.named('INSERT INTO payments (reservation_id, guest_email, amount) '
              'VALUES (@id, @email, @amount:numeric)'),
          parameters: {'id': reservationId, 'email': guestEmail, 'amount': euros(amountCents)});
    } catch (error) {
      if (!couldNotReach(error)) rethrow; // a real fault, not an answer: the request answers 500
      // The payments database is stopped or stopped answering: nothing is known about the
      // money, so the booking must not go ahead.
      return PaymentStatus.unavailable;
    }
    takenFor = reservationId;
    return PaymentStatus.paid;
  }

  // The request's transaction in the payments database, begun with its first deposit. The
  // connection is kept before BEGIN is sent, so close finds it whatever happens next.
  Future<Connection> _begin() async {
    if (_connection case final open?) return open;
    final connection = _connection = await _connect();
    await connection.execute('BEGIN');
    return connection;
  }

  // The request's open transaction in the payments database. bin/main.dart hands it to the
  // two-phase commit once a deposit was taken.
  Session get transaction =>
      _connection ?? (throw StateError('No deposit was asked for in this request.'));

  // The end of the request. Closing the connection ends its session, and PostgreSQL rolls back
  // whatever this request did here that was neither committed nor prepared. After PREPARE
  // TRANSACTION nothing is open any more, and the promise is not touched.
  Future<void> close() async => _connection?.close();
}

// True only when the payments database could not be reached: no connection could be opened
// (refused, or not within the connect timeout), the connection broke, or PostgreSQL itself said
// so - SQLSTATE class 08 is a connection exception, class 57 the server shutting down or starting
// up. A statement PostgreSQL refused for any other reason is a real fault.
//
// A PgException that PostgreSQL did not send is package:postgres saying the connection closed or
// broke; a SocketException is the operating system saying no connection could be opened; a
// TimeoutException is a server that took the connection but did not finish starting the session.
bool couldNotReach(Object error) => switch (error) {
      ServerException(:final code) =>
        code != null && (code.startsWith('08') || code.startsWith('57')),
      PgException() || SocketException() || TimeoutException() => true,
      _ => false,
    };

// An amount in cents as the numeric(10,2) of db/payments.sql: 24000 cents is 240.00 EUR. Dart keeps
// money in whole cents, so nothing is ever rounded; the payments database counts euros, so the
// amount changes units here, at its edge. package:postgres sends a numeric as its text.
String euros(int cents) => '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
