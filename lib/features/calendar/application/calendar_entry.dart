import '../../../core/utils/time_utils.dart';
import '../../../core/utils/weekday.dart';
import '../../../data/database/app_database.dart';
import '../../../data/models/assignment_item.dart';
import '../../../data/models/class_session.dart';
import '../../../data/models/exam_item.dart';
import '../../../domain/enums/exam_type.dart';

enum CalendarEntryType { classSession, assignment, exam, event }

/// One line in a day's agenda.
class CalendarEntry {
  const CalendarEntry({
    required this.type,
    required this.time,
    required this.title,
    this.subtitle,
    this.courseColorHex,
    this.examType,
  });

  final CalendarEntryType type;

  /// Date and time the entry starts (or is due).
  final DateTime time;
  final String title;
  final String? subtitle;

  /// Course color for classes, assignments and exams.
  final String? courseColorHex;

  /// Only set for [CalendarEntryType.exam].
  final ExamType? examType;
}

/// Everything that can appear on the calendar, with per-day lookup.
class CalendarData {
  const CalendarData({
    required this.sessions,
    required this.assignments,
    required this.exams,
    required this.events,
  });

  const CalendarData.empty()
      : sessions = const [],
        assignments = const [],
        exams = const [],
        events = const [];

  final List<ClassSession> sessions;
  final List<AssignmentItem> assignments;
  final List<ExamItem> exams;
  final List<Event> events;

  /// Entries on [day], earliest first.
  List<CalendarEntry> entriesOn(DateTime day) {
    final entries = <CalendarEntry>[
      for (final s in sessions)
        if (s.session.dayOfWeek == persianWeekday(day))
          CalendarEntry(
            type: CalendarEntryType.classSession,
            time: _at(day, s.session.startTime),
            title: s.course.title,
            subtitle: s.session.classroom,
            courseColorHex: s.course.colorHex,
          ),
      for (final a in assignments)
        if (a.assignment.isCompleted == false &&
            _sameDay(a.effectiveDeadline, day))
          CalendarEntry(
            type: CalendarEntryType.assignment,
            time: a.effectiveDeadline,
            title: a.assignment.title,
            subtitle: a.course.title,
            courseColorHex: a.course.colorHex,
          ),
      for (final e in exams)
        if (_sameDay(e.exam.examDate, day))
          CalendarEntry(
            type: CalendarEntryType.exam,
            time: e.exam.examDate,
            title: e.course.title,
            subtitle: e.exam.classroom,
            courseColorHex: e.course.colorHex,
            examType: e.type,
          ),
      for (final event in events)
        if (_sameDay(event.eventDate, day))
          CalendarEntry(
            type: CalendarEntryType.event,
            time: event.eventDate,
            title: event.title,
            subtitle: event.location,
          ),
    ]..sort((a, b) => a.time.compareTo(b.time));
    return entries;
  }

  /// Entry kinds present on [day], for the dots under calendar cells.
  Set<CalendarEntryType> typesOn(DateTime day) {
    return {for (final entry in entriesOn(day)) entry.type};
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime _at(DateTime day, String hhmm) {
    final minutes = minutesOfDay(hhmm);
    return DateTime(day.year, day.month, day.day, minutes ~/ 60, minutes % 60);
  }
}
