import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../application/home_providers.dart';

/// Three summary cards: pending tasks, active credits and GPA.
class StatsRow extends ConsumerWidget {
  const StatsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final strings = AppStrings.of(context);
    final stats = ref.watch(homeStatsProvider);

    final tasks = _StatCard(
      label: strings.statPendingTasks,
      value: strings.taskCount(stats.pendingTasks),
      color: scheme.tertiary,
    );
    final credits = _StatCard(
      label: strings.statActiveCredits,
      value: strings.creditCount(stats.activeCredits),
      color: scheme.secondary,
    );
    final gpa = _StatCard(
      label: strings.statGpa,
      value: strings.gpaValue(stats.gpa),
      color: scheme.primary,
    );

    // The mockups order the cards differently in Persian and English.
    final cards = strings.isPersian ? [tasks, credits, gpa] : [gpa, credits, tasks];

    return Row(
      children: [
        for (var i = 0; i < cards.length; i++) ...[
          if (i > 0) const SizedBox(width: AppSpacing.sm),
          Expanded(child: cards[i]),
        ],
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleLarge?.copyWith(color: color),
            ),
          ],
        ),
      ),
    );
  }
}
