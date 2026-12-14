import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Overridden in `main()` with the loaded instance.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Light / dark / system theme selection, saved across launches.
class ThemeModeNotifier extends Notifier<ThemeMode> {
  static const _key = 'theme_mode';

  @override
  ThemeMode build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return ThemeMode.values.firstWhere(
      (mode) => mode.name == saved,
      orElse: () => ThemeMode.light,
    );
  }

  void set(ThemeMode mode) {
    state = mode;
    ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

/// Persian (RTL, Jalali) or English (LTR, Gregorian), saved across launches.
class LocaleNotifier extends Notifier<Locale> {
  static const _key = 'language_code';

  @override
  Locale build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_key);
    return AppConstants.supportedLocales.firstWhere(
      (locale) => locale.languageCode == saved,
      orElse: () => AppConstants.persian,
    );
  }

  void set(Locale locale) {
    state = locale;
    ref.read(sharedPreferencesProvider).setString(_key, locale.languageCode);
  }
}

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

final localeProvider =
    NotifierProvider<LocaleNotifier, Locale>(LocaleNotifier.new);

/// Whether the first-run onboarding was completed (or skipped).
class OnboardingDone extends Notifier<bool> {
  static const _key = 'onboarding_done';

  @override
  bool build() => ref.read(sharedPreferencesProvider).getBool(_key) ?? false;

  void complete() {
    state = true;
    ref.read(sharedPreferencesProvider).setBool(_key, true);
  }
}

final onboardingDoneProvider =
    NotifierProvider<OnboardingDone, bool>(OnboardingDone.new);

/// When the last backup file was created (shown in notifications).
class LastBackup extends Notifier<DateTime?> {
  static const _key = 'last_backup_ms';

  @override
  DateTime? build() {
    final millis = ref.read(sharedPreferencesProvider).getInt(_key);
    return millis == null ? null : DateTime.fromMillisecondsSinceEpoch(millis);
  }

  void markNow() {
    final now = DateTime.now();
    state = now;
    ref
        .read(sharedPreferencesProvider)
        .setInt(_key, now.millisecondsSinceEpoch);
  }
}

final lastBackupProvider =
    NotifierProvider<LastBackup, DateTime?>(LastBackup.new);
