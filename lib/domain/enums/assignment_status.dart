/// Status of an assignment, derived at runtime (never stored).
enum AssignmentStatus { notStarted, inProgress, completed, overdue, extended }

/// Applies the computed-status rules from the database schema:
///
/// - Completed: turned in.
/// - Overdue: not completed and past `extended ?? original` deadline.
/// - Extended: not completed with a deadline extension still running.
/// - In progress: some checklist items checked.
/// - Not started: nothing checked.
AssignmentStatus computeAssignmentStatus({
  required bool isCompleted,
  required DateTime originalDeadline,
  DateTime? extendedDeadline,
  required int doneChecklistItems,
  required DateTime now,
}) {
  if (isCompleted) return AssignmentStatus.completed;

  final effectiveDeadline = extendedDeadline ?? originalDeadline;
  if (now.isAfter(effectiveDeadline)) return AssignmentStatus.overdue;
  if (extendedDeadline != null) return AssignmentStatus.extended;
  if (doneChecklistItems > 0) return AssignmentStatus.inProgress;
  return AssignmentStatus.notStarted;
}
