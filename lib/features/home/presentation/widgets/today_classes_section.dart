import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/home_providers.dart';
import 'class_card.dart';

/// "Today's classes" list with a link to the full timetable.
class TodayClassesSection extends ConsumerWidget {
  const TodayClassesSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final classes = ref.watch(todaysClassesProvider).valueOrNull ?? const [];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: strings.todayClasses,
          actionLabel: strings.viewSchedule,
          onAction: () => context.go(AppRoutes.timetable),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (classes.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: Text(
              strings.noClassesToday,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final session in classes) ...[
            ClassCard(classSession: session),
            const SizedBox(height: AppSpacing.sm),
          ],
      ],
    );
  }
}
