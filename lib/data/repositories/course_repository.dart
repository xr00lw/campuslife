import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';

class CourseRepository {
  CourseRepository(this._db);

  final AppDatabase _db;

  Stream<List<Course>> watchBySemester(int semesterId) {
    final query = _db.select(_db.courses)
      ..where((c) => c.semesterId.equals(semesterId))
      ..orderBy([(c) => OrderingTerm.asc(c.title)]);
    return query.watch();
  }
}

final courseRepositoryProvider = Provider<CourseRepository>(
  (ref) => CourseRepository(ref.watch(databaseProvider)),
);
