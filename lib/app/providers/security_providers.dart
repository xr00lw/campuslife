import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'settings_providers.dart';

/// Which sign-in methods are on.
class SecuritySettings {
  const SecuritySettings({
    required this.pinEnabled,
    required this.biometricEnabled,
  });

  final bool pinEnabled;
  final bool biometricEnabled;
}

/// PIN and fingerprint settings. Only a salted hash of the PIN is stored.
class SecurityNotifier extends Notifier<SecuritySettings> {
  static const _hashKey = 'pin_hash';
  static const _saltKey = 'pin_salt';
  static const _biometricKey = 'biometric_enabled';

  @override
  SecuritySettings build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return SecuritySettings(
      pinEnabled: prefs.getString(_hashKey) != null,
      biometricEnabled: prefs.getBool(_biometricKey) ?? false,
    );
  }

  Future<void> setPin(String pin) async {
    final prefs = ref.read(sharedPreferencesProvider);
    final salt = _newSalt();
    await prefs.setString(_saltKey, salt);
    await prefs.setString(_hashKey, _hash(salt, pin));
    state = SecuritySettings(
      pinEnabled: true,
      biometricEnabled: state.biometricEnabled,
    );
  }

  bool verifyPin(String pin) {
    final prefs = ref.read(sharedPreferencesProvider);
    final salt = prefs.getString(_saltKey);
    final stored = prefs.getString(_hashKey);
    if (salt == null || stored == null) return false;
    return _hash(salt, pin) == stored;
  }

  /// Turns the PIN off. Fingerprint needs the PIN as a fallback, so it goes too.
  Future<void> disablePin() async {
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.remove(_hashKey);
    await prefs.remove(_saltKey);
    await prefs.setBool(_biometricKey, false);
    state = const SecuritySettings(pinEnabled: false, biometricEnabled: false);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await ref.read(sharedPreferencesProvider).setBool(_biometricKey, enabled);
    state = SecuritySettings(
      pinEnabled: state.pinEnabled,
      biometricEnabled: enabled,
    );
  }

  static String _hash(String salt, String pin) {
    return sha256.convert(utf8.encode('$salt:$pin')).toString();
  }

  static String _newSalt() {
    final random = Random.secure();
    return base64UrlEncode(List<int>.generate(16, (_) => random.nextInt(256)));
  }
}

final securityProvider =
    NotifierProvider<SecurityNotifier, SecuritySettings>(SecurityNotifier.new);
