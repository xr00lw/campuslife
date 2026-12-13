import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/providers/profile_providers.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../data/repositories/semester_repository.dart';

/// Avatar, name, major/GPA and student number.
class StudentCard extends ConsumerWidget {
  const StudentCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final profile = ref.watch(studentProfileProvider);
    final gpa = ref.watch(activeSemesterProvider).valueOrNull?.gpa;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: theme.colorScheme.primaryContainer,
              child: Icon(
                Icons.person_outline,
                size: 28,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    profile.fullName(persian: strings.isPersian),
                    style: theme.textTheme.titleLarge,
                  ),
                  Text(
                    strings.studentLine(
                      profile.major(persian: strings.isPersian),
                      gpa,
                    ),
                    style: muted,
                  ),
                  Text(
                    strings.studentNumber(AppConstants.studentId),
                    style: muted,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
