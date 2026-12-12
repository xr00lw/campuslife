import 'package:flutter/material.dart';

/// Typography ramp from the design system (size / line height).
abstract final class AppTextTheme {
  static TextStyle _style(
    double size,
    double lineHeight,
    FontWeight weight,
  ) {
    return TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
    );
  }

  static TextTheme build({required String fontFamily, required Color color}) {
    return TextTheme(
      displayLarge: _style(30, 38, FontWeight.w700), // Display Large
      headlineMedium: _style(22, 28, FontWeight.w700), // Headline Medium
      titleLarge: _style(18, 24, FontWeight.w700), // Title Large
      titleMedium: _style(15, 22, FontWeight.w500), // Title Medium
      bodyLarge: _style(14, 22, FontWeight.w400), // Body Large
      bodyMedium: _style(12, 18, FontWeight.w400), // Body Medium
      labelMedium: _style(11, 16, FontWeight.w700), // Label Medium
      bodySmall: _style(10, 14, FontWeight.w400), // Caption
    ).apply(fontFamily: fontFamily, bodyColor: color, displayColor: color);
  }
}
