/// Student identity shown in the app (mock data for now).
class StudentProfile {
  const StudentProfile({
    required this.nameFa,
    required this.nameEn,
    required this.majorFa,
    required this.majorEn,
  });

  final String nameFa;
  final String nameEn;
  final String majorFa;
  final String majorEn;

  String fullName({required bool persian}) => persian ? nameFa : nameEn;

  String major({required bool persian}) => persian ? majorFa : majorEn;

  /// Full Persian name, first English name (e.g. "Welcome, Hossein").
  String greetingName({required bool persian}) {
    return persian ? nameFa : nameEn.split(' ').first;
  }
}
