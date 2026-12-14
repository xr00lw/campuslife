import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/enums/exam_type.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../models/search_result.dart';

/// Searches courses, assignments, projects, exams and events by text.
///
/// Data sets are small and local, so it loads rows and filters in Dart.
class SearchRepository {
  SearchRepository(this._db);

  final AppDatabase _db;

  Future<List<SearchResult>> search(int semesterId, String query) async {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return const [];

    bool matches(Iterable<String?> fields) => fields
        .whereType<String>()
        .any((field) => field.toLowerCase().contains(needle));

    final courses = await (_db.select(_db.courses)
          ..where((c) => c.semesterId.equals(semesterId)))
        .get();
    final courseById = {for (final c in courses) c.id: c};
    final courseIds = courseById.keys.toList();

    final assignments = await (_db.select(_db.assignments)
          ..where((a) => a.courseId.isIn(courseIds)))
        .get();
    final projects = await (_db.select(_db.projects)
          ..where((p) => p.courseId.isIn(courseIds)))
        .get();
    final phases = await _db.select(_db.projectPhases).get();
    final exams = await (_db.select(_db.exams)
          ..where((e) => e.courseId.isIn(courseIds)))
        .get();
    final events = await _db.select(_db.events).get();

    final phaseTitlesByProject = <int, List<String>>{};
    for (final phase in phases) {
      (phaseTitlesByProject[phase.projectId] ??= []).add(phase.title);
    }

    return [
      for (final c in courses)
        if (matches([c.title, c.code, c.instructor]))
          SearchResult(
            type: SearchResultType.course,
            title: c.title,
            subtitle: c.instructor,
            courseId: c.id,
          ),
      for (final a in assignments)
        if (matches([a.title, a.description]))
          SearchResult(
            type: SearchResultType.assignment,
            title: a.title,
            subtitle: courseById[a.courseId]?.title,
            date: a.extendedDeadline ?? a.originalDeadline,
            courseId: a.courseId,
          ),
      for (final p in projects)
        if (matches([p.title, p.description, ...?phaseTitlesByProject[p.id]]))
          SearchResult(
            type: SearchResultType.project,
            title: p.title,
            subtitle: courseById[p.courseId]?.title,
            courseId: p.courseId,
          ),
      for (final e in exams)
        if (matches([courseById[e.courseId]?.title, e.topics, e.classroom]))
          SearchResult(
            type: SearchResultType.exam,
            title: courseById[e.courseId]?.title ?? '',
            subtitle: e.classroom,
            date: e.examDate,
            courseId: e.courseId,
            examType: ExamType.fromValue(e.examType),
          ),
      for (final event in events)
        if (matches([event.title, event.location, event.organizer]))
          SearchResult(
            type: SearchResultType.event,
            title: event.title,
            subtitle: event.location,
            date: event.eventDate,
          ),
    ];
  }
}

final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => SearchRepository(ref.watch(databaseProvider)),
);
