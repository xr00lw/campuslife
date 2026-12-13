import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/student_profile.dart';

/// Student profile. Static sample data until the profile screen is built.
final studentProfileProvider = Provider<StudentProfile>(
  (ref) => const StudentProfile(nameFa: 'سراج بري', nameEn: 'Seraj Bari'),
);
