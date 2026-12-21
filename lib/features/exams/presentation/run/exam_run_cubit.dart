import 'dart:math';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/models/exam.dart';
import '../../domain/models/question.dart';
import '../../domain/models/question_option.dart';
import 'exam_run_state.dart';
import 'run_models.dart';

/// Holds one run: which questions, in which order, and what the user answered.
class ExamRunCubit extends Cubit<ExamRunState> {
  ExamRunCubit(Exam exam, RunConfig config, {Random? random})
      : _random = random ?? Random(),
        super(_build(exam, config, random ?? Random()));

  /// Picks an unfinished attempt back up exactly where it stopped.
  ExamRunCubit.restore(
    Exam exam,
    RunConfig config, {
    required List<String> questionIds,
    required Map<int, Set<String>> answers,
    required int index,
    Random? random,
  })  : _random = random ?? Random(),
        super(_restore(exam, config, questionIds, answers, index));

  final Random _random;

  static ExamRunState _build(Exam exam, RunConfig config, Random random) {
    final List<Question> filtered = exam.questions.where((Question question) {
      return switch (config.filter) {
        RunQuestionFilter.all => true,
        RunQuestionFilter.mcqOnly => question.type == QuestionType.mcq,
        RunQuestionFilter.tfOnly => question.type == QuestionType.tf,
      };
    }).toList();

    final List<Question> ordered = config.shuffleQuestions
        ? (List<Question>.of(filtered)..shuffle(random))
        : filtered;

    final List<Question> picked =
        ordered.take(config.count.clamp(0, ordered.length)).toList();

    final List<RunQuestion> questions = picked.map((Question question) {
      final List<QuestionOption> options = List<QuestionOption>.of(
        question.options,
      );
      if (config.shuffleOptions) {
        options.shuffle(random);
      }
      return RunQuestion(question: question, options: options);
    }).toList(growable: false);

    return ExamRunState(
      exam: exam,
      config: config,
      questions: questions,
      answers: <int, Set<String>>{},
      index: 0,
    );
  }

  /// The questions of this attempt in order, for saving.
  List<String> get questionIds =>
      state.questions.map((RunQuestion q) => q.question.id).toList();

  static ExamRunState _restore(
    Exam exam,
    RunConfig config,
    List<String> questionIds,
    Map<int, Set<String>> answers,
    int index,
  ) {
    final Map<String, Question> byId = <String, Question>{
      for (final Question question in exam.questions) question.id: question,
    };
    final List<RunQuestion> questions = <RunQuestion>[
      for (final String id in questionIds)
        if (byId[id] != null)
          RunQuestion(question: byId[id]!, options: byId[id]!.options),
    ];
    final Map<int, Set<String>> kept = <int, Set<String>>{
      for (final MapEntry<int, Set<String>> entry in answers.entries)
        if (entry.key >= 0 && entry.key < questions.length) entry.key: entry.value,
    };

    return ExamRunState(
      exam: exam,
      config: config,
      questions: questions,
      answers: kept,
      index: index.clamp(0, questions.isEmpty ? 0 : questions.length - 1),
    );
  }

  /// A question is locked once answered, so the score cannot be gamed.
  void select(String optionId) {
    if (state.currentAnswered || state.total == 0) {
      return;
    }
    final Map<int, Set<String>> answers = Map<int, Set<String>>.of(state.answers)
      ..[state.index] = <String>{optionId};
    emit(state.copyWith(answers: answers));
  }

  void next() {
    if (state.index + 1 >= state.total) {
      return;
    }
    emit(state.copyWith(index: state.index + 1));
  }

  void previous() {
    if (state.index == 0) {
      return;
    }
    emit(state.copyWith(index: state.index - 1));
  }

  void jumpTo(int index) {
    if (index < 0 || index >= state.total) {
      return;
    }
    emit(state.copyWith(index: index));
  }

  /// Starts the same run again with the same settings.
  void restart() {
    emit(_build(state.exam, state.config, _random));
  }
}
