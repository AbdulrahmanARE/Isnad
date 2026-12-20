import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/database/app_database.dart';
import 'package:isnad/features/exams/data/exam_repository.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/exam_summary.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/question_option.dart';
import 'package:isnad/features/exams/domain/models/source_evidence.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Exam buildExam({String title = 'Chapter 1 practice'}) {
  return Exam(
    title: title,
    description: 'A small exam',
    subject: const ExamSubject(name: 'Modeling and Simulation', code: 'CS316'),
    language: ExamLanguage.mixed,
    sources: const <ExamSource>[
      ExamSource(id: 'source_001', fileName: 'Lecture_1.pdf', type: 'pdf'),
    ],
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
        hint: 'حاجة بتتغير بسلاسة.',
        explanation: 'الحرارة متغير مستمر.',
        difficulty: 'easy',
        topic: 'Continuous Variables',
        chapter: 'Chapter 1',
        sourceEvidence: const SourceEvidence(
          status: EvidenceStatus.supported,
          references: <SourceReference>[
            SourceReference(
              sourceId: 'source_001',
              quote: 'Continuous variables can take any value.',
              fileName: 'Lecture_1.pdf',
              page: 12,
              chapter: 'Chapter 1',
            ),
          ],
        ),
      ),
      const Question(
        id: 'T/F 1',
        type: QuestionType.tf,
        text: 'A dynamic model changes over time',
        options: <QuestionOption>[
          QuestionOption(id: 'true', text: 'True'),
          QuestionOption(id: 'false', text: 'False'),
        ],
        correctOptionIds: <String>['true'],
        explanation: 'صح.',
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

  setUp(() async {
    database = await AppDatabase.open(path: inMemoryDatabasePath);
    repository = ExamRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('saves an exam and reads it back whole', () async {
    final int examId = await repository.saveExam(buildExam());

    final Exam? loaded = await repository.loadExam(examId);

    expect(loaded, isNotNull);
    expect(loaded!.title, 'Chapter 1 practice');
    expect(loaded.subject.code, 'CS316');
    expect(loaded.language, ExamLanguage.mixed);
    expect(loaded.sources.single.fileName, 'Lecture_1.pdf');
    expect(loaded.questions, hasLength(2));

    final Question first = loaded.questions.first;
    expect(first.id, 'q_001');
    expect(first.correctOptionIds, <String>['b']);
    expect(first.options, hasLength(2));
    expect(first.hint, 'حاجة بتتغير بسلاسة.');
    expect(first.sourceEvidence!.status, EvidenceStatus.supported);
    expect(first.sourceEvidence!.references.single.page, 12);

    final Question second = loaded.questions.last;
    expect(second.type, QuestionType.tf);
    expect(second.sourceEvidence, isNull);
  });

  test('lists exams newest first with their question count', () async {
    await repository.saveExam(buildExam(title: 'First exam'));
    await repository.saveExam(buildExam(title: 'Second exam'));

    final List<ExamSummary> exams = await repository.listExams();

    expect(exams, hasLength(2));
    expect(exams.first.title, 'Second exam');
    expect(exams.first.questionCount, 2);
  });

  test('deleting an exam takes its questions and options with it', () async {
    final int examId = await repository.saveExam(buildExam());

    await repository.deleteExam(examId);

    expect(await repository.loadExam(examId), isNull);
    final List<Map<String, Object?>> questions =
        await database.db.query('questions');
    final List<Map<String, Object?>> options =
        await database.db.query('question_options');
    expect(questions, isEmpty);
    expect(options, isEmpty);
  });
}
