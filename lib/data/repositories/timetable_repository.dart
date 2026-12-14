import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/class_session.dart';

class TimetableRepository {
  TimetableRepository(this._db);

  final AppDatabase _db;

  /// Sessions of the semester on [dayOfWeek] (1 = Saturday ... 7 = Friday),
  /// ordered by start time.
  Stream<List<ClassSession>> watchForDay(int semesterId, int dayOfWeek) {
    return _watch(
      _db.courses.semesterId.equals(semesterId) &
          _db.timetableSessions.dayOfWeek.equals(dayOfWeek),
    );
  }

  /// Every session of the semester, ordered by day and start time.
  Stream<List<ClassSession>> watchForSemester(int semesterId) {
    return _watch(_db.courses.semesterId.equals(semesterId));
  }

  /// Sessions of one course, ordered by day and start time.
  Stream<List<TimetableSession>> watchForCourse(int courseId) {
    final sessions = _db.timetableSessions;
    final query = _db.select(sessions)
      ..where((s) => s.courseId.equals(courseId))
      ..orderBy([
        (s) => OrderingTerm.asc(s.dayOfWeek),
        (s) => OrderingTerm.asc(s.startTime),
      ]);
    return query.watch();
  }

  Future<void> addSession({
    required int courseId,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String classroom,
    bool repeatWeekly = true,
  }) async {
    await _db.into(_db.timetableSessions).insert(
          TimetableSessionsCompanion.insert(
            courseId: courseId,
            dayOfWeek: dayOfWeek,
            startTime: startTime,
            endTime: endTime,
            classroom: classroom,
            repeatWeekly: Value(repeatWeekly),
          ),
        );
  }

  Stream<List<ClassSession>> _watch(Expression<bool> filter) {
    final sessions = _db.timetableSessions;
    final courses = _db.courses;

    final query = _db.select(sessions).join([
      innerJoin(courses, courses.id.equalsExp(sessions.courseId)),
    ])
      ..where(filter)
      ..orderBy([
        OrderingTerm.asc(sessions.dayOfWeek),
        OrderingTerm.asc(sessions.startTime),
      ]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              ClassSession(
                session: row.readTable(sessions),
                course: row.readTable(courses),
              ),
          ],
        );
  }
}

final timetableRepositoryProvider = Provider<TimetableRepository>(
  (ref) => TimetableRepository(ref.watch(databaseProvider)),
);
