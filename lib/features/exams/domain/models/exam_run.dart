import 'package:equatable/equatable.dart';

import '../../presentation/run/run_models.dart';

/// One attempt at an exam. It is saved the moment the user starts, kept up to
/// date on every answer, and closed with a score when they finish.
class ExamRun extends Equatable {
  const ExamRun({
    this.id,
    required this.examId,
    required this.config,
    required this.questionIds,
    required this.answers,
    required this.currentIndex,
    required this.total,
    this.finishedAt,
    this.scorePercent,
    this.correctCount,
  });

  final int? id;
  final int examId;
  final RunConfig config;

  /// The questions of this attempt, in the order they were shown.
  final List<String> questionIds;

  /// Question index to the option ids the user picked.
  final Map<int, Set<String>> answers;
  final int currentIndex;
  final int total;
  final DateTime? finishedAt;
  final int? scorePercent;
  final int? correctCount;

  bool get isFinished => finishedAt != null;

  ExamRun copyWith({
    int? id,
    Map<int, Set<String>>? answers,
    int? currentIndex,
    DateTime? finishedAt,
    int? scorePercent,
    int? correctCount,
  }) {
    return ExamRun(
      id: id ?? this.id,
      examId: examId,
      config: config,
      questionIds: questionIds,
      answers: answers ?? this.answers,
      currentIndex: currentIndex ?? this.currentIndex,
      total: total,
      finishedAt: finishedAt ?? this.finishedAt,
      scorePercent: scorePercent ?? this.scorePercent,
      correctCount: correctCount ?? this.correctCount,
    );
  }

  @override
  List<Object?> get props => <Object?>[
        id,
        examId,
        config.filter,
        config.shuffleQuestions,
        config.shuffleOptions,
        config.count,
        questionIds,
        answers,
        currentIndex,
        total,
        finishedAt,
        scorePercent,
        correctCount,
      ];
}
