import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/settings_providers.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';

/// First-run wizard: a welcome page, then language and theme selection.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _showSetup = false;

  void _finish() {
    ref.read(onboardingDoneProvider.notifier).complete();
    context.go(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: _showSetup
                ? _SetupPage(key: const ValueKey('setup'), onDone: _finish)
                : _WelcomePage(
                    key: const ValueKey('welcome'),
                    onStart: () => setState(() => _showSetup = true),
                    onSkip: _finish,
                  ),
          ),
        ),
      ),
    );
  }
}

class _WelcomePage extends StatelessWidget {
  const _WelcomePage({super.key, required this.onStart, required this.onSkip});

  final VoidCallback onStart;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Column(
      children: [
        const Spacer(),
        Image.asset(AppConstants.logoAsset, width: 120, height: 120),
        const SizedBox(height: AppSpacing.lg),
        Text(strings.appName, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          strings.appTagline,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          strings.onboardingDescription,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        FilledButton(onPressed: onStart, child: Text(strings.getStarted)),
        TextButton(onPressed: onSkip, child: Text(strings.skipSetup)),
      ],
    );
  }
}

class _SetupPage extends ConsumerWidget {
  const _SetupPage({super.key, required this.onDone});

  final VoidCallback onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final locale = ref.watch(localeProvider);
    final themeMode = ref.watch(themeModeProvider);

    return ListView(
      children: [
        const SizedBox(height: AppSpacing.md),
        Text(strings.setupTitle, style: theme.textTheme.headlineMedium),
        const SizedBox(height: 4),
        Text(
          strings.setupSubtitle,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _OptionCard(
          title: 'فارسی',
          subtitle: 'تقویم شمسی • راستچین',
          selected: locale == AppConstants.persian,
          onTap: () =>
              ref.read(localeProvider.notifier).set(AppConstants.persian),
        ),
        const SizedBox(height: AppSpacing.sm),
        _OptionCard(
          title: 'English',
          subtitle: 'Gregorian Calendar • LTR',
          selected: locale == AppConstants.english,
          onTap: () =>
              ref.read(localeProvider.notifier).set(AppConstants.english),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(strings.appearance, style: theme.textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (final option in [
              (ThemeMode.light, Icons.light_mode_outlined, strings.themeLight),
              (ThemeMode.dark, Icons.dark_mode_outlined, strings.themeDark),
              (
                ThemeMode.system,
                Icons.settings_suggest_outlined,
                strings.themeSystem,
              ),
            ])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _ThemeTile(
                    icon: option.$2,
                    label: option.$3,
                    selected: themeMode == option.$1,
                    onTap: () =>
                        ref.read(themeModeProvider.notifier).set(option.$1),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        FilledButton(onPressed: onDone, child: Text(strings.startUsing)),
      ],
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        side: BorderSide(
          color: selected ? scheme.primary : scheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        onTap: onTap,
        title: Text(title, style: Theme.of(context).textTheme.titleMedium),
        subtitle: Text(subtitle),
        trailing: Icon(
          selected ? Icons.check_circle : Icons.circle_outlined,
          color: selected ? scheme.primary : scheme.outline,
        ),
      ),
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.lg),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        decoration: BoxDecoration(
          color: selected ? scheme.primaryContainer : scheme.surface,
          border: Border.all(
            color: selected ? scheme.primary : scheme.outlineVariant,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(AppRadius.lg),
        ),
        child: Column(
          children: [
            Icon(icon, color: selected ? scheme.primary : null),
            const SizedBox(height: 4),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}
