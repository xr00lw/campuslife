import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/screen_scaffold.dart';

class EventsScreen extends StatelessWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = AppStrings.of(context);
    return ScreenScaffold(
      title: strings.events,
      body: EmptyState(icon: Icons.event_outlined, message: strings.comingSoon),
    );
  }
}
