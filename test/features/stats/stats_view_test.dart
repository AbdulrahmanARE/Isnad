import 'package:flutter_bloc/flutter_bloc.dart';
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
import 'package:isnad/features/stats/presentation/stats_cubit.dart';
import 'package:isnad/features/stats/presentation/stats_screen.dart';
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
  late StatsCubit cubit;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  Future<void> pumpStats(WidgetTester tester) async {
    await tester.pumpWidget(
      BlocProvider<StatsCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: StatsView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state before any attempt', (
    WidgetTester tester,
  ) async {
    cubit = StatsCubit(
      StatsRepository(
        ExamRepository(database),
        ExamRunRepository(database),
      ),
    );
    await cubit.load();
    await pumpStats(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('لسه ماعملتش أي امتحان'), findsOneWidget);
  });

  testWidgets('shows the average, the best score and the subject', (
    WidgetTester tester,
  ) async {
    final ExamRepository exams = ExamRepository(database);
    final ExamRunRepository runs = ExamRunRepository(database);
    final int examId = await exams.saveExam(buildExam());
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
    await runs.finishRun(runId: runId, scorePercent: 80, correctCount: 1);

    cubit = StatsCubit(StatsRepository(exams, runs));
    await cubit.load();
    await pumpStats(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('80%'), findsWidgets);
    expect(find.text('CS316'), findsOneWidget);
    expect(find.text('متوسط نتايجك'), findsOneWidget);
  });
}
