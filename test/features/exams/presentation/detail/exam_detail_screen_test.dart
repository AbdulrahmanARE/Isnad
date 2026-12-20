import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/detail/exam_detail_cubit.dart';
import 'package:isnad/features/exams/presentation/detail/exam_detail_screen.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;
  late ExamRepository repository;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    repository = ExamRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<ExamDetailCubit> pumpDetail(WidgetTester tester, int examId) async {
    final ExamDetailCubit cubit = ExamDetailCubit(repository, examId);
    await cubit.load();
    await tester.pumpWidget(
      BlocProvider<ExamDetailCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExamDetailScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return cubit;
  }

  testWidgets('shows the question, its answer and its explanation', (
    WidgetTester tester,
  ) async {
    final int examId = await repository.saveExam(
      Exam(
        title: 'Chapter 1 practice',
        subject: const ExamSubject(name: 'Modeling and Simulation'),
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
      ),
    );

    final ExamDetailCubit cubit = await pumpDetail(tester, examId);

    expect(tester.takeException(), isNull);
    expect(cubit.state.exam?.title, 'Chapter 1 practice');
    expect(
      find.textContaining('Which one is a continuous variable?'),
      findsOneWidget,
    );
    expect(find.text('Temperature'), findsOneWidget);
    expect(find.text('الحرارة متغير مستمر.'), findsOneWidget);
    expect(find.text('الشرح'), findsOneWidget);
  });
}
