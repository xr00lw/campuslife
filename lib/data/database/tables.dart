import 'package:drift/drift.dart';

/// Drift table definitions, mirroring DATABASE_SCHEMA.md.

class Semesters extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime()();
  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();
  RealColumn get gpa => real().nullable()();
  IntColumn get totalCredits => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class Courses extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get semesterId =>
      integer().references(Semesters, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get code => text()();
  TextColumn get instructor => text()();
  IntColumn get credits => integer().withDefault(const Constant(3))();
  TextColumn get colorHex => text()();
  TextColumn get defaultRoom => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class TimetableSessions extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get courseId =>
      integer().references(Courses, #id, onDelete: KeyAction.cascade)();

  /// 1 = Saturday ... 7 = Friday (Persian week).
  IntColumn get dayOfWeek => integer()();
  TextColumn get startTime => text()();
  TextColumn get endTime => text()();
  TextColumn get classroom => text()();
  BoolColumn get repeatWeekly => boolean().withDefault(const Constant(true))();
}

class Assignments extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get courseId =>
      integer().references(Courses, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get originalDeadline => dateTime()();
  DateTimeColumn get extendedDeadline => dateTime().nullable()();
  TextColumn get extensionReason => text().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ChecklistItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get assignmentId =>
      integer().references(Assignments, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  BoolColumn get isDone => boolean().withDefault(const Constant(false))();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
}

class Projects extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get courseId =>
      integer().references(Courses, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  TextColumn get description => text().nullable()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}

class ProjectPhases extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get projectId =>
      integer().references(Projects, #id, onDelete: KeyAction.cascade)();
  IntColumn get phaseNumber => integer()();
  TextColumn get title => text()();
  DateTimeColumn get deadline => dateTime()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

class ProjectTasks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get phaseId =>
      integer().references(ProjectPhases, #id, onDelete: KeyAction.cascade)();
  TextColumn get title => text()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
}

class Exams extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get courseId =>
      integer().references(Courses, #id, onDelete: KeyAction.cascade)();

  /// 'midterm' | 'final' | 'quiz'
  TextColumn get examType => text()();
  DateTimeColumn get examDate => dateTime()();
  TextColumn get classroom => text()();
  TextColumn get seatNumber => text().nullable()();
  TextColumn get topics => text().nullable()();
  IntColumn get prepPercent => integer().withDefault(const Constant(0))();
}

class Events extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();

  /// 'academic' | 'workshop' | 'seminar' | 'cultural' | 'sports' | ...
  TextColumn get category => text()();
  DateTimeColumn get eventDate => dateTime()();
  TextColumn get location => text()();
  BoolColumn get hasReminder => boolean().withDefault(const Constant(false))();
  TextColumn get organizer => text().nullable()();
}
