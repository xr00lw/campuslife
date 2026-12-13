import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/weekday.dart';
import '../../../data/models/class_session.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../../data/repositories/timetable_repository.dart';

/// Selected day chip (1 = Saturday ... 7 = Friday); starts on today.
class SelectedDay extends Notifier<int> {
  @override
  int build() => persianWeekday(DateTime.now());

  void select(int day) => state = day;
}

final selectedDayProvider =
    NotifierProvider<SelectedDay, int>(SelectedDay.new);

/// Every session of the active semester.
final semesterSessionsProvider = StreamProvider<List<ClassSession>>((ref) {
  final semester = ref.watch(activeSemesterProvider).valueOrNull;
  if (semester == null) return Stream.value(const <ClassSession>[]);
  return ref.watch(timetableRepositoryProvider).watchForSemester(semester.id);
});

/// Sessions on the selected day, in time order.
final daySessionsProvider = Provider<AsyncValue<List<ClassSession>>>((ref) {
  final day = ref.watch(selectedDayProvider);
  return ref.watch(semesterSessionsProvider).whenData(
        (all) => [
          for (final session in all)
            if (session.session.dayOfWeek == day) session,
        ],
      );
});
