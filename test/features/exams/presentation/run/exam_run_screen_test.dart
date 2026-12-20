import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/run/exam_run_cubit.dart';
import 'package:isnad/features/exams/presentation/run/exam_run_screen.dart';
import 'package:isnad/features/exams/presentation/run/run_models.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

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
        text: 'Which one is continuous?',
        options: const <QuestionOption>[
          QuestionOption(id: 'a', text: 'Customers'),
          QuestionOption(id: 'b', text: 'Temperature'),
        ],
        correctOptionIds: const <String>['b'],
        explanation: 'الحرارة متغير مستمر.',
        hint: 'فكر في اللي بيتقاس بأي قيمة.',
      ),
      Question(
        id: 'q2',
        type: QuestionType.tf,
        text: 'Simulation always needs a computer.',
        options: const <QuestionOption>[
          QuestionOption(id: 'true', text: 'صح'),
          QuestionOption(id: 'false', text: 'غلط'),
        ],
        correctOptionIds: const <String>['false'],
        explanation: 'المحاكاة ممكن تكون يدوية.',
      ),
    ],
  );
}

void main() {
  Future<void> pumpRun(WidgetTester tester) async {
    final ExamRunCubit cubit = ExamRunCubit(
      buildExam(),
      const RunConfig(
        filter: RunQuestionFilter.all,
        shuffleQuestions: false,
        shuffleOptions: false,
        count: 10,
      ),
    );
    await tester.pumpWidget(
      BlocProvider<ExamRunCubit>.value(
        value: cubit,
        child: MaterialApp(
          locale: const Locale('ar'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          home: const ExamRunScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('answers a question, shows the explanation, then moves on', (
    WidgetTester tester,
  ) async {
    await pumpRun(tester);

    expect(find.text('Which one is continuous?'), findsOneWidget);
    expect(find.text('الحرارة متغير مستمر.'), findsNothing);

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('الحرارة متغير مستمر.'), findsOneWidget);

    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    expect(find.text('Simulation always needs a computer.'), findsOneWidget);
  });

  testWidgets('fits a small phone without overflowing', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpRun(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('Which one is continuous?'), findsOneWidget);
  });

  testWidgets('the last question finishes into the result screen', (
    WidgetTester tester,
  ) async {
    await pumpRun(tester);

    await tester.tap(find.text('Temperature'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('التالي'));
    await tester.pumpAndSettle();

    // On the last question the next button is the finish button.
    expect(find.text('التالي'), findsNothing);
    await tester.tap(find.text('إنهاء الامتحان'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('النتيجة'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('shows the hint only when asked', (WidgetTester tester) async {
    await pumpRun(tester);

    expect(find.text('فكر في اللي بيتقاس بأي قيمة.'), findsNothing);

    await tester.tap(find.text('عرض التلميح'));
    await tester.pumpAndSettle();

    expect(find.text('فكر في اللي بيتقاس بأي قيمة.'), findsOneWidget);
  });
}
