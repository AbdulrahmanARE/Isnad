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

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    exams = ExamRepository(database);
    runs = ExamRunRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves an open attempt with its answers and where it stopped', () async {
    final int examId = await exams.saveExam(buildExam());

    final int runId = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: <int, Set<String>>{
          0: <String>{'b'},
        },
        currentIndex: 1,
        total: 2,
      ),
    );
    await runs.saveProgress(
      runId: runId,
      answers: <int, Set<String>>{
        0: <String>{'b'},
        1: <String>{'false'},
      },
      currentIndex: 1,
    );

    final ExamRun? open = await runs.openRun(examId);
    expect(open, isNotNull);
    expect(open!.id, runId);
    expect(open.questionIds, <String>['q1', 'q2']);
    expect(open.answers[0], <String>{'b'});
    expect(open.answers[1], <String>{'false'});
    expect(open.currentIndex, 1);
    expect(open.isFinished, isFalse);
  });

  test('a finished attempt is never resumed and keeps its score', () async {
    final int examId = await exams.saveExam(buildExam());
    final int runId = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 2,
      ),
    );

    await runs.finishRun(runId: runId, scorePercent: 50, correctCount: 1);

    expect(await runs.openRun(examId), isNull);
    final List<ExamRun> finished = await runs.finishedRuns(examId);
    expect(finished, hasLength(1));
    expect(finished.single.scorePercent, 50);
    expect(finished.single.correctCount, 1);
  });

  test('a new attempt leaves the old result alone', () async {
    final int examId = await exams.saveExam(buildExam());
    final int first = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 2,
      ),
    );
    await runs.finishRun(runId: first, scorePercent: 0, correctCount: 0);

    await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q2', 'q1'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 2,
      ),
    );

    final List<ExamRun> finished = await runs.finishedRuns(examId);
    expect(finished, hasLength(1));
    expect(finished.single.scorePercent, 0);

    final ExamRun? open = await runs.openRun(examId);
    expect(open, isNotNull);
    expect(open!.questionIds, <String>['q2', 'q1']);
  });

  test('renaming keeps the questions and deleting takes the attempts too',
      () async {
    final int examId = await exams.saveExam(buildExam());
    final int runId = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 2,
      ),
    );
    await runs.finishRun(runId: runId, scorePercent: 50, correctCount: 1);

    await exams.renameExam(examId, 'CS316 - الفصل الأول');
    final summary = (await exams.listExams()).single;
    expect(summary.title, 'CS316 - الفصل الأول');
    expect(summary.questionCount, 2);
    expect(summary.lastScorePercent, 50);

    await exams.deleteExam(examId);
    expect(await exams.listExams(), isEmpty);
    expect(await runs.finishedRuns(examId), isEmpty);
  });

  test('the exam list carries the last score and the open-attempt flag',
      () async {
    final int examId = await exams.saveExam(buildExam());

    expect((await exams.listExams()).single.hasOpenRun, isFalse);
    expect((await exams.listExams()).single.lastScorePercent, isNull);

    final int runId = await runs.startRun(
      ExamRun(
        examId: examId,
        config: config,
        questionIds: const <String>['q1', 'q2'],
        answers: <int, Set<String>>{},
        currentIndex: 0,
        total: 2,
      ),
    );
    await runs.finishRun(runId: runId, scorePercent: 100, correctCount: 2);

    final summary = (await exams.listExams()).single;
    expect(summary.lastScorePercent, 100);
    expect(summary.hasOpenRun, isFalse);
  });
}
