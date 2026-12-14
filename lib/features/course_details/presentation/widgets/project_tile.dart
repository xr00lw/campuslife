import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/models/project_item.dart';
import '../../../../data/repositories/project_repository.dart';
import '../../../../shared/widgets/confirm_dialog.dart';

/// Project card: overall progress plus each phase and its task checklist.
class ProjectTile extends ConsumerWidget {
  const ProjectTile({super.key, required this.item});

  final ProjectItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final repository = ref.read(projectRepositoryProvider);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.project.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  tooltip: strings.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: strings.delete,
                      body: strings.deleteConfirmBody(item.project.title),
                      confirmLabel: strings.delete,
                      destructive: true,
                    );
                    if (confirmed) {
                      await repository.deleteProject(item.project.id);
                    }
                  },
                ),
              ],
            ),
            if (item.project.description != null)
              Text(item.project.description!, style: muted),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: item.progress,
                minHeight: 6,
                backgroundColor: theme.colorScheme.outlineVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              strings.tasksProgress(item.doneTasks, item.totalTasks),
              style: muted,
            ),
            for (final phase in item.phases) ...[
              const Divider(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      phase.phase.title,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (phase.phase.isCompleted)
                    Icon(Icons.check_circle, color: theme.colorScheme.primary),
                ],
              ),
              if (phase.description != null && phase.description!.isNotEmpty)
                Text(phase.description!, style: muted),
              Text(
                strings.phaseDeadline(
                  AppDateFormat.dayMonth(phase.phase.deadline, strings.locale),
                ),
                style: muted,
              ),
              for (final task in phase.tasks)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: task.isCompleted,
                  title: Text(task.title, style: theme.textTheme.bodyLarge),
                  onChanged: (value) =>
                      repository.setTaskCompleted(task.id, value ?? false),
                ),
            ],
          ],
        ),
      ),
    );
  }
}
