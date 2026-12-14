import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/course_summary.dart';

class CourseRepository {
  CourseRepository(this._db);

  final AppDatabase _db;

  Stream<Course?> watchById(int courseId) {
    final query = _db.select(_db.courses)..where((c) => c.id.equals(courseId));
    return query.watchSingleOrNull();
  }

  Future<void> addCourse({
    required int semesterId,
    required String title,
    required String code,
    required String instructor,
    required int credits,
    required String colorHex,
    String? defaultRoom,
  }) async {
    await _db.into(_db.courses).insert(
          CoursesCompanion.insert(
            semesterId: semesterId,
            title: title,
            code: code,
            instructor: instructor,
            credits: Value(credits),
            colorHex: colorHex,
            defaultRoom: Value(defaultRoom),
          ),
        );
  }

  /// Deletes a course; its sessions, assignments, projects and exams cascade.
  Future<void> deleteCourse(int courseId) async {
    await (_db.delete(_db.courses)..where((c) => c.id.equals(courseId))).go();
  }

  /// Courses of the semester with sessions and activity counts.
  Stream<List<CourseSummary>> watchSummaries(int semesterId) {
    final courses = _db.courses;
    final sessions = _db.timetableSessions;
    final assignments = _db.assignments;
    final projects = _db.projects;

    final query = _db.select(courses).join([
      leftOuterJoin(sessions, sessions.courseId.equalsExp(courses.id)),
      leftOuterJoin(assignments, assignments.courseId.equalsExp(courses.id)),
      leftOuterJoin(projects, projects.courseId.equalsExp(courses.id)),
    ])
      ..where(courses.semesterId.equals(semesterId))
      ..orderBy([OrderingTerm.asc(courses.title)]);

    return query.watch().map((rows) {
      // The triple join repeats rows, so collect by id to count correctly.
      final builders = <int, _SummaryBuilder>{};
      for (final row in rows) {
        final course = row.readTable(courses);
        final builder =
            builders.putIfAbsent(course.id, () => _SummaryBuilder(course));

        final session = row.readTableOrNull(sessions);
        if (session != null) builder.sessions[session.id] = session;

        final assignment = row.readTableOrNull(assignments);
        if (assignment != null && !assignment.isCompleted) {
          builder.pendingAssignmentIds.add(assignment.id);
        }

        final project = row.readTableOrNull(projects);
        if (project != null) builder.projectIds.add(project.id);
      }
      return [for (final builder in builders.values) builder.build()];
    });
  }
}

class _SummaryBuilder {
  _SummaryBuilder(this.course);

  final Course course;
  final Map<int, TimetableSession> sessions = {};
  final Set<int> pendingAssignmentIds = {};
  final Set<int> projectIds = {};

  CourseSummary build() {
    final sorted = sessions.values.toList()
      ..sort((a, b) {
        final byDay = a.dayOfWeek.compareTo(b.dayOfWeek);
        return byDay != 0 ? byDay : a.startTime.compareTo(b.startTime);
      });
    return CourseSummary(
      course: course,
      sessions: sorted,
      pendingAssignments: pendingAssignmentIds.length,
      projectCount: projectIds.length,
    );
  }
}

final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => CourseRepository(ref.watch(databaseProvider)),
);
