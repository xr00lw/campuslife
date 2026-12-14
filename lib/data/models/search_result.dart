import '../../domain/enums/exam_type.dart';

enum SearchResultType { assignment, course, project, exam, event }

/// One hit of the global search.
class SearchResult {
  const SearchResult({
    required this.type,
    required this.title,
    this.subtitle,
    this.date,
    this.courseId,
    this.examType,
  });

  final SearchResultType type;
  final String title;
  final String? subtitle;
  final DateTime? date;

  /// Course to open when tapped (null for events).
  final int? courseId;

  /// Only set for [SearchResultType.exam].
  final ExamType? examType;
}
