import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/exam_type.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/exam_item.dart';
import '../notifications/local_notification_service.dart';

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

  Future<void> addExam({
    required int courseId,
    required ExamType type,
    required DateTime date,
    required String classroom,
    String? seatNumber,
    String? topics,
  }) async {
    final id = await _db.into(_db.exams).insert(
          ExamsCompanion.insert(
            courseId: courseId,
            examType: type.value,
            examDate: date,
            classroom: classroom,
            seatNumber: Value(seatNumber),
            topics: Value(topics),
          ),
        );
    await LocalNotificationService.instance.scheduleAt(
      id: 200000 + id,
      title: 'Upcoming exam',
      body: type.value,
      reminderAt: date.subtract(const Duration(days: 1)),
    );
  }

  Future<void> deleteExam(int examId) async {
    await LocalNotificationService.instance.cancel(200000 + examId);
    await (_db.delete(_db.exams)..where((e) => e.id.equals(examId))).go();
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
