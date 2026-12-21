import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/subjects/data/subject_repository.dart';
import 'package:isnad/features/subjects/domain/subject.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam(String subject) {
  return Exam(
    title: '$subject exam',
    subject: ExamSubject(name: subject),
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
  late SubjectRepository subjects;
  late ExamRepository exams;

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    subjects = SubjectRepository(database);
    exams = ExamRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('adding the same name twice keeps one subject', () async {
    final Subject first = await subjects.add('CS316');
    final Subject again = await subjects.add('CS316');

    expect(again.id, first.id);
    expect((await subjects.list()).length, 1);
  });

  test('renaming a subject moves its exams with it', () async {
    final int examId = await exams.saveExam(buildExam('CS 316'));
    final Subject subject = await subjects.add('CS 316');

    await subjects.rename(subject.id, 'CS316 - Modeling');

    final List<Subject> list = await subjects.list();
    expect(list.single.name, 'CS316 - Modeling');
    final summary = (await exams.listExams()).single;
    expect(summary.subjectName, 'CS316 - Modeling');
    expect(summary.id, examId);
  });

  test('counts the exams filed under a subject', () async {
    final Subject subject = await subjects.add('CS316');
    await exams.saveExam(buildExam('CS316'));
    await exams.saveExam(buildExam('CS316'));

    expect(await subjects.examCount(subject), 2);
  });

  test('deleting a subject leaves the exams alone', () async {
    final Subject subject = await subjects.add('CS316');
    await exams.saveExam(buildExam('CS316'));

    await subjects.delete(subject.id);

    expect(await subjects.list(), isEmpty);
    expect((await exams.listExams()).single.subjectName, 'CS316');
  });
}
