import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/assignment_status.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/assignment_item.dart';
import '../notifications/local_notification_service.dart';

class AssignmentRepository {
  AssignmentRepository(this._db);

  final AppDatabase _db;

  /// All assignments of the semester with checklist and status.
  Stream<List<AssignmentItem>> watchBySemester(int semesterId) {
    return _watch(_db.courses.semesterId.equals(semesterId));
  }

  /// Assignments of one course with checklist and status.
  Stream<List<AssignmentItem>> watchByCourse(int courseId) {
    return _watch(_db.assignments.courseId.equals(courseId));
  }

  Stream<List<AssignmentItem>> _watch(Expression<bool> filter) {
    final assignments = _db.assignments;
    final courses = _db.courses;
    final checklist = _db.checklistItems;

    final query = _db.select(assignments).join([
      innerJoin(courses, courses.id.equalsExp(assignments.courseId)),
      leftOuterJoin(checklist, checklist.assignmentId.equalsExp(assignments.id)),
    ])
      ..where(filter)
      ..orderBy([OrderingTerm.asc(assignments.originalDeadline)]);

    return query.watch().map((rows) {
      final builders = <int, _ItemBuilder>{};
      for (final row in rows) {
        final assignment = row.readTable(assignments);
        final builder = builders.putIfAbsent(
          assignment.id,
          () => _ItemBuilder(assignment, row.readTable(courses)),
        );
        final item = row.readTableOrNull(checklist);
        if (item != null) builder.checklist.add(item);
      }
      final now = DateTime.now();
      return [for (final builder in builders.values) builder.build(now)];
    });
  }

  /// Creates an assignment with its checklist questions, in order.
  Future<void> addAssignment({
    required int courseId,
    required String title,
    String? description,
    required DateTime deadline,
    List<String> checklist = const [],
  }) async {
    final assignmentId = await _db.transaction(() async {
      final assignmentId = await _db.into(_db.assignments).insert(
            AssignmentsCompanion.insert(
              courseId: courseId,
              title: title,
              description: Value(description),
              originalDeadline: deadline,
            ),
          );
      for (var i = 0; i < checklist.length; i++) {
        await _db.into(_db.checklistItems).insert(
              ChecklistItemsCompanion.insert(
                assignmentId: assignmentId,
                title: checklist[i],
                sortOrder: Value(i),
              ),
            );
      }
      return assignmentId;
    });
    await _scheduleAssignment(assignmentId, title, deadline, false);
  }

  Future<void> deleteAssignment(int assignmentId) async {
    await LocalNotificationService.instance.cancel(100000 + assignmentId);
    await (_db.delete(_db.assignments)..where((a) => a.id.equals(assignmentId)))
        .go();
  }

  Future<void> setChecklistItemDone(int itemId, bool isDone) {
    return (_db.update(_db.checklistItems)..where((t) => t.id.equals(itemId)))
        .write(ChecklistItemsCompanion(isDone: Value(isDone)));
  }

  Future<void> setCompleted(int assignmentId, bool isCompleted) async {
    await (_db.update(_db.assignments)
          ..where((t) => t.id.equals(assignmentId)))
        .write(AssignmentsCompanion(isCompleted: Value(isCompleted)));
    if (isCompleted) {
      await LocalNotificationService.instance.cancel(100000 + assignmentId);
    } else {
      final item = await (_db.select(_db.assignments)
            ..where((a) => a.id.equals(assignmentId)))
          .getSingle();
      await _scheduleAssignment(assignmentId, item.title,
          item.extendedDeadline ?? item.originalDeadline, false);
    }
  }

  /// Records an extension. The original deadline is kept untouched.
  Future<void> extendDeadline({
    required int assignmentId,
    required DateTime newDeadline,
    String? reason,
  }) async {
    await (_db.update(_db.assignments)
          ..where((t) => t.id.equals(assignmentId)))
        .write(
      AssignmentsCompanion(
        extendedDeadline: Value(newDeadline),
        extensionReason: Value(reason),
      ),
    );
    final item = await (_db.select(_db.assignments)
          ..where((a) => a.id.equals(assignmentId)))
        .getSingle();
    await _scheduleAssignment(assignmentId, item.title, newDeadline, item.isCompleted);
  }

  Future<void> _scheduleAssignment(
      int id, String title, DateTime deadline, bool completed) async {
    if (completed) {
      await LocalNotificationService.instance.cancel(100000 + id);
      return;
    }
    await LocalNotificationService.instance.scheduleAt(
      id: 100000 + id,
      title: 'Assignment deadline: $title',
      body: 'Your assignment deadline is approaching.',
      reminderAt: deadline.subtract(const Duration(days: 1)),
    );
  }
}

/// Groups joined rows into one item per assignment.
class _ItemBuilder {
  _ItemBuilder(this.assignment, this.course);

  final Assignment assignment;
  final Course course;
  final List<ChecklistItem> checklist = [];

  AssignmentItem build(DateTime now) {
    final sorted = [...checklist]
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return AssignmentItem(
      assignment: assignment,
      course: course,
      checklist: sorted,
      status: computeAssignmentStatus(
        isCompleted: assignment.isCompleted,
        originalDeadline: assignment.originalDeadline,
        extendedDeadline: assignment.extendedDeadline,
        doneChecklistItems: sorted.where((item) => item.isDone).length,
        now: now,
      ),
    );
  }
}

final assignmentRepositoryProvider = Provider<AssignmentRepository>(
  (ref) => AssignmentRepository(ref.watch(databaseProvider)),
);
