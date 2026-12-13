import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../application/timetable_providers.dart';

/// Saturday-to-Friday chips that choose which day's classes to show.
class DayChips extends ConsumerWidget {
  const DayChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppStrings.of(context);
    final selected = ref.watch(selectedDayProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var day = 1; day <= 7; day++) ...[
            ChoiceChip(
              label: Text(strings.dayName(day)),
              selected: day == selected,
              showCheckmark: false,
              selectedColor: scheme.primary,
              backgroundColor: scheme.surface,
              side: BorderSide(color: scheme.outline),
              labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: day == selected
                        ? scheme.onPrimary
                        : scheme.onSurfaceVariant,
                  ),
              onSelected: (_) =>
                  ref.read(selectedDayProvider.notifier).select(day),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
