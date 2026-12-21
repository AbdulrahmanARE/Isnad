import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/data/exam_run_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/exam_run.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/history/exam_history_cubit.dart';
import 'package:isnad/features/exams/presentation/history/exam_history_screen.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam() {
  return Exam(
    title: 'Chapter 1',
    subject: const ExamSubject(name: 'CS316'),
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

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;
  late ExamRepository exams;
  late ExamRunRepository runs;
  late ExamHistoryCubit cubit;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    exams = ExamRepository(database);
    runs = ExamRunRepository(database);
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  Future<void> pumpHistory(WidgetTester tester, int examId) async {
    cubit = ExamHistoryCubit(exams, runs, examId);
    await cubit.load();
    await tester.pumpWidget(
      BlocProvider<ExamHistoryCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExamHistoryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('says so when there is no attempt yet', (
    WidgetTester tester,
  ) async {
    final int examId = await exams.saveExam(buildExam());
    await pumpHistory(tester, examId);

    expect(tester.takeException(), isNull);
    expect(find.text('لسه ماعملتش محاولة في الامتحان ده'), findsOneWidget);
  });

  testWidgets('lists finished attempts with their scores', (
    WidgetTester tester,
  ) async {
    final int examId = await exams.saveExam(buildExam());
    for (final int score in <int>[40, 100]) {
      final int runId = await runs.startRun(
        ExamRun(
          examId: examId,
          config: const RunConfig(
            filter: RunQuestionFilter.all,
            shuffleQuestions: false,
            shuffleOptions: false,
            count: 1,
          ),
          questionIds: const <String>['q1'],
          answers: <int, Set<String>>{
            0: <String>{'b'},
          },
          currentIndex: 0,
          total: 1,
        ),
      );
      await runs.finishRun(
        runId: runId,
        scorePercent: score,
        correctCount: score == 100 ? 1 : 0,
      );
    }

    await pumpHistory(tester, examId);

    expect(tester.takeException(), isNull);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('40%'), findsOneWidget);
  });
}
