import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/settings_providers.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/repositories/semester_repository.dart';
import 'widgets/security_card.dart';
import 'widgets/settings_card.dart';
import 'widgets/student_card.dart';

/// Student info plus theme, language and backup settings.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final semester = ref.watch(activeSemesterProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text(strings.profileTitle, style: theme.textTheme.titleLarge),
            Text(
              strings.profileSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            const StudentCard(),
            const SizedBox(height: AppSpacing.sm),
            SettingsCard(
              title: strings.appearance,
              child: SegmentedButton<ThemeMode>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    icon: const Icon(Icons.light_mode_outlined),
                    label: Text(strings.themeLight),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    icon: const Icon(Icons.dark_mode_outlined),
                    label: Text(strings.themeDark),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    icon: const Icon(Icons.settings_suggest_outlined),
                    label: Text(strings.themeSystem),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (selection) =>
                    ref.read(themeModeProvider.notifier).set(selection.first),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.menu_book_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  strings.semestersTitle,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(semester?.title ?? strings.noActiveSemester),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AppRoutes.semestersPath),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            SettingsCard(
              title: strings.languageAndCalendar,
              child: SegmentedButton<Locale>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: AppConstants.persian,
                    label: Text(strings.languagePersian),
                  ),
                  ButtonSegment(
                    value: AppConstants.english,
                    label: Text(strings.languageEnglish),
                  ),
                ],
                selected: {locale},
                onSelectionChanged: (selection) =>
                    ref.read(localeProvider.notifier).set(selection.first),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.storage_outlined,
                  color: theme.colorScheme.primary,
                ),
                title: Text(
                  strings.backupRowTitle,
                  style: theme.textTheme.titleMedium,
                ),
                subtitle: Text(strings.backupRowSubtitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.go(AppRoutes.backupPath),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(strings.security, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            const SecurityCard(),
          ],
        ),
      ),
    );
  }
}
