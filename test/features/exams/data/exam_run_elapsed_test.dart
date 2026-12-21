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

  test('keeps the time the screen worked out', () async {
    final int id = await runs.startRun(attempt());

    await runs.saveProgress(
      runId: id,
      answers: <int, Set<String>>{
        0: <String>{'b'},
      },
      currentIndex: 0,
      elapsedSeconds: 40,
    );

    await runs.finishRun(
      runId: id,
      scorePercent: 100,
      correctCount: 1,
      elapsedSeconds: 95,
    );

    final ExamRun? saved = await runs.runById(id);
    expect(saved!.elapsedSeconds, 95);
  });

  test('carries the time across a session the app sat closed', () async {
    final int id = await runs.startRun(attempt());

    await runs.saveProgress(
      runId: id,
      answers: <int, Set<String>>{
        0: <String>{'b'},
      },
      currentIndex: 0,
      elapsedSeconds: 60,
    );

    // A day later the attempt is picked back up: the time it already has stays,
    // and the closed day is not added to it.
    now = now.add(const Duration(hours: 24));
    final ExamRun? resumed = await runs.resumeRun(id);

    expect(resumed!.elapsedSeconds, 60);
    expect(
      elapsedSoFar(
        carriedSeconds: resumed.elapsedSeconds,
        sessionStart: now,
        now: now.add(const Duration(seconds: 15)),
      ),
      75,
    );
  });

  test('adds this sitting to what the attempt already had', () {
    final DateTime start = DateTime.utc(2026, 12, 21, 10);
    expect(
      elapsedSoFar(carriedSeconds: 0, sessionStart: start, now: start),
      0,
    );
    expect(
      elapsedSoFar(
        carriedSeconds: 60,
        sessionStart: start,
        now: start.add(const Duration(seconds: 35)),
      ),
      95,
    );
    // A clock that jumps backwards never takes time away.
    expect(
      elapsedSoFar(
        carriedSeconds: 60,
        sessionStart: start,
        now: start.subtract(const Duration(seconds: 5)),
      ),
      60,
    );
  });

  test('shows the time as minutes and seconds', () {
    expect(formatElapsed(0), '00:00');
    expect(formatElapsed(65), '01:05');
    expect(formatElapsed(3725), '1:02:05');
  });
}
