import '../../domain/enums/assignment_status.dart';
import '../database/app_database.dart';

/// An assignment with its course, checklist and computed status.
class AssignmentItem {
  const AssignmentItem({
    required this.assignment,
    required this.course,
    required this.checklist,
    required this.status,
  });

  final Assignment assignment;
  final Course course;

  /// Ordered by `sort_order`.
  final List<ChecklistItem> checklist;
  final AssignmentStatus status;

  int get totalCount => checklist.length;
  int get doneCount => checklist.where((item) => item.isDone).length;

  DateTime get effectiveDeadline =>
      assignment.extendedDeadline ?? assignment.originalDeadline;

  double get progress {
    if (totalCount == 0) return assignment.isCompleted ? 1 : 0;
    return doneCount / totalCount;
  }
}
