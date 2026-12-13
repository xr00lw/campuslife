import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router/app_routes.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/app_date_format.dart';
import '../../../core/utils/calendar_system.dart';
import '../application/calendar_providers.dart';
import 'widgets/agenda_tile.dart';
import 'widgets/month_grid.dart';

/// Month calendar with the selected day's agenda below it.
class CalendarScreen extends ConsumerWidget {
  const CalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final system = CalendarSystem.forLocale(strings.locale);
    final month = ref.watch(visibleMonthProvider);
    final selected = ref.watch(selectedDateProvider);
    final entries = ref.watch(calendarDataProvider).entriesOn(selected);

    void shiftMonth(int delta) => ref
        .read(visibleMonthProvider.notifier)
        .set(system.addMonths(month, delta));

    final isRtl = Directionality.of(context) == TextDirection.rtl;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.calendarTitle,
                        style: theme.textTheme.titleLarge,
                      ),
                      Text(
                        system.monthTitle(month),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: strings.previousMonth,
                  onPressed: () => shiftMonth(-1),
                  icon: Icon(isRtl ? Icons.chevron_right : Icons.chevron_left),
                ),
                IconButton(
                  tooltip: strings.nextMonth,
                  onPressed: () => shiftMonth(1),
                  icon: Icon(isRtl ? Icons.chevron_left : Icons.chevron_right),
                ),
                IconButton(
                  tooltip: strings.events,
                  onPressed: () => context.push(AppRoutes.events),
                  icon: const Icon(Icons.event_note_outlined),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: MonthGrid(system: system),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              strings.eventsOnDay(AppDateFormat.full(selected, strings.locale)),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (entries.isEmpty)
              Text(
                strings.noEntriesOnDay,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final entry in entries) ...[
                AgendaTile(entry: entry),
                const SizedBox(height: AppSpacing.sm),
              ],
          ],
        ),
      ),
    );
  }
}
