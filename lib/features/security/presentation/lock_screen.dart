import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/security_providers.dart';
import '../../../app/router/app_routes.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../data/security/biometric_auth.dart';
import 'pin_keypad.dart';

/// Shown at launch when a PIN is set. Unlocks with the PIN or fingerprint.
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  String _entered = '';
  bool _wrong = false;

  @override
  void initState() {
    super.initState();
    if (ref.read(securityProvider).biometricEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _useFingerprint());
    }
  }

  void _unlock() => context.go(AppRoutes.home);

  Future<void> _useFingerprint() async {
    final reason = AppStrings.of(context).biometricReason;
    final ok = await ref.read(biometricAuthProvider).authenticate(reason);
    if (ok && mounted) _unlock();
  }

  void _onDigit(String digit) {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _wrong = false;
    });
    if (_entered.length == 4) _check();
  }

  void _check() {
    if (ref.read(securityProvider.notifier).verifyPin(_entered)) {
      _unlock();
    } else {
      setState(() {
        _entered = '';
        _wrong = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final biometric = ref.watch(securityProvider).biometricEnabled;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(AppConstants.logoAsset, width: 72, height: 72),
                const SizedBox(height: AppSpacing.md),
                Text(strings.lockTitle, style: theme.textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  _wrong ? strings.wrongPin : strings.lockSubtitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _wrong
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                PinDots(filled: _entered.length),
                const SizedBox(height: AppSpacing.lg),
                PinKeypad(
                  onDigit: _onDigit,
                  onBackspace: () {
                    if (_entered.isEmpty) return;
                    setState(() {
                      _entered = _entered.substring(0, _entered.length - 1);
                    });
                  },
                  bottomLeft: biometric
                      ? KeypadIconButton(
                          icon: Icons.fingerprint,
                          onPressed: _useFingerprint,
                        )
                      : null,
                ),
                if (biometric) ...[
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: _useFingerprint,
                    icon: const Icon(Icons.fingerprint),
                    label: Text(strings.fingerprintLogin),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
