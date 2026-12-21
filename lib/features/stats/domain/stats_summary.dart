import 'package:equatable/equatable.dart';

/// What the dashboard shows for one subject.
class SubjectStats extends Equatable {
  const SubjectStats({
    required this.name,
    required this.attempts,
    required this.bestScore,
    required this.averageScore,
    required this.correct,
    required this.answered,
  });

  final String name;
  final int attempts;
  final int bestScore;
  final int averageScore;
  final int correct;
  final int answered;

  @override
  List<Object?> get props =>
      <Object?>[name, attempts, bestScore, averageScore, correct, answered];
}

/// The whole dashboard: everything the user has done, and the same split by
/// subject.
class StatsSummary extends Equatable {
  const StatsSummary({
    required this.attempts,
    required this.answered,
    required this.correct,
    required this.averageScore,
    required this.bestScore,
    required this.subjects,
  });

  const StatsSummary.empty()
      : attempts = 0,
        answered = 0,
        correct = 0,
        averageScore = 0,
        bestScore = 0,
        subjects = const <SubjectStats>[];

  final int attempts;
  final int answered;
  final int correct;
  final int averageScore;
  final int bestScore;
  final List<SubjectStats> subjects;

  bool get isEmpty => attempts == 0;

  @override
  List<Object?> get props =>
      <Object?>[attempts, answered, correct, averageScore, bestScore, subjects];
}
