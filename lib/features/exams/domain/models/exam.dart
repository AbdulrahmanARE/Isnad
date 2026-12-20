import 'package:equatable/equatable.dart';

import '../../../../core/json/json_field_exception.dart';
import '../../../../core/json/json_reader.dart';
import 'question.dart';

enum ExamLanguage {
  english('en'),
  arabic('ar'),
  mixed('mixed');

  const ExamLanguage(this.jsonValue);

  final String jsonValue;

  static ExamLanguage fromJson(String value) {
    return switch (value) {
      'en' => ExamLanguage.english,
      'ar' => ExamLanguage.arabic,
      'mixed' => ExamLanguage.mixed,
      _ => throw JsonFieldException(
          field: 'language',
          problem: JsonFieldProblem.wrongType,
        ),
    };
  }
}

class ExamSubject extends Equatable {
  const ExamSubject({required this.name, this.code});

  final String name;
  final String? code;

  @override
  List<Object?> get props => [name, code];
}

class ExamSource extends Equatable {
  const ExamSource({required this.id, required this.fileName, this.type});

  factory ExamSource.fromJson(Map<String, dynamic> json, {String path = ''}) {
    return ExamSource(
      id: readString(json, 'id', path: path),
      fileName: readString(json, 'fileName', path: path),
      type: readOptionalString(json, 'type', path: path),
    );
  }

  final String id;
  final String fileName;
  final String? type;

  @override
  List<Object?> get props => [id, fileName, type];
}

class Exam extends Equatable {
  const Exam({
    required this.title,
    required this.subject,
    required this.language,
    required this.sources,
    required this.questions,
    this.description,
  });

  final String title;
  final String? description;
  final ExamSubject subject;
  final ExamLanguage language;
  final List<ExamSource> sources;
  final List<Question> questions;

  @override
  List<Object?> get props => [
        title,
        description,
        subject,
        language,
        sources,
        questions,
      ];
}
