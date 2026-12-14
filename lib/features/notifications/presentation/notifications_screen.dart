import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../domain/enums/exam_type.dart';
import '../../../shared/widgets/async_item_list.dart';
import '../application/notifications_provider.dart';

/// In-app list of upcoming reminders (computed from local data).
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final items = ref.watch(notificationsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(strings.notificationsTitle, style: theme.textTheme.titleLarge),
            Text(
              strings.notificationsSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      body: AsyncItemList(
        value: AsyncData(items),
        emptyIcon: Icons.notifications_none,
        emptyMessage: strings.noNotifications,
        itemBuilder: (context, item) => _NotificationTile(item: item),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.item});

  final NotificationItem item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    final (icon, title, subtitle) = switch (item.kind) {
      NotificationKind.classSoon => (
          Icons.schedule,
          strings.classSoon,
          '${item.subject} • ${strings.classroom(item.detail ?? '')}',
        ),
      NotificationKind.deadline => (
          Icons.assignment_outlined,
          strings.deadlineReminder,
          '${item.subject} • ${item.detail ?? ''}',
        ),
      NotificationKind.exam => (
          Icons.star_border,
          strings.examReminder,
          '${strings.examTitle(item.examType ?? ExamType.quiz, item.subject)} • ${item.detail ?? ''}',
        ),
      NotificationKind.event => (
          Icons.event_outlined,
          strings.eventReminder,
          '${item.subject} • ${item.detail ?? ''}',
        ),
      NotificationKind.backup => (
          Icons.storage_outlined,
          strings.backupDone,
          strings.backupDoneBody,
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleMedium),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              strings.whenLabel(item.time),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.secondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
