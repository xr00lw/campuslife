import '../../domain/enums/assignment_status.dart';
import '../database/app_database.dart';

/// An assignment with its course, checklist progress and computed status.
class AssignmentItem {
  const AssignmentItem({
    required this.assignment,
    required this.course,
    required this.doneCount,
    required this.totalCount,
    required this.status,
  });

  final Assignment assignment;
  final Course course;
  final int doneCount;
  final int totalCount;
  final AssignmentStatus status;

  DateTime get effectiveDeadline =>
      assignment.extendedDeadline ?? assignment.originalDeadline;

  double get progress {
    if (totalCount == 0) return assignment.isCompleted ? 1 : 0;
    return doneCount / totalCount;
  }
}
