import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/student_profile.dart';

/// Student profile. Static sample data until profile editing exists.
final studentProfileProvider = Provider<StudentProfile>(
  (ref) => const StudentProfile(
    nameFa: 'سراج بري',
    nameEn: 'Seraj Bari',
    majorFa: 'مهندسی کامپیوتر',
    majorEn: 'Computer Engineering',
  ),
);
