import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/data/exam_run_repository.dart';
import 'package:isnad/features/exams/domain/models/exam_run.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/list/exam_list_cubit.dart';
import 'package:isnad/features/exams/presentation/list/exam_list_view.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam({String title = 'Chapter 1 practice'}) {
  return Exam(
    title: title,
    subject: const ExamSubject(name: 'Modeling and Simulation', code: 'CS316'),
    language: ExamLanguage.mixed,
    sources: const <ExamSource>[],
    questions: <Question>[
      Question(
        id: 'q_001',
        type: QuestionType.mcq,
        text: 'Which one is a continuous variable?',
        options: const <QuestionOption>[
          QuestionOption(id: 'a', text: 'Number of customers'),
          QuestionOption(id: 'b', text: 'Temperature'),
        ],
        correctOptionIds: const <String>['b'],
        explanation: 'الحرارة متغير مستمر.',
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
  late ExamRepository repository;
  late ExamRunRepository runs;
  late ExamListCubit cubit;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    repository = ExamRepository(database);
    runs = ExamRunRepository(database);
    cubit = ExamListCubit(repository, runs);
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  Future<void> pumpList(WidgetTester tester) async {
    // Load first: the loading spinner never settles, so pumpAndSettle would
    // hang if the list were still loading when the frame is pumped.
    await cubit.load();
    await tester.pumpWidget(
      BlocProvider<ExamListCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ExamListView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state when nothing is imported', (
    WidgetTester tester,
  ) async {
    await pumpList(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('لسه مفيش امتحانات'), findsOneWidget);
  });

  testWidgets('shows a continue banner for an unfinished attempt', (
    WidgetTester tester,
  ) async {
    final int examId = await repository.saveExam(buildExam());
    await runs.startRun(
      ExamRun(
        examId: examId,
        config: const RunConfig(
          filter: RunQuestionFilter.all,
          shuffleQuestions: false,
          shuffleOptions: false,
          count: 1,
        ),
        questionIds: const <String>['q_001'],
        answers: <int, Set<String>>{
          0: <String>{'b'},
        },
        currentIndex: 0,
        total: 1,
      ),
    );
    await pumpList(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('كمل الامتحان'), findsOneWidget);
  });

  testWidgets('groups the exams under their subject', (
    WidgetTester tester,
  ) async {
    await repository.saveExam(buildExam(title: 'Chapter 1 practice'));
    await repository.saveExam(buildExam(title: 'Chapter 3 practice'));
    await repository.saveExam(
      Exam(
        title: 'Physics chapter 1',
        subject: const ExamSubject(name: 'Physics'),
        language: ExamLanguage.mixed,
        sources: const <ExamSource>[],
        questions: buildExam().questions,
      ),
    );
    await pumpList(tester);

    // The subject heads its section instead of repeating on every card.
    expect(find.text('Modeling and Simulation'), findsOneWidget);
    expect(find.text('Physics'), findsOneWidget);
    expect(find.text('Chapter 1 practice'), findsOneWidget);
    expect(find.text('Chapter 3 practice'), findsOneWidget);
    expect(find.text('Physics chapter 1'), findsOneWidget);
  });

  testWidgets('renames an exam from its menu', (WidgetTester tester) async {
    await repository.saveExam(buildExam());
    await pumpList(tester);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إعادة تسمية'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'CS316 - الفصل الأول');
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('CS316 - الفصل الأول'), findsOneWidget);
  });

  testWidgets('deletes an exam only after confirming', (
    WidgetTester tester,
  ) async {
    await repository.saveExam(buildExam());
    await pumpList(tester);

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الامتحان'));
    await tester.pumpAndSettle();

    // Cancelling keeps the exam.
    await tester.tap(find.text('إلغاء'));
    await tester.pumpAndSettle();
    expect(await repository.listExams(), hasLength(1));

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('حذف الامتحان'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احذف'));
    await tester.pumpAndSettle();

    expect(await repository.listExams(), isEmpty);
  });

  testWidgets('lists a saved exam with its subject and question count', (
    WidgetTester tester,
  ) async {
    await repository.saveExam(buildExam());
    await pumpList(tester);

    expect(find.text('Chapter 1 practice'), findsOneWidget);
    expect(find.textContaining('Modeling and Simulation'), findsOneWidget);
    expect(find.textContaining('1 سؤال'), findsOneWidget);
  });
}
