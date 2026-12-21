import 'package:equatable/equatable.dart';

/// What the exam list needs, without loading every question.
class ExamSummary extends Equatable {
  const ExamSummary({
    required this.id,
    required this.title,
    required this.subjectName,
    required this.questionCount,
    required this.importedAt,
    this.lastScorePercent,
    this.hasOpenRun = false,
  });

  final int id;
  final String title;
  final String subjectName;
  final int questionCount;
  final DateTime importedAt;

  /// The score of the newest finished attempt, if there is one.
  final int? lastScorePercent;

  /// True when an attempt is still open and can be continued.
  final bool hasOpenRun;

  @override
  List<Object?> get props => [
        id,
        title,
        subjectName,
        questionCount,
        importedAt,
        lastScorePercent,
        hasOpenRun,
      ];
}
