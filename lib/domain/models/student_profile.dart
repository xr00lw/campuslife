/// Student identity shown on the home screen (mock data for now).
class StudentProfile {
  const StudentProfile({required this.nameFa, required this.nameEn});

  final String nameFa;
  final String nameEn;

  /// Full Persian name, first English name (e.g. "Welcome, Hossein").
  String greetingName({required bool persian}) {
    return persian ? nameFa : nameEn.split(' ').first;
  }
}
