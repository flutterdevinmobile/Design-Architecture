/// P12b: one booking committed in two databases - both, or neither.
///
/// A booking now writes the reservation in the hotel database and takes the deposit in the payments
/// database. Each database commits on its own, so committing one and then the other leaves a moment in
/// which half the job is done. TwoPhaseCommit closes that gap the way L06.3 showed:
///
///     phase one   ask each database to PREPARE: do all the work, hold the locks, write a promise to disk
///     decision    write "commit" in the coordinator's own table, before anybody is told
///     phase two   tell each database to COMMIT PREPARED
///
/// It lives beside the API, outside the four modules, like the read router: it is about how a request's
/// work is committed, not about rooms, reservations or money.
library;

import 'dart:async';
import 'dart:io';

import 'package:postgres/postgres.dart';

// PostgreSQL's SQLSTATE for "prepared transaction ... does not exist": the promise never landed.
const undefinedObject = '42704';

enum Outcome { committed, aborted }

// One database taking part in a two-phase commit. A database answers later (a Future), the
// recording databases of the tests answer at once, so every answer is FutureOr.
abstract interface class Participant {
  // "booking" or "payment": the first half of its global transaction name.
  String get name;

  /// Phase one. True is a yes - the work is done, held and promised; false is a no.
  FutureOr<bool> prepare(String gid);

  /// Phase two. True when the promise has been made permanent.
  FutureOr<bool> commitPrepared(String gid);

  /// Undoes a promise, if there is one under this name.
  FutureOr<void> rollbackPrepared(String gid);
}

abstract interface class DecisionLog {
  /// Writes the decision and commits it. True only when it is safely on disk.
  FutureOr<bool> write(String transaction, String decision);
}

/// The commit decision may or may not be on disk, so nothing may be finished or undone.
class DecisionNotWritten implements Exception {
  DecisionNotWritten(this.transaction);

  final String transaction;

  @override
  String toString() => 'DecisionNotWritten: $transaction';
}

class TwoPhaseCommit {
  TwoPhaseCommit(this._log, [this._betweenPhases]);

  final DecisionLog _log;
  // Called after the decision is written and before anybody is told. HOTEL_CRASH_BETWEEN_PHASES
  // makes it stop the process there (Step 5); null does nothing.
  final void Function(String transaction)? _betweenPhases;

  /// Commits the work every participant holds for this request, or none of it.
  ///
  /// [transaction] names the job (R101); each participant's global transaction is
  /// "<its name>-<transaction>", booking-R101 and payment-R101.
  Future<Outcome> commit(String transaction, List<Participant> participants) async {
    // Phase one: everybody promises, or nobody commits.
    final asked = <Participant>[];
    for (final participant in participants) {
      asked.add(participant);
      if (!await participant.prepare('${participant.name}-$transaction')) {
        await _abort(transaction, asked);
        return Outcome.aborted;
      }
    }

    // The decision, on the coordinator's own table, before anybody is told. If it cannot be
    // written, it is unknown whether it was: both stay prepared, and a person decides.
    if (!await _log.write(transaction, 'commit')) {
      final names =
          participants.map((participant) => '${participant.name}-$transaction').join(' and ');
      print('Not finished: $names are prepared and the decision for $transaction may not be '
          'written; read the decisions table and finish both by hand (docs/two-databases.md).');
      throw DecisionNotWritten(transaction);
    }
    _betweenPhases?.call(transaction);

    // Phase two: a participant that promised may not refuse, and the decision may not be taken
    // back. One that does not answer is finished later, by hand - never undone.
    for (final participant in participants) {
      final gid = '${participant.name}-$transaction';
      if (!await participant.commitPrepared(gid)) {
        print("Not finished: COMMIT PREPARED '$gid' did not go through. The decision is commit, "
            'so finish it by hand (docs/two-databases.md).');
      }
    }
    return Outcome.committed;
  }

  Future<void> _abort(String transaction, List<Participant> asked) async {
    // Nobody was told to commit, so undoing is safe. The row is for people reading the log: with
    // no row at all the answer would be the same, because "commit" is always written first.
    await _log.write(transaction, 'abort');
    // Every participant that was asked, the one that did not promise included: if its answer was
    // lost on the way back, its promise may have landed. Each one knows which: a participant that
    // PostgreSQL answered "no" has nothing under that name, and leaves it alone.
    for (final participant in asked) {
      await participant.rollbackPrepared('${participant.name}-$transaction');
    }
  }
}

// Whether a failure came from talking to PostgreSQL: what it refused and a connection
// package:postgres lost arrive as a PgException, a connection that could not be opened as the
// operating system's SocketException, and a session that did not start in time as a
// TimeoutException. Anything else is a bug, and is not caught here.
bool _cameFromPostgres(Object error) =>
    error is PgException || error is SocketException || error is TimeoutException;

// What went wrong, for a log line: PostgreSQL's own words when it refused, otherwise what
// package:postgres or the operating system said about the connection.
String reason(Object error) => error is PgException ? error.message : '$error';

/// A way in to one database: each call opens a new connection. The coordinator opens one for each
/// statement it sends and closes it straight after, so it never waits for a connection a request is
/// holding, and a database that was restarted is simply connected to afresh.
typedef Connect = Future<Connection> Function();

// Runs one piece of the coordinator's work on a connection of its own, and closes it afterwards.
Future<void> _onItsOwnConnection(Connect connect, Future<void> Function(Connection) work) async {
  final connection = await connect();
  try {
    await work(connection);
  } finally {
    await connection.close();
  }
}

// One PostgreSQL database in a two-phase commit, holding one request's open transaction.
class PostgresParticipant implements Participant {
  PostgresParticipant(this.name, this._transaction, this._commits);

  @override
  final String name;
  // The request's own transaction there: PREPARE TRANSACTION turns it into a promise.
  final Session _transaction;
  // The coordinator's own way in to the same database. COMMIT PREPARED may not run inside a
  // transaction block, and it must never wait for a connection a request is still holding: the
  // hotel pool has one connection, and the request keeps it until runTx ends.
  final Connect _commits;
  // True when PostgreSQL itself answered PREPARE with an error. Then this transaction made no
  // promise, and the name may even be another transaction's (42710, "already in use").
  bool _answeredNo = false;

  @override
  Future<bool> prepare(String gid) async {
    try {
      // gid is built from a reservation id the sequence handed out (R101), never from a request.
      await _transaction.execute("PREPARE TRANSACTION '$gid'");
      return true;
    } catch (error) {
      if (!_cameFromPostgres(error)) rethrow;
      // Classes 08 and 57 mean the answer never really came; any other is PostgreSQL saying no.
      final code = error is ServerException ? error.code : null;
      _answeredNo = code != null && !code.startsWith('08') && !code.startsWith('57');
      print('$gid did not promise (${reason(error)}).');
      return false;
    }
  }

  @override
  Future<bool> commitPrepared(String gid) async {
    try {
      await _finish("COMMIT PREPARED '$gid'");
      return true;
    } catch (error) {
      if (!_cameFromPostgres(error)) rethrow;
      print("COMMIT PREPARED '$gid' failed (${reason(error)}).");
      return false;
    }
  }

  @override
  Future<void> rollbackPrepared(String gid) async {
    // It said no out loud, so there is no promise of ours under this name - and undoing the name
    // could undo somebody else's job. Only a lost answer may hide a promise that landed.
    if (_answeredNo) return;
    try {
      await _finish("ROLLBACK PREPARED '$gid'");
    } catch (error) {
      if (!_cameFromPostgres(error)) rethrow;
      if (error is ServerException && error.code == undefinedObject) {
        return; // it never promised: nothing to undo
      }
      print("Not finished: ROLLBACK PREPARED '$gid' failed (${reason(error)}); undo it by hand.");
    }
  }

  // A new connection is in no transaction block until it is asked to be, which is where COMMIT
  // PREPARED and ROLLBACK PREPARED have to run.
  Future<void> _finish(String statement) =>
      _onItsOwnConnection(_commits, (connection) => connection.execute(statement));
}

// The coordinator's log: the decisions table in the hotel database (db/init.sql).
//
// Each decision is its own short transaction on a connection of the coordinator's own, so it is
// committed - and readable by anybody - before either database is told to finish.
class PostgresDecisionLog implements DecisionLog {
  PostgresDecisionLog(this._commits);

  final Connect _commits;

  @override
  Future<bool> write(String transaction, String decision) async {
    try {
      // runTx commits when the function returns, and rolls back when it throws.
      await _onItsOwnConnection(
          _commits,
          (connection) => connection.runTx((session) => session.execute(
              Sql.named('INSERT INTO decisions (reservation_id, decision) VALUES (@id, @decision)'),
              parameters: {'id': transaction, 'decision': decision})));
      return true;
    } catch (error) {
      if (!_cameFromPostgres(error)) rethrow;
      print('The decision $decision for $transaction was not written (${reason(error)}).');
      return false;
    }
  }
}
