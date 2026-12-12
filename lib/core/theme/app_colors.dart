import 'package:flutter/material.dart';

/// Semantic colors from the design system, light and dark.
///
/// Values marked "derived" are not in the spec; they are the `on*` colors
/// Material 3 requires and were chosen for contrast.
abstract final class AppColors {
  static const lightScheme = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF2563EB),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFEFF6FF),
    onPrimaryContainer: Color(0xFF1D4ED8),
    secondary: Color(0xFF0D9488),
    onSecondary: Color(0xFFFFFFFF), // derived
    tertiary: Color(0xFF7C3AED),
    onTertiary: Color(0xFFFFFFFF), // derived
    error: Color(0xFFDC2626),
    onError: Color(0xFFFFFFFF), // derived
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF0F172A),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF8FAFC),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFF1F5F9),
    surfaceContainerHighest: Color(0xFFE2E8F0),
    onSurfaceVariant: Color(0xFF475569),
    outline: Color(0xFFCBD5E1),
    outlineVariant: Color(0xFFE2E8F0),
    scrim: Color(0x80000000),
  );

  static const darkScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF8AB4F8),
    onPrimary: Color(0xFF10223D),
    primaryContainer: Color(0xFF233B63),
    onPrimaryContainer: Color(0xFFD6E5FF),
    secondary: Color(0xFF5EEAD4),
    onSecondary: Color(0xFF042F2E), // derived
    tertiary: Color(0xFFC084FC),
    onTertiary: Color(0xFF2E1065), // derived
    error: Color(0xFFF87171),
    onError: Color(0xFF450A0A), // derived
    surface: Color(0xFF171E2A),
    onSurface: Color(0xFFF1F5F9),
    surfaceContainerLowest: Color(0xFF0C0F16),
    surfaceContainerLow: Color(0xFF1B2330),
    surfaceContainer: Color(0xFF202A39),
    surfaceContainerHigh: Color(0xFF293548),
    surfaceContainerHighest: Color(0xFF334158),
    onSurfaceVariant: Color(0xFFAAB6C5),
    outline: Color(0xFF465366),
    outlineVariant: Color(0xFF303B4C),
    scrim: Color(0xB3000000),
  );

  static const lightBackground = Color(0xFFF8FAFC);
  static const darkBackground = Color(0xFF10141D);
}

/// Feedback colors that Material's [ColorScheme] has no slot for.
@immutable
class FeedbackColors extends ThemeExtension<FeedbackColors> {
  const FeedbackColors({
    required this.success,
    required this.warning,
    required this.disabled,
  });

  final Color success;
  final Color warning;
  final Color disabled;

  static const light = FeedbackColors(
    success: Color(0xFF16A34A),
    warning: Color(0xFFD97706),
    disabled: Color(0xFF94A3B8),
  );

  static const dark = FeedbackColors(
    success: Color(0xFF4ADE80),
    warning: Color(0xFFFBBF24),
    disabled: Color(0xFF64748B),
  );

  @override
  FeedbackColors copyWith({Color? success, Color? warning, Color? disabled}) {
    return FeedbackColors(
      success: success ?? this.success,
      warning: warning ?? this.warning,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  FeedbackColors lerp(ThemeExtension<FeedbackColors>? other, double t) {
    if (other is! FeedbackColors) return this;
    return FeedbackColors(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      disabled: Color.lerp(disabled, other.disabled, t)!,
    );
  }
}
