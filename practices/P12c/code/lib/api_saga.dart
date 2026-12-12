/// P12c Steps 3 and 4: the booking as a saga, run by an orchestrator inside the app.
///
/// The card company will not hold a transaction open for the hotel, so a booking is three local
/// transactions, each committed at once: hold the room, take the deposit, confirm. When a later step
/// is refused, the earlier ones are made amends for - the room is let go, the deposit refunded.
///
/// How far each booking got is a row in saga_runs, written in the same hotel transaction as the
/// step's own change. A restarted app reads those rows and carries every unfinished booking on from
/// where it was.
library;

import 'dart:async';

import 'package:postgres/postgres.dart' hide DateRange; // the stay is our own DateRange

import 'payments/payments.dart';
import 'reservations/reservations.dart';
import 'rooms/rooms.dart';

/// The states of a run, as saga_runs.state writes them. A booking that goes well passes through the
/// first three, in order; one that was not made ends in the last three. Those describe only the
/// money: the room was let go in the transaction that decided "not booked".
enum SagaState {
  roomReserved('room_reserved'),
  charged('charged'),
  done('done'),
  compensating('compensating'),
  compensated('compensated'),
  stuck('stuck');

  const SagaState(this.value);

  final String value;
}

const unfinishedStates = {SagaState.roomReserved, SagaState.charged, SagaState.compensating};

/// What the guest is told - written down with the decision, so a repeat is told the same.
enum Outcome {
  booked('Booked'),
  depositDeclined('DepositDeclined'),
  // A charge and its refund are not P12b's Unavailable or NotBooked, which promised "nothing was taken":
  // they get titles of their own, and the old titles keep their meaning.
  roomWithdrawn('RoomWithdrawn'),
  depositUnconfirmed('DepositUnconfirmed');

  const Outcome(this.value);

  // As saga_runs.outcome writes it.
  final String value;
}

/// One row of saga_runs. The amount is in cents, as everywhere in the Dart app.
class SagaRun {
  const SagaRun(this.reservationId, this.state, this.guestEmail, this.amountCents,
      this.chargeRequest,
      {this.refundRequest, this.outcome, this.note});

  final String reservationId;
  final SagaState state;
  final String guestEmail;
  final int amountCents;
  final String chargeRequest;
  final String? refundRequest;
  final Outcome? outcome;
  final String? note;

  // The run with what a step decided written onto it; everything else stays as it was.
  SagaRun copyWith({SagaState? state, String? refundRequest, Outcome? outcome, String? note}) =>
      SagaRun(reservationId, state ?? this.state, guestEmail, amountCents, chargeRequest,
          refundRequest: refundRequest ?? this.refundRequest,
          outcome: outcome ?? this.outcome,
          note: note ?? this.note);
}

/// saga_runs, on one hotel transaction. A map in memory answers at once, the database later (a
/// Future), so every answer is FutureOr - the same deal ReservationStore makes.
abstract interface class SagaLog {
  FutureOr<void> start(SagaRun run);

  /// Compare-and-set: writes run (its new state and fields) only if the row is still in fromState.
  /// False means another driver moved it first, and this one must stop.
  FutureOr<bool> move(SagaRun run, SagaState fromState);

  FutureOr<SagaRun?> find(String reservationId);

  FutureOr<List<SagaRun>> unfinished();
}

/// What one hotel transaction can touch: the booking rule, the idempotency keys and saga_runs.
class HotelWork {
  HotelWork(this.service, this.keys, this.runs);

  final BookingService service;
  final IdempotencyStore keys;
  final SagaLog runs;
}

/// Runs the work in one hotel transaction and commits when it returns; an exception rolls it all
/// back.
typedef Hotel = Future<T> Function<T>(FutureOr<T> Function(HotelWork work) work);

/// Another driver moved this run first. Thrown inside the step's transaction, so it rolls back.
class LostRace implements Exception {
  LostRace(this.message);

  final String message;

  @override
  String toString() => 'LostRace: $message';
}

/// What a booking request is answered.
///
///     outcome      the saga decided: booked, depositDeclined, roomWithdrawn or depositUnconfirmed
///     refused      InvalidDates or Unavailable, before anything was written
///     inProgress   a repeat of a booking that is still being made, or a driver that lost a race
///     keyReused    the Idempotency-Key belongs to a different request
class SagaAnswer {
  const SagaAnswer(
      {this.reservationId,
      this.outcome,
      this.refused,
      this.inProgress = false,
      this.keyReused = false});

  final String? reservationId;
  final Outcome? outcome;
  final String? refused;
  final bool inProgress;
  final bool keyReused;

  // The demo's words, as P12 printed them: "Accepted R101", "Unavailable", "InvalidDates".
  @override
  String toString() {
    if (outcome == Outcome.booked) return 'Accepted $reservationId';
    if (outcome case final decided?) return decided.value;
    if (refused case final reason?) return reason;
    return inProgress ? 'BookingInProgress' : 'IdempotencyKeyReused';
  }
}

/// The orchestrator. afterCharge is where Step 4's crash switch stops the app; roomsChanged is called
/// after every committed step that held or let go of a room (the search cache).
class BookingSaga {
  BookingSaga(this._hotel, this._card,
      {void Function(String chargeRequest)? afterCharge, FutureOr<void> Function()? roomsChanged})
      : _afterCharge = afterCharge,
        _roomsChanged = roomsChanged;

  final Hotel _hotel;
  final CardCompany _card;
  final void Function(String chargeRequest)? _afterCharge;
  final FutureOr<void> Function()? _roomsChanged;

  Future<SagaAnswer> book(Guest guest, Room room, DateRange stay,
      {String? key, String requestHash = ''}) async {
    final started =
        await _hotel<Object>((work) => _hold(work, guest, room, stay, key, requestHash));
    if (started is SagaAnswer) return started;
    final run = started as SagaRun;
    await _roomsChanged?.call();
    await _drive(run);
    return _hotel(
        (work) async => answer(await work.runs.find(run.reservationId), run.reservationId));
  }

  /// At start, before the app takes requests: every unfinished run, driven on from its state.
  /// Returns (reservation, state it was found in, state it ended in) for each.
  Future<List<(String, SagaState, SagaState)>> resumeUnfinished() async {
    final resumed = <(String, SagaState, SagaState)>[];
    for (final run in await _hotel<List<SagaRun>>((work) => work.runs.unfinished())) {
      await _drive(run);
      final after = await _hotel<SagaRun?>((work) => work.runs.find(run.reservationId));
      resumed.add((run.reservationId, run.state, after!.state));
    }
    return resumed;
  }

  // ---------------------------------------------------------------- step 1, in the request's transaction

  // The run when the room is held; otherwise the SagaAnswer to give, with nothing left behind.
  Future<Object> _hold(HotelWork work, Guest guest, Room room, DateRange stay, String? key,
      String requestHash) async {
    if (key != null) {
      final claim = await work.keys.claim(key, requestHash);
      if (!claim.claimed) {
        if (claim.storedHash != requestHash) return const SagaAnswer(keyReused: true);
        final made = claim.storedReservationId;
        return answer(made == null ? null : await work.runs.find(made), made);
      }
    }
    final held = await work.service.hold(guest, room, stay);
    final reservationId = held.reservationId;
    if (reservationId == null) {
      // Refused before anything was written: a later attempt may try again.
      if (key != null) await work.keys.release(key);
      return SagaAnswer(refused: held.outcome);
    }
    // The reservation (Pending), its run and its key: one transaction, because they share a database.
    final run = SagaRun(reservationId, SagaState.roomReserved, guest.email,
        depositPerNightCents * stay.nights(), 'c-$reservationId');
    await work.runs.start(run);
    if (key != null) await work.keys.complete(key, reservationId);
    return run;
  }

  // ---------------------------------------------------------------- steps 2 to 4

  Future<void> _drive(SagaRun run) async {
    // Each step hands on the run as it now stands, so the next step writes what this one decided.
    var current = run;
    try {
      if (current.state == SagaState.roomReserved) current = await _charge(current);
      if (current.state == SagaState.charged) current = await _confirm(current);
      if (current.state == SagaState.compensating) await _refund(current);
    } on LostRace {
      // Another driver has this run; its decision is in saga_runs for the answer.
    }
  }

  Future<SagaRun> _charge(SagaRun run) async {
    // The request id was made once, in step 1, and is sent unchanged on every attempt: the card
    // company answers a charge it has already made from its own record, and takes nothing twice.
    final status =
        await _card.charge(run.chargeRequest, run.reservationId, run.guestEmail, run.amountCents);
    if (status == ChargeStatus.charged) {
      _afterCharge?.call(run.chargeRequest);
      final moved = run.copyWith(state: SagaState.charged);
      await _hotel<void>((work) => move(work, moved, SagaState.roomReserved));
      return moved;
    }
    if (status == ChargeStatus.declined) {
      // Nothing was taken, so nothing is owed: straight to compensated.
      return _notBooked(
          run.copyWith(state: SagaState.compensated, outcome: Outcome.depositDeclined),
          SagaState.roomReserved);
    }
    // Unavailable: nobody knows whether the money moved. The amends assume it did - a refund of a
    // charge the card company never made voids it instead.
    return _notBooked(
        run.copyWith(
            state: SagaState.compensating,
            outcome: Outcome.depositUnconfirmed,
            refundRequest: 'r-${run.reservationId}'),
        SagaState.roomReserved);
  }

  Future<SagaRun> _confirm(SagaRun run) async {
    Future<SagaRun> confirm(HotelWork work) async {
      if (await work.service.canConfirm(run.reservationId)) {
        final booked = run.copyWith(state: SagaState.done, outcome: Outcome.booked);
        await move(work, booked, SagaState.charged); // the first write of the step
        await work.service.confirm(run.reservationId); // Confirmed, and the outbox row
        return booked;
      }
      // The front desk says no: the room went out of service while the deposit was being taken.
      final refused = run.copyWith(
          state: SagaState.compensating,
          outcome: Outcome.roomWithdrawn,
          refundRequest: 'r-${run.reservationId}');
      await decideNotBooked(work, refused, SagaState.charged);
      return refused;
    }

    final decided = await _hotel(confirm);
    await _roomsChanged?.call();
    return decided;
  }

  Future<void> _refund(SagaRun run) async {
    final refundRequest = run.refundRequest ?? 'r-${run.reservationId}';
    final status = await _card.refund(
        refundRequest, run.chargeRequest, run.reservationId, run.guestEmail, run.amountCents);
    if (status == RefundStatus.refunded) {
      await _hotel<void>(
          (work) => move(work, run.copyWith(state: SagaState.compensated), SagaState.compensating));
    } else if (status == RefundStatus.refused) {
      // Retrying will not help: the card is closed. Written down, so a person finds it.
      final note = 'refund $refundRequest refused: the card is closed';
      await _hotel<void>((work) => move(
          work, run.copyWith(state: SagaState.stuck, note: note), SagaState.compensating));
    }
    // Unavailable: the run stays compensating, and the next start tries the refund again.
  }

  Future<SagaRun> _notBooked(SagaRun decided, SagaState fromState) async {
    await _hotel<void>((work) => decideNotBooked(work, decided, fromState));
    await _roomsChanged?.call();
    return decided;
  }
}

/// The compare-and-set, always a step's first write: if another driver got there first, the whole
/// transaction rolls back and this driver stops.
Future<void> move(HotelWork work, SagaRun run, SagaState fromState) async {
  if (!await work.runs.move(run, fromState)) {
    throw LostRace('${run.reservationId} is no longer ${fromState.value}');
  }
}

/// The decision "not booked", in one transaction: the run's new state, the room let go, the key
/// freed. The room does not wait for the refund - that is the card company's business, and may take
/// a while.
Future<void> decideNotBooked(HotelWork work, SagaRun decided, SagaState fromState) async {
  await move(work, decided, fromState);
  await work.service.release(decided.reservationId);
  await work.keys.releaseFor(decided.reservationId);
}

/// What a request - or a repeat with the same key - is told about one run.
SagaAnswer answer(SagaRun? run, String? reservationId) {
  if (run == null) {
    // A key from before the saga: P11's answer.
    return SagaAnswer(reservationId: reservationId, outcome: Outcome.booked);
  }
  if (run.outcome == null) return SagaAnswer(reservationId: reservationId, inProgress: true);
  return SagaAnswer(reservationId: reservationId, outcome: run.outcome);
}

// ---------------------------------------------------------------- where the runs are kept

/// saga_runs in the hotel database, on the session of the step's own transaction.
class PostgresSagaLog implements SagaLog {
  PostgresSagaLog(this._db);

  final Session _db;

  // amount is euros in the table and cents in Dart: it changes units here, in SQL, at the table's edge.
  static const _columns = 'reservation_id, state, guest_email, CAST(amount * 100 AS integer), '
      'charge_request, refund_request, outcome, note';

  @override
  Future<void> start(SagaRun run) async {
    await _db.execute(
        Sql.named('INSERT INTO saga_runs (reservation_id, state, guest_email, amount, charge_request) '
            'VALUES (@id, @state, @guest, @cents / 100.0, @charge)'),
        parameters: {
          'id': run.reservationId,
          'state': run.state.value,
          'guest': run.guestEmail,
          'cents': run.amountCents,
          'charge': run.chargeRequest,
        });
  }

  @override
  Future<bool> move(SagaRun run, SagaState fromState) async {
    final changed = await _db.execute(
        Sql.named('UPDATE saga_runs SET state = @state, refund_request = @refund, '
            'outcome = @outcome, note = @note, updated_at = now() '
            'WHERE reservation_id = @id AND state = @fromState'),
        parameters: {
          'state': run.state.value,
          'refund': run.refundRequest,
          'outcome': run.outcome?.value,
          'note': run.note,
          'id': run.reservationId,
          'fromState': fromState.value,
        });
    return changed.affectedRows == 1;
  }

  @override
  Future<SagaRun?> find(String reservationId) async {
    final rows = await _db.execute(
        Sql.named('SELECT $_columns FROM saga_runs WHERE reservation_id = @id'),
        parameters: {'id': reservationId});
    return rows.isEmpty ? null : _toRun(rows.first);
  }

  @override
  Future<List<SagaRun>> unfinished() async {
    final rows = await _db.execute('SELECT $_columns FROM saga_runs '
        "WHERE state IN ('room_reserved', 'charged', 'compensating') ORDER BY reservation_id");
    return [for (final row in rows) _toRun(row)];
  }
}

SagaRun _toRun(ResultRow row) {
  final [reservationId, state, guestEmail, amountCents, chargeRequest, refundRequest, outcome, note] =
      row;
  return SagaRun(reservationId as String, SagaState.values.firstWhere((known) => known.value == state),
      guestEmail as String, amountCents as int, chargeRequest as String,
      refundRequest: refundRequest as String?,
      outcome: outcome == null ? null : Outcome.values.firstWhere((known) => known.value == outcome),
      note: note as String?);
}

/// saga_runs in a map, for the demo, the race and the tests.
///
/// No lock, and none is needed: Dart runs one request's code at a time on this isolate, and there is
/// no await between reading a run's state and replacing it.
class InMemorySagaLog implements SagaLog {
  final Map<String, SagaRun> runs = {};

  @override
  void start(SagaRun run) {
    runs[run.reservationId] = run;
  }

  @override
  bool move(SagaRun run, SagaState fromState) {
    if (runs[run.reservationId]!.state != fromState) return false;
    runs[run.reservationId] = run;
    return true;
  }

  @override
  SagaRun? find(String reservationId) => runs[reservationId];

  @override
  List<SagaRun> unfinished() =>
      runs.values.where((run) => unfinishedStates.contains(run.state)).toList()
        ..sort((a, b) => a.reservationId.compareTo(b.reservationId));
}
