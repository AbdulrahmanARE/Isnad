import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/data/exam_run_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/exam_run.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam() {
  return Exam(
    title: 'Chapter 1',
    subject: const ExamSubject(name: 'Modeling'),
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
    ],
  );
}

const RunConfig config = RunConfig(
  filter: RunQuestionFilter.all,
  shuffleQuestions: false,
  shuffleOptions: false,
  count: 1,
);

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;
  late ExamRunRepository runs;
  late int examId;
  late DateTime now;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    examId = await ExamRepository(database).saveExam(buildExam());
    now = DateTime.utc(2026, 12, 21, 10);
    runs = ExamRunRepository(database, clock: () => now);
  });

  tearDown(() async {
    await database.close();
  });

  ExamRun attempt() => ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 1,
      );

  test('adds up the time the attempt actually ran', () async {
    final int id = await runs.startRun(attempt());

    now = now.add(const Duration(seconds: 90));
    await runs.saveProgress(
      runId: id,
      answers: <int, Set<String>>{
        0: <String>{'b'},
      },
      currentIndex: 0,
    );

    now = now.add(const Duration(seconds: 30));
    await runs.finishRun(runId: id, scorePercent: 100, correctCount: 1);

    final ExamRun? saved = await runs.runById(id);
    expect(saved!.elapsedSeconds, 120);
  });

  test('does not count the day the app sat closed', () async {
    final int id = await runs.startRun(attempt());

    now = now.add(const Duration(seconds: 60));
    await runs.saveProgress(
      runId: id,
      answers: <int, Set<String>>{
        0: <String>{'b'},
      },
      currentIndex: 0,
    );

    // The app stays closed for a day, then the attempt is picked back up.
    now = now.add(const Duration(hours: 24));
    await runs.resumeRun(id);

    now = now.add(const Duration(seconds: 15));
    await runs.finishRun(runId: id, scorePercent: 100, correctCount: 1);

    final ExamRun? saved = await runs.runById(id);
    expect(saved!.elapsedSeconds, 75);
  });

  test('shows the time as minutes and seconds', () {
    expect(formatElapsed(0), '00:00');
    expect(formatElapsed(65), '01:05');
    expect(formatElapsed(3725), '1:02:05');
  });

  test('counts the time from when the exam was opened', () async {
    final DateTime opened = now.subtract(const Duration(seconds: 40));
    final int id = await runs.startRun(attempt(), startedAt: opened);

    now = now.add(const Duration(seconds: 20));
    await runs.finishRun(runId: id, scorePercent: 100, correctCount: 1);

    final ExamRun? saved = await runs.runById(id);
    expect(saved!.elapsedSeconds, 60);
  });
}
