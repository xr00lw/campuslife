import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/security_providers.dart';
import '../../../app/providers/settings_providers.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';

/// Logo splash shown at launch. Continues to onboarding on first run, the
/// PIN screen when a PIN is set, or Home.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const _duration = Duration(milliseconds: 1400);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(SplashScreen._duration, _continue);
  }

  void _continue() {
    if (!mounted) return;
    final onboardingDone = ref.read(onboardingDoneProvider);
    final pinEnabled = ref.read(securityProvider).pinEnabled;

    if (!onboardingDone) {
      context.go(AppRoutes.onboarding);
    } else if (pinEnabled) {
      context.go(AppRoutes.lock);
    } else {
      context.go(AppRoutes.home);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            children: [
              const Spacer(),
              Image.asset(AppConstants.logoAsset, width: 132, height: 132),
              const SizedBox(height: AppSpacing.md),
              Text(strings.appName, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 4),
              Text(
                strings.appTagline,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              const LinearProgressIndicator(minHeight: 4),
              const SizedBox(height: AppSpacing.sm),
              Text(
                strings.loading,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
