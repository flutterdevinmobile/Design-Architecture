// P12c: the card company - given to you whole, because in real life it is somebody else's code.
//
// Read it for one idea: every call carries a request id, and the card company writes down what it
// decided for that id in the same transaction as the money. Asked again, it answers from that record.
import 'dart:async';
import 'dart:io';

import 'package:postgres/postgres.dart';

import '../payments.dart';

// Thrown inside the refund's transaction to roll it back: the card cannot take the money.
class RefundRefused implements Exception {
  RefundRefused(this.requestId);

  final String requestId;

  @override
  String toString() => 'RefundRefused: $requestId';
}

// The card company's database (the payments service in docker-compose.yml). Every call is one
// transaction on a connection of its own, committed before it answers - nothing waits for the hotel.
//
// connect opens a new connection; bin/main.dart says where the database is. A connection per call,
// because package:postgres's pool hands out any connection it has not yet seen close, without asking
// the database first: after the card company's database was stopped and started again, a pooled
// connection could fail the next booking.
class PostgresCardCompany implements CardCompany {
  PostgresCardCompany(this._connect);

  final Future<Connection> Function() _connect;

  @override
  Future<ChargeStatus> charge(
      String requestId, String reservationId, String guestEmail, int amountCents) async {
    try {
      return await _inOneTransaction((transaction) async {
        // 1. Claim the request id. Seen before: the answer is whatever was decided then.
        final claimed = await transaction.execute(
            Sql.named('INSERT INTO charges (request_id, reservation_id, guest_email, kind, amount) '
                "VALUES (@id, @reservation, @guest, 'charge', @amount:numeric) "
                'ON CONFLICT (request_id) DO NOTHING RETURNING request_id'),
            parameters: {
              'id': requestId,
              'reservation': reservationId,
              'guest': guestEmail,
              'amount': euros(amountCents),
            });
        if (claimed.isEmpty) {
          final kind = await _kindOf(transaction, requestId);
          return kind == 'charge' ? ChargeStatus.charged : ChargeStatus.declined;
        }
        // 2. Take the money - only from an open card with enough on it.
        final taken = await transaction.execute(
            Sql.named('UPDATE accounts SET balance = balance - @amount:numeric '
                'WHERE guest_email = @guest AND NOT closed AND balance >= @amount:numeric'),
            parameters: {'amount': euros(amountCents), 'guest': guestEmail});
        if (taken.affectedRows == 0) {
          // A decline is a decision too, kept under the same id: asked again, it stays Declined.
          await transaction.execute(
              Sql.named("UPDATE charges SET kind = 'declined', amount = 0 WHERE request_id = @id"),
              parameters: {'id': requestId});
          return ChargeStatus.declined;
        }
        return ChargeStatus.charged;
      });
    } catch (error) {
      if (!couldNotReach(error)) rethrow; // a real fault, not an answer: the request answers 500
      return ChargeStatus.unavailable;
    }
  }

  @override
  Future<RefundStatus> refund(String requestId, String chargeRequest, String reservationId,
      String guestEmail, int amountCents) async {
    try {
      return await _refund(requestId, chargeRequest, reservationId, guestEmail, amountCents);
    } on RefundRefused {
      return RefundStatus.refused; // rolled back: no refund row, so the hotel still owes this money
    } catch (error) {
      if (!couldNotReach(error)) rethrow;
      return RefundStatus.unavailable;
    }
  }

  Future<RefundStatus> _refund(String requestId, String chargeRequest, String reservationId,
          String guestEmail, int amountCents) =>
      _inOneTransaction((transaction) async {
        // 1. Void the charge id first. A row back means it was never charged - and now never will
        //    be: a charge still on its way meets this row and answers Declined.
        final voided = await transaction.execute(
            Sql.named('INSERT INTO charges (request_id, reservation_id, guest_email, kind, amount) '
                "VALUES (@id, @reservation, @guest, 'void', 0) "
                'ON CONFLICT (request_id) DO NOTHING RETURNING request_id'),
            parameters: {'id': chargeRequest, 'reservation': reservationId, 'guest': guestEmail});
        if (voided.isNotEmpty) return RefundStatus.refunded;
        if (await _kindOf(transaction, chargeRequest) != 'charge') {
          return RefundStatus.refunded; // declined or already voided: nothing was taken
        }
        // 2. Claim the refund's own id: seen before means it was already given back.
        final claimed = await transaction.execute(
            Sql.named('INSERT INTO charges (request_id, reservation_id, guest_email, kind, amount) '
                "VALUES (@id, @reservation, @guest, 'refund', @amount:numeric) "
                'ON CONFLICT (request_id) DO NOTHING RETURNING request_id'),
            parameters: {
              'id': requestId,
              'reservation': reservationId,
              'guest': guestEmail,
              'amount': euros(amountCents),
            });
        if (claimed.isEmpty) return RefundStatus.refunded;
        // 3. Give the money back - a closed card cannot take it.
        final given = await transaction.execute(
            Sql.named('UPDATE accounts SET balance = balance + @amount:numeric '
                'WHERE guest_email = @guest AND NOT closed'),
            parameters: {'amount': euros(amountCents), 'guest': guestEmail});
        // Thrown, not returned: runTx rolls back when the work throws, and rethrows it.
        if (given.affectedRows == 0) throw RefundRefused(requestId);
        return RefundStatus.refunded;
      });

  // What the card company decided for a request id it has already seen.
  Future<String> _kindOf(Session transaction, String requestId) async {
    final rows = await transaction.execute(
        Sql.named('SELECT kind FROM charges WHERE request_id = @id'),
        parameters: {'id': requestId});
    return rows.first.first as String;
  }

  // One call: one transaction on a connection of its own, closed afterwards. runTx commits when the
  // work returns, and rolls back and rethrows when it throws.
  Future<T> _inOneTransaction<T>(Future<T> Function(TxSession transaction) work) async {
    final connection = await _connect();
    try {
      return await connection.runTx(work);
    } finally {
      await connection.close();
    }
  }
}

// True only when the card company could not be reached: no connection could be opened (refused, or
// not within the connect timeout), the connection broke, or PostgreSQL itself said so - SQLSTATE
// class 08 is a connection exception, class 57 the server shutting down or starting up. A statement
// PostgreSQL refused for any other reason - a deadlock, say - is a real fault, and the request
// answers 500.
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
// money in whole cents, so nothing is ever rounded; the card company counts euros, so the amount
// changes units here, at its edge. package:postgres sends a numeric as its text.
String euros(int cents) => '${cents ~/ 100}.${(cents % 100).toString().padLeft(2, '0')}';
