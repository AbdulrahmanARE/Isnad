import 'package:equatable/equatable.dart';

/// What the exam list needs, without loading every question.
class ExamSummary extends Equatable {
  const ExamSummary({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.questionCount,
    required this.importedAt,
  });

  final int id;
  final String title;
  final String subjectName;
  final int questionCount;
  final DateTime importedAt;

  @override
  List<Object?> get props => [
        id,
        title,
        subjectName,
        questionCount,
        importedAt,
      ];
}
