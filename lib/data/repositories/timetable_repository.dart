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
    final sessions = _db.timetableSessions;
    final courses = _db.courses;

    final query = _db.select(sessions).join([
      innerJoin(courses, courses.id.equalsExp(sessions.courseId)),
    ])
      ..where(
        courses.semesterId.equals(semesterId) &
            sessions.dayOfWeek.equals(dayOfWeek),
      )
      ..orderBy([OrderingTerm.asc(sessions.startTime)]);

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
