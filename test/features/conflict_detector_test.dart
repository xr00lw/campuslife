import 'package:campuslife/features/timetable/application/conflict_detector.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('overlapping sessions are both reported', () {
    final conflicts = findConflictingIds([
      (id: 1, start: '08:00', end: '10:00'),
      (id: 2, start: '09:30', end: '11:00'),
      (id: 3, start: '13:00', end: '14:00'),
    ]);
    expect(conflicts, {1, 2});
  });

  test('back-to-back sessions do not conflict', () {
    final conflicts = findConflictingIds([
      (id: 1, start: '08:00', end: '10:00'),
      (id: 2, start: '10:00', end: '12:00'),
    ]);
    expect(conflicts, isEmpty);
  });

  test('a session containing another conflicts with it', () {
    final conflicts = findConflictingIds([
      (id: 1, start: '08:00', end: '12:00'),
      (id: 2, start: '09:00', end: '10:00'),
    ]);
    expect(conflicts, {1, 2});
  });
}
