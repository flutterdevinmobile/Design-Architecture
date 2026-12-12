// P12c Step 5: one counter per machine, stored beside a booking - a version vector.
//
// The hotel app is machine A. The front desk's tablet keeps its own copy of a booking when the Wi-Fi
// drops, accepts changes there and counts them as machine B. When it reconnects, its edit arrives with
// the version it was based on, and comparing the two versions counter by counter tells "you are
// behind" from "you two changed it without seeing each other".
import 'dart:math';

import 'domain.dart';

// This app's own name in a version. Two instances on one database are still one machine: they share
// one copy of every booking, so they share one counter.
const machine = 'A';

enum Comparison {
  same, // the edit saw exactly what is stored
  older, // the edit missed a change that is stored: refuse it
  newer, // the edit saw everything stored, and more
  clash, // each side has a change the other never saw: keep both
}

// Counter by counter; a machine missing from one side counts as 0 there.
Comparison compare(Map<String, int> basedOn, Map<String, int> stored) {
  final pairs = [
    for (final name in {...basedOn.keys, ...stored.keys})
      (mine: basedOn[name] ?? 0, theirs: stored[name] ?? 0),
  ];
  if (pairs.every((pair) => pair.mine == pair.theirs)) return Comparison.same;
  if (pairs.every((pair) => pair.mine <= pair.theirs)) return Comparison.older;
  if (pairs.every((pair) => pair.mine >= pair.theirs)) return Comparison.newer;
  return Comparison.clash;
}

// The version after this machine accepts an edit: every change either side has seen, plus one.
Map<String, int> advance(Map<String, int> basedOn, Map<String, int> stored) {
  final merged = {
    for (final name in {...basedOn.keys, ...stored.keys})
      name: max(basedOn[name] ?? 0, stored[name] ?? 0),
  };
  merged[machine] = (merged[machine] ?? 0) + 1;
  return {for (final name in merged.keys.toList()..sort()) name: merged[name]!};
}

// What the store holds for one reservation's special request, read under a row lock.
class SpecialRequestState {
  const SpecialRequestState(this.status, this.text, this.version);

  final ReservationStatus status;
  final String? text;
  final Map<String, int> version;
}

/// What happened to one edit.
///
///     Applied   the text and its new version are stored (also: the same edit sent again)
///     Stale     the edit was based on an older version: nothing changed, read it again
///     Clash     neither side saw the other: both are kept in clashes for the front desk
///     Ahead     the edit claims changes from this machine that it never made: refused
///     NotFound  no Confirmed reservation with this id
class SpecialRequestEdit {
  const SpecialRequestEdit(this.outcome, [this.text, this.version]);

  final String outcome;
  final String? text;
  final Map<String, int>? version;
}
