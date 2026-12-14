import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/database/app_database.dart';
import '../../../data/repositories/semester_repository.dart';
import '../../../shared/widgets/confirm_dialog.dart';
import '../../courses/application/courses_providers.dart';
import 'new_semester_sheet.dart';

/// Current semester, archived semesters, and the archive/new-term flow.
class SemestersScreen extends ConsumerWidget {
  const SemestersScreen({super.key});

  Future<bool> _archive(BuildContext context, WidgetRef ref) async {
    final strings = AppStrings.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: strings.archiveTitle,
      body: strings.archiveBody,
      confirmLabel: strings.archiveConfirm,
      destructive: true,
    );
    if (confirmed) {
      await ref.read(semesterRepositoryProvider).archiveActive();
    }
    return confirmed;
  }

  Future<void> _createNew(BuildContext context, WidgetRef ref) async {
    final hasActive = ref.read(activeSemesterProvider).valueOrNull != null;
    if (hasActive && !await _archive(context, ref)) return;
    if (context.mounted) await NewSemesterSheet.show(context);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final active = ref.watch(activeSemesterProvider).valueOrNull;
    final courses = ref.watch(courseSummariesProvider).valueOrNull ?? const [];
    final archived = ref.watch(archivedSemestersProvider).valueOrNull ?? const [];
    final credits = courses.fold<int>(0, (sum, c) => sum + c.course.credits);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.semestersTitle, style: theme.textTheme.titleLarge),
            Text(strings.semestersSubtitle, style: muted),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (active == null)
            Text(strings.noActiveSemester, style: theme.textTheme.bodyLarge)
          else
            _CurrentSemesterCard(
              semester: active,
              courseCount: courses.length,
              credits: credits,
              onEnd: () => _archive(context, ref),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(strings.previousTerms, style: theme.textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          if (archived.isEmpty)
            Text(strings.noPreviousTerms, style: muted)
          else
            for (final semester in archived) ...[
              Card(
                child: ListTile(
                  title: Text(
                    semester.title,
                    style: theme.textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    strings.semesterStats(semester.gpa, semester.totalCredits),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: () => _createNew(context, ref),
            icon: const Icon(Icons.add),
            label: Text(strings.createSemester),
          ),
        ],
      ),
    );
  }
}

class _CurrentSemesterCard extends StatelessWidget {
  const _CurrentSemesterCard({
    required this.semester,
    required this.courseCount,
    required this.credits,
    required this.onEnd,
  });

  final Semester semester;
  final int courseCount;
  final int credits;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        border: Border.all(color: scheme.primary),
        borderRadius: BorderRadius.circular(AppRadius.lg),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  semester.title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: scheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  strings.currentTerm,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.onPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            strings.courseSummary(courseCount, credits),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(onPressed: onEnd, child: Text(strings.endSemester)),
        ],
      ),
    );
  }
}
