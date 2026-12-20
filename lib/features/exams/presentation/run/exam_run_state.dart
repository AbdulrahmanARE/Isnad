import 'package:equatable/equatable.dart';

import '../../domain/models/exam.dart';
import '../../domain/models/question.dart';
import 'run_models.dart';

class ExamRunState extends Equatable {
  const ExamRunState({
    required this.exam,
    required this.config,
    required this.questions,
    required this.answers,
    required this.index,
  });

  final Exam exam;
  final RunConfig config;
  final List<RunQuestion> questions;

  /// Question index to the option ids the user picked.
  final Map<int, Set<String>> answers;
  final int index;

  RunQuestion get current => questions[index];
  int get total => questions.length;
  int get answeredCount => answers.length;
  bool get currentAnswered => answers.containsKey(index);
  Set<String> get currentSelection => answers[index] ?? const <String>{};

  bool isAnswered(int questionIndex) => answers.containsKey(questionIndex);

  bool isCorrect(int questionIndex) {
    final Set<String>? picked = answers[questionIndex];
    if (picked == null) {
      return false;
    }
    final Set<String> expected =
        questions[questionIndex].question.correctOptionIds.toSet();
    return picked.length == expected.length && picked.containsAll(expected);
  }

  int get correctCount {
    var count = 0;
    for (var i = 0; i < questions.length; i++) {
      if (isCorrect(i)) {
        count++;
      }
    }
    return count;
  }

  int get wrongCount => answeredCount - correctCount;

  int get unansweredCount => total - answeredCount;

  /// Percentage of the whole run, like the prototype's final score.
  int get percent => total == 0 ? 0 : ((correctCount / total) * 100).round();

  int typeTotal(QuestionType type) =>
      questions.where((RunQuestion q) => q.question.type == type).length;

  int typeCorrect(QuestionType type) {
    var count = 0;
    for (var i = 0; i < questions.length; i++) {
      if (questions[i].question.type == type && isCorrect(i)) {
        count++;
      }
    }
    return count;
  }

  ExamRunState copyWith({
    Map<int, Set<String>>? answers,
    int? index,
  }) {
    return ExamRunState(
      exam: exam,
      config: config,
      questions: questions,
      answers: answers ?? this.answers,
      index: index ?? this.index,
    );
  }

  @override
  List<Object?> get props => <Object?>[exam, config, questions, answers, index];
}
