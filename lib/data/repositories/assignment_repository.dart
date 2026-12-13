import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/assignment_status.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/assignment_item.dart';

class AssignmentRepository {
  AssignmentRepository(this._db);

  final AppDatabase _db;

  /// All assignments of the semester with checklist progress and status.
  Stream<List<AssignmentItem>> watchBySemester(int semesterId) {
    final assignments = _db.assignments;
    final courses = _db.courses;
    final checklist = _db.checklistItems;

    final query = _db.select(assignments).join([
      innerJoin(courses, courses.id.equalsExp(assignments.courseId)),
      leftOuterJoin(checklist, checklist.assignmentId.equalsExp(assignments.id)),
    ])
      ..where(courses.semesterId.equals(semesterId));

    return query.watch().map((rows) {
      final progress = <int, _Progress>{};
      for (final row in rows) {
        final assignment = row.readTable(assignments);
        final entry = progress.putIfAbsent(
          assignment.id,
          () => _Progress(assignment, row.readTable(courses)),
        );
        final item = row.readTableOrNull(checklist);
        if (item != null) {
          entry.total++;
          if (item.isDone) entry.done++;
        }
      }
      final now = DateTime.now();
      return [for (final entry in progress.values) entry.toItem(now)];
    });
  }
}

/// Accumulates checklist counts while grouping joined rows.
class _Progress {
  _Progress(this.assignment, this.course);

  final Assignment assignment;
  final Course course;
  int done = 0;
  int total = 0;

  AssignmentItem toItem(DateTime now) {
    return AssignmentItem(
      assignment: assignment,
      course: course,
      doneCount: done,
      totalCount: total,
      status: computeAssignmentStatus(
        isCompleted: assignment.isCompleted,
        originalDeadline: assignment.originalDeadline,
        extendedDeadline: assignment.extendedDeadline,
        doneChecklistItems: done,
        now: now,
      ),
    );
  }
}

final assignmentRepositoryProvider = Provider<AssignmentRepository>(
  (ref) => AssignmentRepository(ref.watch(databaseProvider)),
);
