import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables.dart';

part 'app_database.g.dart';

/// Local SQLite database (offline-first, no backend).
///
/// Generate `app_database.g.dart` with:
/// `dart run build_runner build --delete-conflicting-outputs`
@DriftDatabase(
  tables: [
    Semesters,
    Courses,
    TimetableSessions,
    Assignments,
    ChecklistItems,
    Projects,
    ProjectPhases,
    ProjectTasks,
    Exams,
    Events,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'campuslife'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        beforeOpen: (details) async {
          // SQLite ignores foreign keys (and ON DELETE CASCADE) by default.
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
