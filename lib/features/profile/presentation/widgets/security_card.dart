import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/security_providers.dart';
import '../../../../app/router/app_routes.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../data/security/biometric_auth.dart';

/// PIN and fingerprint sign-in switches.
class SecurityCard extends ConsumerWidget {
  const SecurityCard({super.key});

  Future<void> _togglePin(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    if (enable) {
      await context.push(AppRoutes.pinSetupPath);
      return;
    }
    final verified = await _askForPin(context, ref);
    if (verified) await ref.read(securityProvider.notifier).disablePin();
  }

  /// Dialog asking for the current PIN. Returns true if it is correct.
  Future<bool> _askForPin(BuildContext context, WidgetRef ref) async {
    final strings = AppStrings.of(context);
    final controller = TextEditingController();
    var wrong = false;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(strings.disablePinTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(strings.disablePinBody),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                obscureText: true,
                keyboardType: TextInputType.number,
                maxLength: 4,
                decoration: InputDecoration(
                  counterText: '',
                  errorText: wrong ? strings.wrongPin : null,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () {
                final ok = ref
                    .read(securityProvider.notifier)
                    .verifyPin(controller.text);
                if (ok) {
                  Navigator.pop(context, true);
                } else {
                  setState(() => wrong = true);
                }
              },
              child: Text(strings.confirm),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
    return result ?? false;
  }

  Future<void> _toggleBiometric(
    BuildContext context,
    WidgetRef ref,
    bool enable,
  ) async {
    final strings = AppStrings.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final notifier = ref.read(securityProvider.notifier);

    if (!enable) {
      await notifier.setBiometricEnabled(false);
      return;
    }
    if (!ref.read(securityProvider).pinEnabled) {
      messenger.showSnackBar(SnackBar(content: Text(strings.biometricNeedsPin)));
      return;
    }

    final auth = ref.read(biometricAuthProvider);
    final ok = await auth.isAvailable() &&
        await auth.authenticate(strings.biometricReason);
    if (ok) {
      await notifier.setBiometricEnabled(true);
    } else {
      messenger.showSnackBar(
        SnackBar(content: Text(strings.biometricUnavailable)),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);
    final settings = ref.watch(securityProvider);

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            secondary: Icon(Icons.lock_outline, color: theme.colorScheme.primary),
            title: Text(strings.pinLogin, style: theme.textTheme.titleMedium),
            subtitle: Text(settings.pinEnabled ? strings.on : strings.off),
            value: settings.pinEnabled,
            onChanged: (value) => _togglePin(context, ref, value),
          ),
          const Divider(height: 1),
          SwitchListTile(
            secondary: Icon(Icons.fingerprint, color: theme.colorScheme.primary),
            title: Text(
              strings.fingerprintLogin,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(settings.biometricEnabled ? strings.on : strings.off),
            value: settings.biometricEnabled,
            onChanged: (value) => _toggleBiometric(context, ref, value),
          ),
        ],
      ),
    );
  }
}
