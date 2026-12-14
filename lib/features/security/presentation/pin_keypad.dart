import 'package:flutter/material.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/utils/persian_digits.dart';

/// Four dots showing how many PIN digits were entered.
class PinDots extends StatelessWidget {
  const PinDots({super.key, required this.filled, this.length = 4});

  final int filled;
  final int length;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < length; i++)
          Container(
            width: 14,
            height: 14,
            margin: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < filled ? primary : null,
              border: Border.all(color: primary, width: 2),
            ),
          ),
      ],
    );
  }
}

/// Numeric keypad: digits 1-9, then [bottomLeft], 0 and backspace.
class PinKeypad extends StatelessWidget {
  const PinKeypad({
    super.key,
    required this.onDigit,
    required this.onBackspace,
    this.bottomLeft,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  /// Optional button in the bottom-left slot (e.g. fingerprint).
  final Widget? bottomLeft;

  @override
  Widget build(BuildContext context) {
    final persian = AppStrings.of(context).isPersian;

    Widget digit(String value) => _KeyButton(
          onPressed: () => onDigit(value),
          child: Text(
            localizedDigits(value, persian: persian),
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        );

    return Directionality(
      // Digits keep a phone-style layout in both languages.
      textDirection: TextDirection.ltr,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [for (final value in row) digit(value)],
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              bottomLeft ?? const _KeySpacer(),
              digit('0'),
              _KeyButton(
                onPressed: onBackspace,
                child: const Icon(Icons.backspace_outlined),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.onPressed, required this.child});

  final VoidCallback onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: SizedBox(
        width: 72,
        height: 72,
        child: TextButton(
          style: TextButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerHigh,
            foregroundColor: Theme.of(context).colorScheme.onSurface,
          ),
          onPressed: onPressed,
          child: child,
        ),
      ),
    );
  }
}

class _KeySpacer extends StatelessWidget {
  const _KeySpacer();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(width: 72 + 2 * AppSpacing.sm, height: 72);
  }
}

/// Round button for the keypad's bottom-left slot.
class KeypadIconButton extends StatelessWidget {
  const KeypadIconButton({super.key, required this.icon, required this.onPressed});

  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return _KeyButton(onPressed: onPressed, child: Icon(icon));
  }
}
