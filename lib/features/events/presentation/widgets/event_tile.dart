import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/app_date_format.dart';
import '../../../../core/utils/time_utils.dart';
import '../../../../data/database/app_database.dart';
import '../../../../data/repositories/event_repository.dart';
import '../../../../domain/enums/event_category.dart';

/// Event card with category icon, date, place and a delete action.
class EventTile extends ConsumerWidget {
  const EventTile({super.key, required this.event});

  final Event event;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final category = EventCategory.fromName(event.category);
    final isPast = event.eventDate.isBefore(DateTime.now());
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    final metadataFuture = ref.read(eventRepositoryProvider).metadata(event.id);

    final when = '${AppDateFormat.full(event.eventDate, strings.locale)} • '
        '${strings.time(formatHhmm(event.eventDate.hour, event.eventDate.minute))}';

    return Opacity(
      opacity: isPast ? 0.6 : 1,
      child: Card(
        child: ListTile(
          leading: FutureBuilder<Map<String, Object?>?>(
            future: metadataFuture,
            builder: (context, snapshot) {
              final path = snapshot.data?['posterPath'] as String?;
              if (path != null && File(path).existsSync()) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.file(File(path), width: 52, height: 52,
                      fit: BoxFit.cover),
                );
              }
              return Icon(_iconFor(category), color: theme.colorScheme.primary);
            },
          ),
          title: Text(event.title, style: theme.textTheme.titleMedium),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(when, style: muted),
              Text(
                '${strings.eventCategoryLabel(category)} • ${event.location}',
                style: muted,
              ),
              if (event.organizer != null) Text(event.organizer!, style: muted),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (event.hasReminder)
                Icon(
                  Icons.notifications_active_outlined,
                  size: 20,
                  color: theme.colorScheme.secondary,
                ),
              IconButton(
                tooltip: strings.delete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => _confirmDelete(context, ref),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final strings = AppStrings.of(context);
    final repository = ref.read(eventRepositoryProvider);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.deleteEventTitle),
        content: Text(strings.deleteEventBody(event.title)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              strings.delete,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ],
      ),
    );
    if (confirmed ?? false) await repository.deleteEvent(event.id);
  }

  IconData _iconFor(EventCategory category) {
    return switch (category) {
      EventCategory.academic => Icons.school_outlined,
      EventCategory.workshop => Icons.build_outlined,
      EventCategory.seminar => Icons.record_voice_over_outlined,
      EventCategory.cultural => Icons.palette_outlined,
      EventCategory.sports => Icons.sports_soccer_outlined,
      EventCategory.personal => Icons.person_outline,
      EventCategory.other => Icons.event_outlined,
    };
  }
}
