import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/exam_item.dart';

class ExamRepository {
  ExamRepository(this._db);

  final AppDatabase _db;

  /// All exams of the semester, earliest first.
  Stream<List<ExamItem>> watchBySemester(int semesterId) {
    final exams = _db.exams;
    final courses = _db.courses;

    final query = _db.select(exams).join([
      innerJoin(courses, courses.id.equalsExp(exams.courseId)),
    ])
      ..where(courses.semesterId.equals(semesterId))
      ..orderBy([OrderingTerm.asc(exams.examDate)]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              ExamItem(
                exam: row.readTable(exams),
                course: row.readTable(courses),
              ),
          ],
        );
  }
}

final examRepositoryProvider = Provider<ExamRepository>(
  (ref) => ExamRepository(ref.watch(databaseProvider)),
);
