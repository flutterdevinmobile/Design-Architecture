// P12b: the coordinator's two rules, with two databases that only write down what they were asked.
//
// The real databases are in the reference check; these tests are about the order of the messages,
// which is the whole of two-phase commit: nobody commits before everybody has promised, and the
// decision is written before anybody is told.
// Run them with the other tests from the hotel-booking folder:  dart test
import 'package:hotel_booking/api_commit.dart';
import 'package:test/test.dart';

// A participant that records each message in the SQL a real one would run, and votes as told.
// events is one list that both databases and the log write to, so a test sees every message in the
// order it was sent.
class RecordingDatabase implements Participant {
  RecordingDatabase(this.name, this._events, {bool votesYes = true}) : _votesYes = votesYes;

  @override
  final String name;
  final List<String> _events;
  final bool _votesYes;

  @override
  bool prepare(String gid) {
    _events.add("PREPARE TRANSACTION '$gid'");
    return _votesYes;
  }

  @override
  bool commitPrepared(String gid) {
    _events.add("COMMIT PREPARED '$gid'");
    return true;
  }

  @override
  void rollbackPrepared(String gid) {
    _events.add("ROLLBACK PREPARED '$gid'");
  }
}

// The decisions table, as lines in the same list.
class RecordingLog implements DecisionLog {
  RecordingLog(this._events);

  final List<String> _events;

  @override
  bool write(String transaction, String decision) {
    _events.add('decisions: $transaction $decision');
    return true;
  }
}

void main() {
  test('the decision is written before anybody is told to commit', () async {
    final events = <String>[];
    final coordinator = TwoPhaseCommit(RecordingLog(events));

    final outcome = await coordinator.commit(
        'R101', [RecordingDatabase('booking', events), RecordingDatabase('payment', events)]);

    expect(outcome, Outcome.committed);
    expect(events, [
      "PREPARE TRANSACTION 'booking-R101'",
      "PREPARE TRANSACTION 'payment-R101'",
      'decisions: R101 commit',
      "COMMIT PREPARED 'booking-R101'",
      "COMMIT PREPARED 'payment-R101'",
    ]);
  });

  test('a no from payments undoes the promise of bookings', () async {
    final events = <String>[];
    final coordinator = TwoPhaseCommit(RecordingLog(events));

    final outcome = await coordinator.commit('R101', [
      RecordingDatabase('booking', events),
      RecordingDatabase('payment', events, votesYes: false),
    ]);

    expect(outcome, Outcome.aborted);
    // The payments database is told to undo too: its promise may have landed even if its answer
    // did not. Nobody is ever told to commit.
    expect(events, [
      "PREPARE TRANSACTION 'booking-R101'",
      "PREPARE TRANSACTION 'payment-R101'",
      'decisions: R101 abort',
      "ROLLBACK PREPARED 'booking-R101'",
      "ROLLBACK PREPARED 'payment-R101'",
    ]);
  });
}
