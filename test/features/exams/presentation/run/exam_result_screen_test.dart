import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/presentation/run/exam_result_screen.dart';
import 'package:isnad/features/exams/presentation/run/exam_run_cubit.dart';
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
      ),
    ],
  );
}

void main() {
  testWidgets('shows the score, the split and no overflow on a small phone', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final ExamRunCubit cubit = ExamRunCubit(
      buildExam(),
      const RunConfig(
        filter: RunQuestionFilter.all,
        shuffleQuestions: false,
        shuffleOptions: false,
        count: 10,
      ),
    );
    cubit.select('b');
    cubit.next();
    cubit.select('true');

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
          home: const ExamResultScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('مراجعة الأسئلة الخاطئة'), findsOneWidget);

    await cubit.close();
  });
}
