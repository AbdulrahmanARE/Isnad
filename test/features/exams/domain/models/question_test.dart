import 'package:flutter_test/flutter_test.dart';
import 'package:isnad/core/json/json_field_exception.dart';
import 'package:isnad/features/exams/domain/models/question.dart';
import 'package:isnad/features/exams/domain/models/source_evidence.dart';

void main() {
  group('Question.fromJson', () {
    test('reads a multiple choice question with its evidence', () {
      final Question question = Question.fromJson(<String, dynamic>{
        'id': 'q_001',
        'type': 'mcq',
        'question': 'Which of the following is a continuous variable?',
        'options': <Map<String, String>>[
          {'id': 'a', 'text': 'Number of customers'},
          {'id': 'b', 'text': 'Temperature'},
          {'id': 'c', 'text': 'Number of cars'},
          {'id': 'd', 'text': 'Number of students'},
        ],
        'correctAnswer': {
          'type': 'single',
          'optionIds': ['b'],
        },
        'hint': 'فكر في قيمة بتتغير بشكل سلس.',
        'explanation': 'درجة الحرارة متغير مستمر.',
        'difficulty': 'easy',
        'topic': 'Continuous Variables',
        'chapter': 'Chapter 1',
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
          'notes': null,
          'conflicts': <dynamic>[],
        },
      });

      expect(question.id, 'q_001');
      expect(question.type, QuestionType.mcq);
      expect(question.options, hasLength(4));
      expect(question.options[1].text, 'Temperature');
      expect(question.correctOptionIds, ['b']);
      expect(question.hasEvidence, isTrue);
      expect(question.sourceEvidence!.status, EvidenceStatus.supported);
      expect(question.sourceEvidence!.references.single.page, 12);
    });

    test('reads a true or false question without evidence', () {
      final Question question = Question.fromJson(<String, dynamic>{
        'id': 'T/F 1',
        'type': 'tf',
        'question': 'A dynamic model describes how a system changes over time',
        'options': <Map<String, String>>[
          {'id': 'true', 'text': 'True'},
          {'id': 'false', 'text': 'False'},
        ],
        'correctAnswer': {
          'type': 'single',
          'optionIds': ['true'],
        },
        'sourceEvidence': null,
      });

      expect(question.type, QuestionType.tf);
      expect(question.correctOptionIds, ['true']);
      expect(question.hasEvidence, isFalse);
      expect(question.hint, isNull);
    });

    test('names the field when a required part is missing', () {
      expect(
        () => Question.fromJson(<String, dynamic>{
          'type': 'mcq',
          'question': 'Missing an id',
          'options': <dynamic>[],
          'correctAnswer': {
            'type': 'single',
            'optionIds': ['a'],
          },
        }),
        throwsA(
          isA<JsonFieldException>()
              .having((JsonFieldException e) => e.fullPath, 'field', 'id')
              .having(
                (JsonFieldException e) => e.problem,
                'problem',
                JsonFieldProblem.missing,
              ),
        ),
      );
    });

    test('rejects an unknown question type', () {
      expect(
        () => Question.fromJson(<String, dynamic>{
          'id': 'q_001',
          'type': 'essay',
          'question': 'Not supported yet',
          'options': <dynamic>[],
          'correctAnswer': {
            'type': 'single',
            'optionIds': ['a'],
          },
        }),
        throwsA(isA<JsonFieldException>()),
      );
    });

    test('points at the failing option when its id is missing', () {
      expect(
        () => Question.fromJson(<String, dynamic>{
          'id': 'q_001',
          'type': 'mcq',
          'question': 'Options carry the problem',
          'options': <dynamic>[
            {'id': 'a', 'text': 'first'},
            {'text': 'no id here'},
          ],
          'correctAnswer': {
            'type': 'single',
            'optionIds': ['a'],
          },
        }),
        throwsA(
          isA<JsonFieldException>().having(
            (JsonFieldException error) => error.fullPath,
            'field',
            'options[1].id',
          ),
        ),
      );
    });
  });
}
