import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/features/exams/domain/exam_parser.dart';
import 'package:isnad/features/exams/domain/models/exam.dart';
import 'package:isnad/features/exams/domain/models/exam_issue.dart';
import 'package:isnad/features/exams/domain/models/question.dart';

Map<String, dynamic> validExamJson() {
  return <String, dynamic>{
    'schemaVersion': '1.0',
    'exam': {
      'title': 'Chapter 1 practice',
      'description': 'A small exam',
      'subject': {'name': 'Modeling and Simulation', 'code': 'CS316'},
      'language': 'mixed',
      'sources': [
        {'id': 'source_001', 'fileName': 'Lecture_1.pdf', 'type': 'pdf'},
      ],
      'questions': [
        {
          'id': 'q_001',
          'type': 'mcq',
          'question': 'Which one is a continuous variable?',
          'options': [
            {'id': 'a', 'text': 'Number of customers'},
            {'id': 'b', 'text': 'Temperature'},
          ],
          'correctAnswer': {
            'type': 'single',
            'optionIds': ['b'],
          },
          'hint': 'حاجة بتتغير بسلاسة.',
          'explanation': 'الحرارة متغير مستمر.',
          'sourceEvidence': {
            'status': 'supported',
            'references': [
              {
                'sourceId': 'source_001',
                'fileName': 'Lecture_1.pdf',
                'page': 12,
                'chapter': 'Chapter 1',
                'quote': 'Continuous variables can take any value.',
              },
            ],
          },
        },
        {
          'id': 'T/F 1',
          'type': 'tf',
          'question': 'A dynamic model changes over time',
          'options': [
            {'id': 'true', 'text': 'True'},
            {'id': 'false', 'text': 'False'},
          ],
          'correctAnswer': {
            'type': 'single',
            'optionIds': ['true'],
          },
          'explanation': 'صح، النموذج الديناميكي بيتغير مع الزمن.',
          'sourceEvidence': null,
        },
      ],
    },
  };
}

void main() {
  const ExamParser parser = ExamParser();

  test('reads a valid exam with its questions and sources', () {
    final ExamParseResult result = parser.parse(validExamJson());

    expect(result.hasErrors, isFalse);
    expect(result.isImportable, isTrue);
    final Exam exam = result.exam!;
    expect(exam.title, 'Chapter 1 practice');
    expect(exam.subject.code, 'CS316');
    expect(exam.language, ExamLanguage.mixed);
    expect(exam.sources.single.fileName, 'Lecture_1.pdf');
    expect(exam.questions, hasLength(2));
    expect(exam.questions.first.type, QuestionType.mcq);
    expect(exam.questions.last.type, QuestionType.tf);
  });

  test('refuses a file with an unsupported schema version', () {
    final Map<String, dynamic> json = validExamJson();
    json['schemaVersion'] = '2.0';

    final ExamParseResult result = parser.parse(json);

    expect(result.hasErrors, isTrue);
    expect(result.exam, isNull);
    expect(result.errors.single.path, 'schemaVersion');
  });

  test('refuses a file with no exam object', () {
    final ExamParseResult result = parser.parse(<String, dynamic>{
      'schemaVersion': '1.0',
    });

    expect(result.hasErrors, isTrue);
    expect(result.errors.single.path, 'exam');
  });

  test('points at the question when the correct answer is not an option', () {
    final Map<String, dynamic> json = validExamJson();
    final List<dynamic> questions =
        (json['exam'] as Map<String, dynamic>)['questions'] as List<dynamic>;
    (questions.first as Map<String, dynamic>)['correctAnswer'] =
        <String, dynamic>{
      'type': 'single',
      'optionIds': ['z'],
    };

    final ExamParseResult result = parser.parse(json);

    expect(result.hasErrors, isTrue);
    final ExamIssue issue = result.errors.first;
    expect(issue.questionIndex, 0);
    expect(issue.questionId, 'q_001');
    expect(issue.path, 'exam.questions[0].correctAnswer.optionIds');
    expect(issue.code, ExamIssueCode.correctAnswerNotInOptions);
    expect(issue.params['id'], 'z');
  });

  test('refuses two questions with the same id', () {
    final Map<String, dynamic> json = validExamJson();
    final List<dynamic> questions =
        (json['exam'] as Map<String, dynamic>)['questions'] as List<dynamic>;
    (questions.last as Map<String, dynamic>)['id'] = 'q_001';

    final ExamParseResult result = parser.parse(json);

    expect(result.hasErrors, isTrue);
    expect(
      result.errors.map((ExamIssue issue) => issue.path),
      contains('exam.questions[1].id'),
    );
  });

  test('warns about a missing explanation and an unsupported answer', () {
    final Map<String, dynamic> json = validExamJson();
    final List<dynamic> questions =
        (json['exam'] as Map<String, dynamic>)['questions'] as List<dynamic>;
    final Map<String, dynamic> first = questions.first as Map<String, dynamic>;
    first.remove('explanation');
    first['sourceEvidence'] = <String, dynamic>{
      'status': 'not_found',
      'references': <dynamic>[],
    };

    final ExamParseResult result = parser.parse(json);

    expect(result.hasErrors, isFalse);
    expect(result.isImportable, isTrue);
    expect(result.warnings, hasLength(2));
    expect(
      result.warnings.map((ExamIssue issue) => issue.path),
      containsAll(<String>[
        'exam.questions[0].explanation',
        'exam.questions[0].sourceEvidence.status',
      ]),
    );
  });

  test('reads the real 245-question bank without a single error', () {
    final Object? decoded = jsonDecode(
      File('test/fixtures/cs316_bank.json').readAsStringSync(),
    );

    final ExamParseResult result = parser.parse(decoded);

    expect(result.errors, isEmpty);
    expect(result.isImportable, isTrue);
    final Exam exam = result.exam!;
    expect(exam.questions, hasLength(245));
    expect(
      exam.questions.where((Question q) => q.type == QuestionType.mcq),
      hasLength(148),
    );
    expect(
      exam.questions.where((Question q) => q.type == QuestionType.tf),
      hasLength(97),
    );
  });
}
