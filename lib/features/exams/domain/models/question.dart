import 'package:equatable/equatable.dart';

import '../../../../core/json/json_field_exception.dart';
import '../../../../core/json/json_reader.dart';
import 'question_option.dart';
import 'source_evidence.dart';

enum QuestionType {
  mcq('mcq'),
  tf('tf');

  const QuestionType(this.jsonValue);

  final String jsonValue;

  static QuestionType fromJson(String value) {
    return switch (value) {
      'mcq' => QuestionType.mcq,
      'tf' => QuestionType.tf,
      _ => throw JsonFieldException(
          field: 'type',
          problem: JsonFieldProblem.wrongType,
        ),
    };
  }
}

class Question extends Equatable {
  const Question({
    required this.id,
    required this.type,
    required this.text,
    required this.options,
    required this.correctOptionIds,
    this.hint,
    this.explanation,
    this.difficulty,
    this.topic,
    this.chapter,
    this.sourceEvidence,
  });

  factory Question.fromJson(Map<String, dynamic> json, {String path = ''}) {
    final List<dynamic> rawOptions = readList(json, 'options', path: path);
    final Map<String, dynamic> answer = readMap(
      json,
      'correctAnswer',
      path: path,
    );
    final List<dynamic> rawOptionIds = readList(
      answer,
      'optionIds',
      path: _child(path, 'correctAnswer'),
    );
    final Map<String, dynamic>? rawEvidence = readOptionalMap(
      json,
      'sourceEvidence',
      path: path,
    );

    return Question(
      id: readString(json, 'id', path: path),
      type: QuestionType.fromJson(readString(json, 'type', path: path)),
      text: readString(json, 'question', path: path),
      options: _parseOptions(rawOptions, path),
      correctOptionIds: List<String>.unmodifiable(
        rawOptionIds.map((dynamic value) {
          if (value is! String || value.trim().isEmpty) {
            throw FormatException(
              '${_child(path, 'correctAnswer')}.optionIds must contain '
              'non-empty strings',
            );
          }
          return value;
        }),
      ),
      hint: readOptionalString(json, 'hint', path: path),
      explanation: readOptionalString(json, 'explanation', path: path),
      difficulty: readOptionalString(json, 'difficulty', path: path),
      topic: readOptionalString(json, 'topic', path: path),
      chapter: readOptionalString(json, 'chapter', path: path),
      sourceEvidence: rawEvidence == null
          ? null
          : SourceEvidence.fromJson(
              rawEvidence,
              path: _child(path, 'sourceEvidence'),
            ),
    );
  }

  final String id;
  final QuestionType type;
  final String text;
  final List<QuestionOption> options;
  final List<String> correctOptionIds;
  final String? hint;
  final String? explanation;
  final String? difficulty;
  final String? topic;
  final String? chapter;
  final SourceEvidence? sourceEvidence;

  bool get hasEvidence => sourceEvidence != null;

  @override
  List<Object?> get props => [
        id,
        type,
        text,
        options,
        correctOptionIds,
        hint,
        explanation,
        difficulty,
        topic,
        chapter,
        sourceEvidence,
      ];
}

String _child(String path, String key) => path.isEmpty ? key : '$path.$key';

List<QuestionOption> _parseOptions(List<dynamic> raw, String path) {
  final List<QuestionOption> parsed = <QuestionOption>[];
  for (var index = 0; index < raw.length; index++) {
    parsed.add(
      QuestionOption.fromJson(
        raw[index] as Map<String, dynamic>,
        path: '${_child(path, 'options')}[$index]',
      ),
    );
  }
  return List<QuestionOption>.unmodifiable(parsed);
}
