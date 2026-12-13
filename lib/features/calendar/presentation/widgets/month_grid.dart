import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/calendar_system.dart';
import '../../../../core/utils/persian_digits.dart';
import '../../application/calendar_entry.dart';
import '../../application/calendar_providers.dart';

/// Month grid with weekday header, today ring, selection and entry dots.
class MonthGrid extends ConsumerWidget {
  const MonthGrid({super.key, required this.system});

  final CalendarSystem system;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final persian = AppStrings.of(context).isPersian;
    final month = ref.watch(visibleMonthProvider);
    final selected = ref.watch(selectedDateProvider);
    final data = ref.watch(calendarDataProvider);
    final today = DateUtils.dateOnly(DateTime.now());

    return Column(
      children: [
        Row(
          children: [
            for (final label in system.weekdayLabels)
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final date in system.monthCells(month))
              if (date == null)
                const SizedBox.shrink()
              else
                _DayCell(
                  label: localizedDigits(
                    system.dayOfMonth(date),
                    persian: persian,
                  ),
                  isSelected: DateUtils.isSameDay(date, selected),
                  isToday: DateUtils.isSameDay(date, today),
                  types: data.typesOn(date),
                  onTap: () =>
                      ref.read(selectedDateProvider.notifier).select(date),
                ),
          ],
        ),
      ],
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.label,
    required this.isSelected,
    required this.isToday,
    required this.types,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final bool isToday;
  final Set<CalendarEntryType> types;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.all(3),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: isSelected ? scheme.primary : null,
            border: isToday && !isSelected
                ? Border.all(color: scheme.primary)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final type in types)
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected
                            ? scheme.onPrimary
                            : entryTypeColor(context, type),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dot/accent color for an entry type.
Color entryTypeColor(BuildContext context, CalendarEntryType type) {
  final scheme = Theme.of(context).colorScheme;
  final feedback = Theme.of(context).extension<FeedbackColors>()!;
  return switch (type) {
    CalendarEntryType.classSession => scheme.primary,
    CalendarEntryType.assignment => feedback.warning,
    CalendarEntryType.exam => scheme.tertiary,
    CalendarEntryType.event => scheme.secondary,
  };
}
