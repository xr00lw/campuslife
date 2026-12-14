import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/student_profile.dart';
import 'settings_providers.dart';

/// Student profile: sample defaults, with the name editable and saved.
class StudentProfileNotifier extends Notifier<StudentProfile> {
  static const _nameKey = 'student_name';

  static const _defaults = StudentProfile(
    nameFa: 'سراج بري',
    nameEn: 'Seraj Bari',
    majorFa: 'مهندسی کامپیوتر',
    majorEn: 'Computer Engineering',
  );

  @override
  StudentProfile build() {
    final saved = ref.read(sharedPreferencesProvider).getString(_nameKey);
    if (saved == null || saved.trim().isEmpty) return _defaults;
    return _defaults.withName(saved);
  }

  void setName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    state = _defaults.withName(trimmed);
    ref.read(sharedPreferencesProvider).setString(_nameKey, trimmed);
  }
}

final studentProfileProvider =
    NotifierProvider<StudentProfileNotifier, StudentProfile>(
  StudentProfileNotifier.new,
);
