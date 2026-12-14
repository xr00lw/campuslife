import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/status_colors.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../data/models/assignment_item.dart';
import '../../../../data/repositories/assignment_repository.dart';
import '../../../../shared/widgets/confirm_dialog.dart';
import '../../../../shared/widgets/status_badge.dart';
import 'extend_deadline_sheet.dart';

/// Assignment card with checklist, deadlines and extend/submit actions.
class AssignmentTile extends ConsumerWidget {
  const AssignmentTile({super.key, required this.item});

  final AssignmentItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final repository = ref.read(assignmentRepositoryProvider);
    final assignment = item.assignment;
    final style = context.statusColors.of(item.status);
    final mutedStyle = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final extended = assignment.extendedDeadline != null;
    final deadline = item.effectiveDeadline;
    final daysLeft = DateUtils.dateOnly(deadline)
        .difference(DateUtils.dateOnly(DateTime.now()))
        .inDays;
    String formatted(DateTime date) =>
        AppDateFormat.dayMonth(date, strings.locale);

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
                    assignment.title,
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                StatusBadge(
                  status: item.status,
                  label: strings.statusLabel(item.status),
                ),
                IconButton(
                  tooltip: strings.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: strings.delete,
                      body: strings.deleteConfirmBody(assignment.title),
                      confirmLabel: strings.delete,
                      destructive: true,
                    );
                    if (confirmed) {
                      await repository.deleteAssignment(assignment.id);
                    }
                  },
                ),
              ],
            ),
            if (assignment.description != null) ...[
              const SizedBox(height: 4),
              Text(assignment.description!, style: mutedStyle),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (extended) ...[
              Text(
                strings.originalDeadline(formatted(assignment.originalDeadline)),
                style: mutedStyle?.copyWith(
                  decoration: TextDecoration.lineThrough,
                ),
              ),
              Text(
                strings.newDeadline(formatted(deadline), daysLeft),
                style: theme.textTheme.bodyMedium?.copyWith(color: style.fg),
              ),
              if (assignment.extensionReason?.isNotEmpty ?? false)
                Text(assignment.extensionReason!, style: mutedStyle),
            ] else
              Text(
                strings.dueLine(formatted(deadline), daysLeft),
                style: theme.textTheme.bodyMedium?.copyWith(color: style.fg),
              ),
            if (item.checklist.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                strings.checklistTitle(item.doneCount, item.totalCount),
                style: theme.textTheme.labelMedium,
              ),
              for (final entry in item.checklist)
                CheckboxListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: entry.isDone,
                  title: Text(entry.title, style: theme.textTheme.bodyLarge),
                  onChanged: (value) => repository.setChecklistItemDone(
                    entry.id,
                    value ?? false,
                  ),
                ),
            ],
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                if (!assignment.isCompleted) ...[
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => ExtendDeadlineSheet.show(context, item),
                      child: Text(strings.extendDeadline),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Expanded(
                  child: FilledButton.tonal(
                    onPressed: () => repository.setCompleted(
                      assignment.id,
                      !assignment.isCompleted,
                    ),
                    child: Text(
                      assignment.isCompleted
                          ? strings.undoSubmission
                          : strings.markSubmitted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
