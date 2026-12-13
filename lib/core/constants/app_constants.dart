import 'package:flutter/material.dart';

/// App-wide constants required by the assignment brief.
abstract final class AppConstants {
  static const studentId = '402111585';

  /// Display name must equal the student id.
  static const appDisplayName = studentId;

  static const appVersion = '1.0.0';

  static const persian = Locale('fa');
  static const english = Locale('en');
  static const supportedLocales = [persian, english];

  static const persianFontFamily = 'BNazanin';
  static const englishFontFamily = 'Inter';

  static const logoAsset = 'assets/images/logo.png';
}
