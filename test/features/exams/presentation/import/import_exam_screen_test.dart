import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/domain/exam_parser.dart';
import 'package:isnad/features/exams/presentation/import/import_exam_cubit.dart';
import 'package:isnad/features/exams/presentation/import/import_exam_screen.dart';
import 'package:isnad/features/subjects/data/subject_repository.dart';
import 'package:isnad/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> examJson() {
  return <String, dynamic>{
    'schemaVersion': '1.0',
    'exam': {
      'title': 'Chapter 1 practice',
      'subject': {'name': 'Modeling and Simulation', 'code': 'CS316'},
      'language': 'mixed',
      'sources': <dynamic>[],
      'questions': <dynamic>[
        {
          'id': 'q_001',
          'type': 'mcq',
          'question': 'Which one is a continuous variable?',
          'options': <dynamic>[
            {'id': 'a', 'text': 'Number of customers'},
            {'id': 'b', 'text': 'Temperature'},
          ],
          'correctAnswer': {
            'type': 'single',
            'optionIds': <String>['b'],
          },
          'explanation': 'الحرارة متغير مستمر.',
        },
      ],
    },
  };
}

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  late AppDatabase database;
  late SubjectRepository subjects;
  late ImportExamCubit cubit;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    subjects = SubjectRepository(database);
    cubit = ImportExamCubit(
      const ExamParser(),
      ExamRepository(database),
      subjects,
    );
  });

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  /// The screen now opens on the prompt, so the import half is further down.
  Future<void> scrollToImport(WidgetTester tester) async {
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pumpAndSettle();
  }

  Future<void> pumpScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ar'),
        localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider<ImportExamCubit>.value(
          value: cubit,
          child: const ImportExamScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('opens on the import screen with both input modes', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    expect(find.text('ضيف امتحان'), findsOneWidget);
    expect(find.text('من ملف'), findsOneWidget);
    expect(find.text('لصق نص'), findsOneWidget);
  });

  testWidgets('shows the exam summary and the save button for a valid file', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    cubit.parseText(jsonEncode(examJson()));
    await tester.pumpAndSettle();
    await scrollToImport(tester);

    expect(find.text('Chapter 1 practice'), findsOneWidget);
    expect(find.text('احفظ الامتحان'), findsOneWidget);
  });

  testWidgets('shows the error instead of a save button for a broken file', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    cubit.parseText('not json at all');
    await tester.pumpAndSettle();
    await scrollToImport(tester);

    expect(find.text('أخطاء (1)'), findsOneWidget);
    expect(find.text('احفظ الامتحان'), findsNothing);
  });

  testWidgets('waits for a subject the user has before saving', (
    WidgetTester tester,
  ) async {
    await subjects.add('Math');
    await subjects.add('physics');
    await pumpScreen(tester);

    cubit.parseText(jsonEncode(examJson()));
    await tester.pumpAndSettle();
    await scrollToImport(tester);

    // The file's subject is not one of theirs, so nothing is picked yet.
    expect(find.text('المادة في الملف: Modeling and Simulation'), findsOneWidget);
    final Finder save = find.widgetWithText(FilledButton, 'احفظ الامتحان');
    expect(tester.widget<FilledButton>(save).onPressed, isNull);

    cubit.setSubject('Math');
    await tester.pumpAndSettle();

    expect(tester.widget<FilledButton>(save).onPressed, isNotNull);
  });

  testWidgets('sends the user to settings when there are no subjects', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    cubit.parseText(jsonEncode(examJson()));
    await tester.pumpAndSettle();
    await scrollToImport(tester);

    expect(find.text('افتح المواد'), findsOneWidget);
  });

  testWidgets('puts the prompt first, above the import', (
    WidgetTester tester,
  ) async {
    await pumpScreen(tester);

    // The prompt is step one of the screen, not an icon in the app bar.
    expect(find.text('١. البرومبت'), findsOneWidget);
    expect(find.text('٢. استورد الامتحان'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'انسخ الـPrompt'),
      findsOneWidget,
    );
  });
}
