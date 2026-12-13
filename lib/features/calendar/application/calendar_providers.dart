import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/assignment_item.dart';
import '../../../data/models/exam_item.dart';
import '../../../data/repositories/assignment_repository.dart';
import '../../../data/repositories/exam_repository.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../events/application/events_providers.dart';
import '../../timetable/application/timetable_providers.dart';
import 'calendar_entry.dart';

/// Any date inside the month being shown (normalized by the calendar system).
class VisibleMonth extends Notifier<DateTime> {
  @override
  DateTime build() => DateTime.now();

  void set(DateTime anyDayInMonth) => state = anyDayInMonth;
}

/// The day whose agenda is listed below the grid.
class SelectedDate extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  void select(DateTime date) => state = date;
}

final visibleMonthProvider =
    NotifierProvider<VisibleMonth, DateTime>(VisibleMonth.new);

final selectedDateProvider =
    NotifierProvider<SelectedDate, DateTime>(SelectedDate.new);

final _semesterAssignmentsProvider = StreamProvider<List<AssignmentItem>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <AssignmentItem>[]);
  return ref.watch(assignmentRepositoryProvider).watchBySemester(semester.id);
});

final _semesterExamsProvider = StreamProvider<List<ExamItem>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <ExamItem>[]);
  return ref.watch(examRepositoryProvider).watchBySemester(semester.id);
});

/// Classes, deadlines, exams and events combined for the calendar.
final calendarDataProvider = Provider<CalendarData>((ref) {
  return CalendarData(
    sessions: ref.watch(semesterSessionsProvider).valueOrNull ?? const [],
    assignments: ref.watch(_semesterAssignmentsProvider).valueOrNull ?? const [],
    exams: ref.watch(_semesterExamsProvider).valueOrNull ?? const [],
    events: ref.watch(allEventsProvider).valueOrNull ?? const [],
  );
});
