import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/time_utils.dart';
import '../../../core/utils/weekday.dart';
import '../../../data/models/class_session.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../../shared/widgets/empty_state.dart';
import '../application/conflict_detector.dart';
import '../application/timetable_providers.dart';
import 'widgets/add_session_sheet.dart';
import 'widgets/day_chips.dart';
import 'widgets/timetable_card.dart';

/// Weekly timetable: day chips, that day's classes and conflict warnings.
class TimetableScreen extends ConsumerWidget {
  const TimetableScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final semester = ref.watch(activeSemesterProvider).valueOrNull;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddSessionSheet.show(context),
        icon: const Icon(Icons.add),
        label: Text(strings.addClass),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.timetableTitle,
                    style: theme.textTheme.titleLarge,
                  ),
                  if (semester != null)
                    Text(
                      semester.title,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  const DayChips(),
                ],
              ),
            ),
            const Expanded(child: _DaySchedule()),
          ],
        ),
      ),
    );
  }
}

class _DaySchedule extends ConsumerWidget {
  const _DaySchedule();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final selectedDay = ref.watch(selectedDayProvider);

    return ref.watch(daySessionsProvider).when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(child: Text('$error')),
          data: (sessions) {
            if (sessions.isEmpty) {
              return EmptyState(
                icon: Icons.view_week_outlined,
                message: strings.noClassesOnDay,
              );
            }
            final isToday = selectedDay == persianWeekday(DateTime.now());
            return ListView(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                0,
                AppSpacing.md,
                96, // keeps the last card clear of the floating button
              ),
              children: _entries(sessions, isToday),
            );
          },
        );
  }

  /// Cards for [sessions], with a "now" marker inserted when it's today.
  List<Widget> _entries(List<ClassSession> sessions, bool isToday) {
    final conflicts = findConflictingIds([
      for (final s in sessions)
        (id: s.session.id, start: s.session.startTime, end: s.session.endTime),
    ]);

    final now = DateTime.now();
    final nowMinutes = now.hour * 60 + now.minute;
    final marker = NowMarker(timeText: formatHhmm(now.hour, now.minute));

    final entries = <Widget>[];
    var markerPlaced = !isToday;
    for (final session in sessions) {
      final startsAfterNow =
          minutesOfDay(session.session.startTime) > nowMinutes;
      if (!markerPlaced && startsAfterNow) {
        entries.add(marker);
        markerPlaced = true;
      }
      entries
        ..add(
          TimetableCard(
            classSession: session,
            hasConflict: conflicts.contains(session.session.id),
          ),
        )
        ..add(const SizedBox(height: AppSpacing.sm));
    }
    if (!markerPlaced) entries.add(marker);
    return entries;
  }
}
