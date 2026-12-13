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
}

final semesterRepositoryProvider = Provider<SemesterRepository>(
  (ref) => SemesterRepository(ref.watch(databaseProvider)),
);

/// The active semester, streamed so screens react to archiving.
final activeSemesterProvider = StreamProvider<Semester?>(
  (ref) => ref.watch(semesterRepositoryProvider).watchActive(),
);
