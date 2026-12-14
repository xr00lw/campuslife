import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/providers/security_providers.dart';
import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import 'pin_keypad.dart';

/// Two-step PIN creation: enter a new PIN, then confirm it.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  String _first = '';
  String _entered = '';
  bool _mismatch = false;

  bool get _confirming => _first.isNotEmpty;

  Future<void> _onDigit(String digit) async {
    if (_entered.length >= 4) return;
    setState(() {
      _entered += digit;
      _mismatch = false;
    });
    if (_entered.length < 4) return;

    if (!_confirming) {
      setState(() {
        _first = _entered;
        _entered = '';
      });
    } else if (_entered == _first) {
      await ref.read(securityProvider.notifier).setPin(_entered);
      if (mounted) context.pop();
    } else {
      setState(() {
        _first = '';
        _entered = '';
        _mismatch = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = AppStrings.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.setPinTitle, style: theme.textTheme.titleLarge),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _mismatch
                      ? strings.pinMismatch
                      : _confirming
                          ? strings.confirmPin
                          : strings.enterNewPin,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: _mismatch ? theme.colorScheme.error : null,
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
