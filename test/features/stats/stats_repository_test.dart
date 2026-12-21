import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/data/exam_run_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/exam_run.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';
import 'package:isnad/features/stats/data/stats_repository.dart';
import 'package:isnad/features/stats/domain/stats_summary.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam(String subject) {
  return Exam(
    title: '$subject exam',
    subject: ExamSubject(name: subject),
    language: ExamLanguage.mixed,
    sources: const <ExamSource>[],
    questions: <Question>[
      Question(
        id: 'q1',
        type: QuestionType.mcq,
        text: 'One',
        options: const <QuestionOption>[
          QuestionOption(id: 'a', text: 'A'),
          QuestionOption(id: 'b', text: 'B'),
        ],
        correctOptionIds: const <String>['b'],
      ),
      Question(
        id: 'q2',
        type: QuestionType.tf,
        text: 'Two',
        options: const <QuestionOption>[
          QuestionOption(id: 'true', text: 'صح'),
          QuestionOption(id: 'false', text: 'غلط'),
        ],
        correctOptionIds: const <String>['true'],
      ),
    ],
  );
}

const RunConfig config = RunConfig(
  filter: RunQuestionFilter.all,
  shuffleQuestions: false,
  shuffleOptions: false,
  count: 2,
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;
  late ExamRepository exams;
  late ExamRunRepository runs;
  late StatsRepository stats;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    exams = ExamRepository(database);
    runs = ExamRunRepository(database);
    stats = StatsRepository(exams, runs);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> saveFinishedRun(
    int examId, {
    required int score,
    required int correct,
    required Map<int, Set<String>> answers,
  }) async {
    final int runId = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: answers,
        currentIndex: 0,
        total: 2,
      ),
    );
    await runs.finishRun(
      runId: runId,
      scorePercent: score,
      correctCount: correct,
    );
  }

  test('an empty database gives an empty dashboard', () async {
    final StatsSummary summary = await stats.load();

    expect(summary.isEmpty, isTrue);
    expect(summary.subjects, isEmpty);
  });

  test('adds up attempts, answers, average and best, and splits by subject',
      () async {
    final int mathId = await exams.saveExam(buildExam('Math'));
    final int physicsId = await exams.saveExam(buildExam('Physics'));

    await saveFinishedRun(
      mathId,
      score: 50,
      correct: 1,
      answers: <int, Set<String>>{
        0: <String>{'b'},
        1: <String>{'false'},
      },
    );
    await saveFinishedRun(
      mathId,
      score: 100,
      correct: 2,
      answers: <int, Set<String>>{
        0: <String>{'b'},
        1: <String>{'true'},
      },
    );
    await saveFinishedRun(
      physicsId,
      score: 0,
      correct: 0,
      answers: <int, Set<String>>{
        0: <String>{'a'},
        1: <String>{'false'},
      },
    );

    final StatsSummary summary = await stats.load();

    expect(summary.attempts, 3);
    expect(summary.answered, 6);
    expect(summary.correct, 3);
    expect(summary.averageScore, 50);
    expect(summary.bestScore, 100);

    final SubjectStats math =
        summary.subjects.firstWhere((SubjectStats s) => s.name == 'Math');
    expect(math.attempts, 2);
    expect(math.bestScore, 100);
    expect(math.averageScore, 75);
    expect(math.correct, 3);
    expect(math.answered, 4);

    final SubjectStats physics =
        summary.subjects.firstWhere((SubjectStats s) => s.name == 'Physics');
    expect(physics.attempts, 1);
    expect(physics.averageScore, 0);
  });
}
