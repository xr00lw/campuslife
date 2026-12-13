/// Exam kinds, stored in `exams.exam_type` as [value].
enum ExamType {
  midterm('midterm'),
  finalExam('final'),
  quiz('quiz');

  const ExamType(this.value);

  final String value;

  static ExamType fromValue(String value) {
    return ExamType.values.firstWhere(
      (type) => type.value == value,
      orElse: () => ExamType.quiz,
    );
  }
}
