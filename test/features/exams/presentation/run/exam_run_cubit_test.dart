import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/run/exam_run_cubit.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';

Question mcq(String id) {
  return Question(
    id: id,
    type: QuestionType.mcq,
    text: 'Question $id',
    options: const <QuestionOption>[
      QuestionOption(id: 'a', text: 'A'),
      QuestionOption(id: 'b', text: 'B'),
    ],
    correctOptionIds: const <String>['b'],
    explanation: 'because',
  );
}

Question tf(String id) {
  return Question(
    id: id,
    type: QuestionType.tf,
    text: 'Question $id',
    options: const <QuestionOption>[
      QuestionOption(id: 'true', text: 'صح'),
      QuestionOption(id: 'false', text: 'غلط'),
    ],
    correctOptionIds: const <String>['true'],
  );
}

Exam buildExam() {
  return Exam(
    title: 'Chapter 1',
    subject: const ExamSubject(name: 'Modeling'),
    language: ExamLanguage.mixed,
    sources: const <ExamSource>[],
    questions: <Question>[mcq('q1'), mcq('q2'), tf('q3')],
  );
}

RunConfig config({
  RunQuestionFilter filter = RunQuestionFilter.all,
  bool shuffleQuestions = false,
  bool shuffleOptions = false,
  int count = 100,
}) {
  return RunConfig(
    filter: filter,
    shuffleQuestions: shuffleQuestions,
    shuffleOptions: shuffleOptions,
    count: count,
  );
}

void main() {
  test('keeps the original order and caps the count at what exists', () {
    final ExamRunCubit cubit = ExamRunCubit(buildExam(), config(), random: Random(1));

    expect(cubit.state.total, 3);
    expect(cubit.state.questions.first.question.id, 'q1');
    expect(cubit.state.percent, 0);

    cubit.close();
  });

  test('filters to one question type', () {
    final ExamRunCubit cubit = ExamRunCubit(
      buildExam(),
      config(filter: RunQuestionFilter.tfOnly),
    );

    expect(cubit.state.total, 1);
    expect(cubit.state.questions.single.question.type, QuestionType.tf);

    cubit.close();
  });

  test('counts a right and a wrong answer, and locks a question', () {
    final ExamRunCubit cubit = ExamRunCubit(buildExam(), config());

    cubit.select('b');
    expect(cubit.state.isCorrect(0), isTrue);
    expect(cubit.state.answeredCount, 1);
    expect(cubit.state.percent, 33);

    // Locked: a second tap on an answered question changes nothing.
    cubit.select('a');
    expect(cubit.state.isCorrect(0), isTrue);

    cubit.next();
    cubit.select('a');
    expect(cubit.state.isCorrect(1), isFalse);
    expect(cubit.state.correctCount, 1);
    expect(cubit.state.wrongCount, 1);

    cubit.close();
  });

  test('restart clears every answer', () {
    final ExamRunCubit cubit = ExamRunCubit(buildExam(), config());

    cubit.select('b');
    cubit.next();
    cubit.restart();

    expect(cubit.state.answeredCount, 0);
    expect(cubit.state.index, 0);
    expect(cubit.state.total, 3);

    cubit.close();
  });

  test('restores an attempt with its answers and its place', () {
    final ExamRunCubit cubit = ExamRunCubit.restore(
      buildExam(),
      config(),
      questionIds: <String>['q3', 'q1'],
      answers: <int, Set<String>>{
        0: <String>{'true'},
      },
      index: 1,
    );

    expect(cubit.state.total, 2);
    expect(cubit.state.questions.first.question.id, 'q3');
    expect(cubit.state.answers[0], <String>{'true'});
    expect(cubit.state.index, 1);
    expect(cubit.state.correctCount, 1);

    cubit.close();
  });

  test('a smaller count picks that many questions', () {
    final ExamRunCubit cubit = ExamRunCubit(buildExam(), config(count: 2));

    expect(cubit.state.total, 2);

    cubit.close();
  });
}
