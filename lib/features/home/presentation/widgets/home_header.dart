import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/profile_providers.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../core/utils/app_date_format.dart';

/// Greeting, today's date and the notifications bell.
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final profile = ref.watch(studentProfileProvider);
    final name = profile.greetingName(persian: strings.isPersian);
    final date = AppDateFormat.full(DateTime.now(), strings.locale);

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.greeting(name), style: theme.textTheme.titleLarge),
              const SizedBox(height: 2),
              Text(
                date,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: strings.search,
          onPressed: () => context.push(AppRoutes.search),
          icon: Icon(Icons.search, color: theme.colorScheme.primary),
        ),
        IconButton(
          tooltip: strings.notificationsTitle,
          onPressed: () => context.push(AppRoutes.notifications),
          icon: Icon(
            Icons.notifications_none,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}
