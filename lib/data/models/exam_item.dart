import '../../domain/enums/exam_type.dart';
import '../database/app_database.dart';

/// An exam joined with its course.
class ExamItem {
  const ExamItem({required this.exam, required this.course});

  final Exam exam;
  final Course course;

  ExamType get type => ExamType.fromValue(exam.examType);
}
