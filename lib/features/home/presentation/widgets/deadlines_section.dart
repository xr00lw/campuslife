import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/section_header.dart';
import '../../application/home_providers.dart';
import 'assignment_card.dart';
import 'exam_card.dart';

/// Nearest assignment deadlines plus the next exam.
class DeadlinesSection extends ConsumerWidget {
  const DeadlinesSection({super.key});

  static const _maxAssignments = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);
    final assignments =
        ref.watch(pendingAssignmentsProvider).valueOrNull ?? const [];
    final exam = ref.watch(nextExamProvider).valueOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: strings.deadlines,
          actionLabel: strings.allTasks,
          onAction: () => context.go(AppRoutes.courses),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final item in assignments.take(_maxAssignments)) ...[
          AssignmentCard(item: item),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (exam != null) ExamCard(item: exam),
      ],
    );
  }
}
