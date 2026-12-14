import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/event_category.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../notifications/reminder_sync.dart';

/// Restores a JSON backup produced by `BackupExporter`.
///
/// Replaces all current data. Everything runs in one transaction, so an
/// invalid file leaves the existing data untouched.
class BackupImporter {
  BackupImporter(this._db);

  final AppDatabase _db;

  /// Throws [FormatException] if [jsonText] is not a CampusLife backup.
  Future<void> restore(String jsonText) async {
    final root = _asMap(jsonDecode(jsonText));
    if (root['app'] != 'CampusLife') {
      throw const FormatException('Not a CampusLife backup');
    }

    await _db.transaction(() async {
      await _clearAll();
      for (final semester in _asList(root['semesters'])) {
        await _insertSemester(_asMap(semester));
      }
      for (final event in _asList(root['events'])) {
        await _insertEvent(_asMap(event));
      }
    });
    await ReminderSync(_db).sync();
  }

  Future<void> _clearAll() async {
    await _db.customStatement('DELETE FROM campuslife_event_metadata');
    await _db.customStatement('DELETE FROM campuslife_phase_metadata');
    await _db.delete(_db.projectTasks).go();
    await _db.delete(_db.projectPhases).go();
    await _db.delete(_db.projects).go();
    await _db.delete(_db.checklistItems).go();
    await _db.delete(_db.assignments).go();
    await _db.delete(_db.exams).go();
    await _db.delete(_db.timetableSessions).go();
    await _db.delete(_db.courses).go();
    await _db.delete(_db.semesters).go();
    await _db.delete(_db.events).go();
  }

  Future<void> _insertSemester(Map<String, dynamic> json) async {
    final semesterId = await _db.into(_db.semesters).insert(
          SemestersCompanion.insert(
            title: json['title'] as String,
            startDate: _date(json['startDate']),
            endDate: _date(json['endDate']),
            isArchived: Value(json['isArchived'] as bool? ?? false),
            gpa: Value((json['gpa'] as num?)?.toDouble()),
            totalCredits: Value(json['totalCredits'] as int? ?? 0),
          ),
        );
    for (final course in _asList(json['courses'])) {
      await _insertCourse(semesterId, _asMap(course));
    }
  }

  Future<void> _insertCourse(int semesterId, Map<String, dynamic> json) async {
    final courseId = await _db.into(_db.courses).insert(
          CoursesCompanion.insert(
            semesterId: semesterId,
            title: json['title'] as String,
            code: json['code'] as String,
            instructor: json['instructor'] as String,
            credits: Value(json['credits'] as int? ?? 3),
            colorHex: json['colorHex'] as String,
            defaultRoom: Value(json['defaultRoom'] as String?),
          ),
        );

    for (final raw in _asList(json['sessions'])) {
      final s = _asMap(raw);
      await _db.into(_db.timetableSessions).insert(
            TimetableSessionsCompanion.insert(
              courseId: courseId,
              dayOfWeek: s['dayOfWeek'] as int,
              startTime: s['startTime'] as String,
              endTime: s['endTime'] as String,
              classroom: s['classroom'] as String,
              repeatWeekly: Value(s['repeatWeekly'] as bool? ?? true),
            ),
          );
    }

    for (final raw in _asList(json['assignments'])) {
      await _insertAssignment(courseId, _asMap(raw));
    }
    for (final raw in _asList(json['projects'])) {
      await _insertProject(courseId, _asMap(raw));
    }
    for (final raw in _asList(json['exams'])) {
      final e = _asMap(raw);
      await _db.into(_db.exams).insert(
            ExamsCompanion.insert(
              courseId: courseId,
              examType: e['examType'] as String,
              examDate: _date(e['examDate']),
              classroom: e['classroom'] as String,
              seatNumber: Value(e['seatNumber'] as String?),
              topics: Value(e['topics'] as String?),
              prepPercent: Value(e['prepPercent'] as int? ?? 0),
            ),
          );
    }
  }

  Future<void> _insertAssignment(int courseId, Map<String, dynamic> json) async {
    final assignmentId = await _db.into(_db.assignments).insert(
          AssignmentsCompanion.insert(
            courseId: courseId,
            title: json['title'] as String,
            description: Value(json['description'] as String?),
            originalDeadline: _date(json['originalDeadline']),
            extendedDeadline: Value(_dateOrNull(json['extendedDeadline'])),
            extensionReason: Value(json['extensionReason'] as String?),
            isCompleted: Value(json['isCompleted'] as bool? ?? false),
          ),
        );
    final checklist = _asList(json['checklist']);
    for (var i = 0; i < checklist.length; i++) {
      final item = _asMap(checklist[i]);
      await _db.into(_db.checklistItems).insert(
            ChecklistItemsCompanion.insert(
              assignmentId: assignmentId,
              title: item['title'] as String,
              isDone: Value(item['isDone'] as bool? ?? false),
              sortOrder: Value(i),
            ),
          );
    }
  }

  Future<void> _insertProject(int courseId, Map<String, dynamic> json) async {
    final projectId = await _db.into(_db.projects).insert(
          ProjectsCompanion.insert(
            courseId: courseId,
            title: json['title'] as String,
            description: Value(json['description'] as String?),
          ),
        );
    for (final rawPhase in _asList(json['phases'])) {
      final phase = _asMap(rawPhase);
      final phaseId = await _db.into(_db.projectPhases).insert(
            ProjectPhasesCompanion.insert(
              projectId: projectId,
              phaseNumber: phase['phaseNumber'] as int,
              title: phase['title'] as String,
              deadline: _date(phase['deadline']),
              isCompleted: Value(phase['isCompleted'] as bool? ?? false),
            ),
          );
      final phaseDescription = phase['description'] as String?;
      if (phaseDescription != null && phaseDescription.trim().isNotEmpty) {
        await _db.customStatement(
          'INSERT OR REPLACE INTO campuslife_phase_metadata(phase_id, description) VALUES (?, ?)',
          [phaseId, phaseDescription.trim()],
        );
      }
      for (final rawTask in _asList(phase['tasks'])) {
        final task = _asMap(rawTask);
        await _db.into(_db.projectTasks).insert(
              ProjectTasksCompanion.insert(
                phaseId: phaseId,
                title: task['title'] as String,
                isCompleted: Value(task['isCompleted'] as bool? ?? false),
              ),
            );
      }
    }
  }

  Future<void> _insertEvent(Map<String, dynamic> json) async {
    final eventId = await _db.into(_db.events).insert(
          EventsCompanion.insert(
            title: json['title'] as String,
            category: EventCategory.fromName(json['category'] as String).name,
            eventDate: _date(json['eventDate']),
            location: json['location'] as String,
            hasReminder: Value(json['hasReminder'] as bool? ?? false),
            organizer: Value(json['organizer'] as String?),
          ),
        );
    await _db.customStatement(
      'INSERT OR REPLACE INTO campuslife_event_metadata(event_id, reminder_minutes, poster_path) VALUES (?, ?, ?)',
      [eventId, json['reminderMinutes'] as int? ?? 60, json['posterPath']],
    );
  }

  static Map<String, dynamic> _asMap(Object? value) {
    if (value is Map<String, dynamic>) return value;
    throw const FormatException('Expected an object');
  }

  static List<Object?> _asList(Object? value) {
    if (value == null) return const [];
    if (value is List<Object?>) return value;
    throw const FormatException('Expected a list');
  }

  static DateTime _date(Object? value) =>
      DateTime.fromMillisecondsSinceEpoch(value as int);

  static DateTime? _dateOrNull(Object? value) =>
      value == null ? null : _date(value);
}

final backupImporterProvider = Provider<BackupImporter>(
  (ref) => BackupImporter(ref.watch(databaseProvider)),
);
