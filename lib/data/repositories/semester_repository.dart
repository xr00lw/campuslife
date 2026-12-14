import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class SemesterRepository {
  SemesterRepository(this._db);

  final AppDatabase _db;

  /// The one non-archived semester, or null before onboarding finishes.
  Stream<Semester?> watchActive() {
    final query = _db.select(_db.semesters)
      ..where((s) => s.isArchived.equals(false))
      ..limit(1);
    return query.watchSingleOrNull();
  }

  /// Archived semesters, most recent first.
  Stream<List<Semester>> watchArchived() {
    final query = _db.select(_db.semesters)
      ..where((s) => s.isArchived.equals(true))
      ..orderBy([(s) => OrderingTerm.desc(s.endDate)]);
    return query.watch();
  }

  /// Archives the active semester and freezes its credit total.
  /// Its courses and grades stay stored; the dashboard becomes empty.
  Future<void> archiveActive() {
    return _db.transaction(() async {
      final active = await (_db.select(_db.semesters)
            ..where((s) => s.isArchived.equals(false))
            ..limit(1))
          .getSingleOrNull();
      if (active == null) return;

      final courses = await (_db.select(_db.courses)
            ..where((c) => c.semesterId.equals(active.id)))
          .get();
      final credits = courses.fold<int>(0, (sum, c) => sum + c.credits);

      await (_db.update(_db.semesters)..where((s) => s.id.equals(active.id)))
          .write(
        SemestersCompanion(
          isArchived: const Value(true),
          totalCredits: Value(credits),
        ),
      );
    });
  }

  Future<void> createSemester({
    required String title,
    required DateTime start,
    required DateTime end,
  }) async {
    await _db.into(_db.semesters).insert(
          SemestersCompanion.insert(
            title: title,
            startDate: start,
            endDate: end,
          ),
        );
  }
}

final semesterRepositoryProvider = Provider<SemesterRepository>(
  (ref) => SemesterRepository(ref.watch(databaseProvider)),
);

/// The active semester, streamed so screens react to archiving.
final activeSemesterProvider = StreamProvider<Semester?>(
  (ref) => ref.watch(semesterRepositoryProvider).watchActive(),
);

final archivedSemestersProvider = StreamProvider<List<Semester>>(
  (ref) => ref.watch(semesterRepositoryProvider).watchArchived(),
);
