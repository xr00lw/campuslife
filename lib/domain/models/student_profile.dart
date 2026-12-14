/// Student identity shown in the app.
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

  /// Same profile with [name] used in both languages.
  StudentProfile withName(String name) {
    return StudentProfile(
      nameFa: name,
      nameEn: name,
      majorFa: majorFa,
      majorEn: majorEn,
    );
  }

  String fullName({required bool persian}) => persian ? nameFa : nameEn;

  String major({required bool persian}) => persian ? majorFa : majorEn;

  /// Full Persian name, first English name (e.g. "Welcome, Seraj").
  String greetingName({required bool persian}) {
    return persian ? nameFa : nameEn.split(' ').first;
  }
}
