import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/weekday.dart';
import '../../../data/models/assignment_item.dart';
import '../../../data/models/class_session.dart';
import '../../../data/models/exam_item.dart';
import '../../../data/repositories/assignment_repository.dart';
import '../../../data/repositories/exam_repository.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../../data/repositories/timetable_repository.dart';
import '../../courses/application/courses_providers.dart';

/// Numbers shown in the three stat cards on the home screen.
class HomeStats {
  const HomeStats({
    required this.pendingTasks,
    required this.activeCredits,
    required this.gpa,
  });

  final int pendingTasks;
  final int activeCredits;
  final double? gpa;
}

/// Today's classes in time order.
final todaysClassesProvider = StreamProvider<List<ClassSession>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <ClassSession>[]);
  final today = persianWeekday(DateTime.now());
  return ref
      .watch(timetableRepositoryProvider)
      .watchForDay(semester.id, today);
});

/// Not-yet-completed assignments, nearest deadline first.
final pendingAssignmentsProvider = StreamProvider<List<AssignmentItem>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <AssignmentItem>[]);
  return ref
      .watch(assignmentRepositoryProvider)
      .watchBySemester(semester.id)
      .map((items) {
    final pending = items.where((item) => !item.assignment.isCompleted).toList()
      ..sort((a, b) => a.effectiveDeadline.compareTo(b.effectiveDeadline));
    return pending;
  });
});

/// The closest exam that has not happened yet, if any.
final nextExamProvider = StreamProvider<ExamItem?>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(null);
  return ref
      .watch(examRepositoryProvider)
      .watchBySemester(semester.id)
      .map((exams) {
    final now = DateTime.now();
    for (final exam in exams) {
      if (exam.exam.examDate.isAfter(now)) return exam;
    }
    return null;
  });
});

final homeStatsProvider = Provider<HomeStats>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  final pending = ref.watch(pendingAssignmentsProvider).valueOrNull;
  final courses = ref.watch(courseSummariesProvider).valueOrNull ?? const [];
  return HomeStats(
    pendingTasks: pending?.length ?? 0,
    activeCredits: courses.fold(0, (sum, c) => sum + c.course.credits),
    gpa: semester?.gpa,
  );
});
