import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/constants/app_constants.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

/// How much data a backup would contain (shown on the backup screen).
class BackupSummary {
  const BackupSummary({required this.courses, required this.assignments});

  final int courses;
  final int assignments;
}

/// Serializes the local database to the JSON backup format described in
/// DATABASE_SCHEMA.md: semesters, each with its nested courses and data.
class BackupExporter {
  BackupExporter(this._db);

  final AppDatabase _db;

  Future<BackupSummary> loadSummary() async {
    final courses = await _db.select(_db.courses).get();
    final assignments = await _db.select(_db.assignments).get();
    return BackupSummary(
      courses: courses.length,
      assignments: assignments.length,
    );
  }

  /// Writes a timestamped backup file and returns it.
  Future<File> exportToFile() async {
    final snapshot = await buildSnapshot();
    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/${_fileName(DateTime.now())}');
    const encoder = JsonEncoder.withIndent('  ');
    return file.writeAsString(encoder.convert(snapshot));
  }

  Future<Map<String, Object?>> buildSnapshot() async {
    final semesters = await _db.select(_db.semesters).get();
    final courses = _groupBy(await _db.select(_db.courses).get(), (c) => c.semesterId);
    final sessions =
        _groupBy(await _db.select(_db.timetableSessions).get(), (s) => s.courseId);
    final assignments =
        _groupBy(await _db.select(_db.assignments).get(), (a) => a.courseId);
    final checklist =
        _groupBy(await _db.select(_db.checklistItems).get(), (i) => i.assignmentId);
    final projects =
        _groupBy(await _db.select(_db.projects).get(), (p) => p.courseId);
    final phases =
        _groupBy(await _db.select(_db.projectPhases).get(), (p) => p.projectId);
    final tasks =
        _groupBy(await _db.select(_db.projectTasks).get(), (t) => t.phaseId);
    final exams = _groupBy(await _db.select(_db.exams).get(), (e) => e.courseId);
    final events = await _db.select(_db.events).get();
    final eventMetadataRows = await _db.customSelect(
      'SELECT event_id, reminder_minutes, poster_path FROM campuslife_event_metadata',
    ).get();
    final eventMetadata = {
      for (final row in eventMetadataRows)
        row.read<int>('event_id'): {
          'reminderMinutes': row.read<int>('reminder_minutes'),
          'posterPath': row.readNullable<String>('poster_path'),
        },
    };
    final phaseMetadataRows = await _db.customSelect(
      'SELECT phase_id, description FROM campuslife_phase_metadata',
    ).get();
    final phaseMetadata = {
      for (final row in phaseMetadataRows)
        row.read<int>('phase_id'): row.readNullable<String>('description'),
    };

    Map<String, Object?> courseJson(Course course) => {
          'id': course.id,
          'title': course.title,
          'code': course.code,
          'instructor': course.instructor,
          'credits': course.credits,
          'colorHex': course.colorHex,
          'defaultRoom': course.defaultRoom,
          'sessions': [
            for (final s in sessions[course.id] ?? <TimetableSession>[])
              {
                'dayOfWeek': s.dayOfWeek,
                'startTime': s.startTime,
                'endTime': s.endTime,
                'classroom': s.classroom,
                'repeatWeekly': s.repeatWeekly,
              },
          ],
          'assignments': [
            for (final a in assignments[course.id] ?? <Assignment>[])
              {
                'title': a.title,
                'description': a.description,
                'originalDeadline': _ms(a.originalDeadline),
                'extendedDeadline': _ms(a.extendedDeadline),
                'extensionReason': a.extensionReason,
                'isCompleted': a.isCompleted,
                'checklist': [
                  for (final item in checklist[a.id] ?? <ChecklistItem>[])
                    {'title': item.title, 'isDone': item.isDone},
                ],
              },
          ],
          'projects': [
            for (final p in projects[course.id] ?? <Project>[])
              {
                'title': p.title,
                'description': p.description,
                'phases': [
                  for (final phase in phases[p.id] ?? <ProjectPhase>[])
                    {
                      'phaseNumber': phase.phaseNumber,
                      'title': phase.title,
                      'description': phaseMetadata[phase.id],
                      'deadline': _ms(phase.deadline),
                      'isCompleted': phase.isCompleted,
                      'tasks': [
                        for (final t in tasks[phase.id] ?? <ProjectTask>[])
                          {'title': t.title, 'isCompleted': t.isCompleted},
                      ],
                    },
                ],
              },
          ],
          'exams': [
            for (final e in exams[course.id] ?? <Exam>[])
              {
                'examType': e.examType,
                'examDate': _ms(e.examDate),
                'classroom': e.classroom,
                'seatNumber': e.seatNumber,
                'topics': e.topics,
                'prepPercent': e.prepPercent,
              },
          ],
        };

    return {
      'app': 'CampusLife',
      'version': AppConstants.appVersion,
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'semesters': [
        for (final semester in semesters)
          {
            'id': semester.id,
            'title': semester.title,
            'startDate': _ms(semester.startDate),
            'endDate': _ms(semester.endDate),
            'isArchived': semester.isArchived,
            'gpa': semester.gpa,
            'totalCredits': semester.totalCredits,
            'courses': [
              for (final course in courses[semester.id] ?? <Course>[])
                courseJson(course),
            ],
          },
      ],
      'events': [
        for (final event in events)
          {
            'title': event.title,
            'category': event.category,
            'eventDate': _ms(event.eventDate),
            'location': event.location,
            'hasReminder': event.hasReminder,
            'organizer': event.organizer,
            'reminderMinutes': eventMetadata[event.id]?['reminderMinutes'] ?? 60,
            'posterPath': eventMetadata[event.id]?['posterPath'],
          },
      ],
    };
  }

  static int? _ms(DateTime? date) => date?.millisecondsSinceEpoch;

  static String _fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'campuslife_backup_${now.year}${two(now.month)}${two(now.day)}_'
        '${two(now.hour)}${two(now.minute)}${two(now.second)}.json';
  }

  static Map<K, List<T>> _groupBy<K, T>(Iterable<T> items, K Function(T) key) {
    final result = <K, List<T>>{};
    for (final item in items) {
      (result[key(item)] ??= []).add(item);
    }
    return result;
  }
}

final backupExporterProvider = Provider<BackupExporter>(
  (ref) => BackupExporter(ref.watch(databaseProvider)),
);
