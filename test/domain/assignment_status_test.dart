import 'package:campuslife/domain/enums/assignment_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime(2026, 11, 9, 12);
  final future = now.add(const Duration(days: 3));
  final past = now.subtract(const Duration(days: 1));

  AssignmentStatus status({
    bool completed = false,
    DateTime? original,
    DateTime? extended,
    int done = 0,
  }) {
    return computeAssignmentStatus(
      isCompleted: completed,
      originalDeadline: original ?? future,
      extendedDeadline: extended,
      doneChecklistItems: done,
      now: now,
    );
  }

  test('completed wins over everything', () {
    expect(
      status(completed: true, original: past),
      AssignmentStatus.completed,
    );
  });

  test('overdue when past the original deadline with no extension', () {
    expect(status(original: past), AssignmentStatus.overdue);
  });

  test('overdue when the extension has also passed', () {
    expect(status(original: past, extended: past), AssignmentStatus.overdue);
  });

  test('extended when the original passed but the extension is running', () {
    expect(status(original: past, extended: future), AssignmentStatus.extended);
  });

  test('in progress when some checklist items are done', () {
    expect(status(done: 2), AssignmentStatus.inProgress);
  });

  test('not started when nothing is done', () {
    expect(status(), AssignmentStatus.notStarted);
  });
}
