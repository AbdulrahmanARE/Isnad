import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/domain/exam_parser.dart';
import 'package:isnad/features/exams/domain/models/exam_issue.dart';
import 'package:isnad/features/exams/presentation/import/import_exam_cubit.dart';
import 'package:isnad/features/exams/presentation/import/import_exam_state.dart';
import 'package:isnad/features/subjects/data/subject_repository.dart';
import 'package:isnad/features/subjects/domain/subject.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Map<String, dynamic> validExamJson() {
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
    databaseFactory = databaseFactoryFfi;
  });

  late AppDatabase database;
  late ExamRepository repository;
  late SubjectRepository subjects;
  late ImportExamCubit cubit;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    repository = ExamRepository(database);
    subjects = SubjectRepository(database);
    cubit = ImportExamCubit(const ExamParser(), repository, subjects);
  });

  /// The subjects the user keeps in settings, loaded into the picker.
  Future<void> keepSubjects(List<String> names) async {
    for (final String name in names) {
      await subjects.add(name);
    }
    await cubit.loadSubjects();
  }

  tearDown(() async {
    await cubit.close();
    await database.close();
  });

  test('reads pasted text and marks it importable', () {
    cubit.parseText(jsonEncode(validExamJson()));

    expect(cubit.state.status, ImportExamStatus.ready);
    expect(cubit.state.canImport, isTrue);
    expect(cubit.state.result!.exam!.questions, hasLength(1));
  });

  test('reports text that is not json at all', () {
    cubit.parseText('{ this is not json');

    expect(cubit.state.status, ImportExamStatus.ready);
    expect(cubit.state.canImport, isFalse);
    expect(cubit.state.result!.errors.single.code, ExamIssueCode.invalidJson);
  });

  test('keeps a file with errors out of the database', () {
    final Map<String, dynamic> json = validExamJson();
    json['schemaVersion'] = '9.9';

    cubit.parseText(jsonEncode(json));

    expect(cubit.state.canImport, isFalse);
    expect(
      cubit.state.result!.errors.single.code,
      ExamIssueCode.unsupportedSchemaVersion,
    );
  });

  test('clears everything when the text is emptied', () {
    cubit.parseText(jsonEncode(validExamJson()));
    cubit.parseText('   ');

    expect(cubit.state.status, ImportExamStatus.idle);
    expect(cubit.state.result, isNull);
  });

  test('saving stores the exam and reports its id', () async {
    await keepSubjects(<String>['Modeling and Simulation']);
    cubit.parseText(jsonEncode(validExamJson()), sourceName: 'chapter1.json');

    final bool saved = await cubit.save();

    expect(saved, isTrue);
    expect(cubit.state.status, ImportExamStatus.saved);
    expect(cubit.state.savedExamId, isNotNull);
    final List<dynamic> exams = await repository.listExams();
    expect(exams, hasLength(1));
  });

  test('starts the name from the json and saves the edited one', () async {
    await keepSubjects(<String>['Modeling and Simulation']);
    cubit.parseText(jsonEncode(validExamJson()), sourceName: 'chapter1.json');

    // The field starts with the name the model put in the file.
    expect(cubit.state.title, 'Chapter 1 practice');

    cubit.setTitle('CS316 - الفصل الأول');
    await cubit.save();

    final List<dynamic> exams = await repository.listExams();
    expect(exams.single.title, 'CS316 - الفصل الأول');
  });

  test('an empty name falls back to the name in the json', () async {
    await keepSubjects(<String>['Modeling and Simulation']);
    cubit.parseText(jsonEncode(validExamJson()));
    cubit.setTitle('   ');
    await cubit.save();

    final List<dynamic> exams = await repository.listExams();
    expect(exams.single.title, 'Chapter 1 practice');
  });

  test('saving a broken file does nothing', () async {
    cubit.parseText('nonsense');

    final bool saved = await cubit.save();

    expect(saved, isFalse);
    expect(await repository.listExams(), isEmpty);
  });

  test('saving waits for a subject from the list', () async {
    cubit.parseText(jsonEncode(validExamJson()));

    expect(cubit.state.subject, isEmpty);
    expect(cubit.state.hasSubject, isFalse);
    expect(await cubit.save(), isFalse);
    expect(await repository.listExams(), isEmpty);
  });

  test('takes the matching subject from the list, not the json spelling', () async {
    await keepSubjects(<String>['modeling and simulation']);

    cubit.parseText(jsonEncode(validExamJson()));

    expect(cubit.state.subject, 'modeling and simulation');
  });

  test('picks the only subject on its own', () async {
    await keepSubjects(<String>['Math']);

    cubit.parseText(jsonEncode(validExamJson()));

    expect(cubit.state.subject, 'Math');
  });

  test('saving never adds a subject to the list', () async {
    await keepSubjects(<String>['Math', 'physics']);
    cubit.parseText(jsonEncode(validExamJson()));

    // Two subjects and the file's one is neither, so the user picks.
    expect(cubit.state.subject, isEmpty);
    cubit.setSubject('Math');

    expect(await cubit.save(), isTrue);
    final List<Subject> list = await subjects.list();
    expect(
      list.map((Subject subject) => subject.name),
      <String>['Math', 'physics'],
    );
  });
}
