import '../../../core/utils/time_utils.dart';

/// A session's id and its "HH:mm" start/end, for overlap checks.
typedef TimeSlot = ({int id, String start, String end});

/// Ids of sessions that overlap with at least one other session.
///
/// Slots that merely touch (one ends when the next starts) don't conflict.
Set<int> findConflictingIds(List<TimeSlot> slots) {
  final conflicting = <int>{};
  for (var i = 0; i < slots.length; i++) {
    for (var j = i + 1; j < slots.length; j++) {
      if (_overlaps(slots[i], slots[j])) {
        conflicting
          ..add(slots[i].id)
          ..add(slots[j].id);
      }
    }
  }
  return conflicting;
}

bool _overlaps(TimeSlot a, TimeSlot b) {
  return minutesOfDay(a.start) < minutesOfDay(b.end) &&
      minutesOfDay(b.start) < minutesOfDay(a.end);
}
