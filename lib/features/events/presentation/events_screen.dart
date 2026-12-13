import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/async_item_list.dart';
import '../application/events_providers.dart';
import 'widgets/add_event_sheet.dart';
import 'widgets/event_tile.dart';

/// All events with add and delete.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          strings.events,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => AddEventSheet.show(context),
        icon: const Icon(Icons.add),
        label: Text(strings.addEvent),
      ),
      body: AsyncItemList(
        value: ref.watch(allEventsProvider),
        emptyIcon: Icons.event_outlined,
        emptyMessage: strings.noEvents,
        itemBuilder: (context, event) => EventTile(event: event),
      ),
    );
  }
}
