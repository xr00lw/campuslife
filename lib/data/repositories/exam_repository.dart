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
    return _watch(_db.courses.semesterId.equals(semesterId));
  }

  /// Exams of one course, earliest first.
  Stream<List<ExamItem>> watchByCourse(int courseId) {
    return _watch(_db.exams.courseId.equals(courseId));
  }

  Stream<List<ExamItem>> _watch(Expression<bool> filter) {
    final exams = _db.exams;
    final courses = _db.courses;

    final query = _db.select(exams).join([
      innerJoin(courses, courses.id.equalsExp(exams.courseId)),
    ])
      ..where(filter)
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

  /// Saves the 0-100 study progress slider value.
  Future<void> setPrepPercent(int examId, int percent) {
    return (_db.update(_db.exams)..where((e) => e.id.equals(examId)))
        .write(ExamsCompanion(prepPercent: Value(percent.clamp(0, 100))));
  }
}

final examRepositoryProvider = Provider<ExamRepository>(
  (ref) => ExamRepository(ref.watch(databaseProvider)),
);
