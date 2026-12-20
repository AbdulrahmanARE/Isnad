// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Isnad';

  @override
  String get homeTagline =>
      'Exams from your own material, with a source behind every answer.';

  @override
  String get homeImportExam => 'Import an exam';

  @override
  String get homeImportComingSoon => 'Import lands in the next step';

  @override
  String get importIssueInvalidJson => 'The text is not valid JSON.';

  @override
  String importIssueUnsupportedSchemaVersion(String version, String supported) {
    return 'Unsupported file version $version. This app reads version $supported.';
  }

  @override
  String get importIssueMissingExam => 'The file has no exam in it.';

  @override
  String get importIssueMissingTitle => 'The exam has no title.';

  @override
  String get importIssueMissingSubject => 'The exam has no subject.';

  @override
  String get importIssueEmptyQuestions => 'The exam has no questions.';

  @override
  String get importIssueQuestionNotObject =>
      'This question is not a valid object.';

  @override
  String importIssueFieldMissing(String field) {
    return 'The field $field is missing.';
  }

  @override
  String importIssueFieldWrongType(String field) {
    return 'The field $field has the wrong type.';
  }

  @override
  String importIssueFieldEmpty(String field) {
    return 'The field $field is empty.';
  }

  @override
  String importIssueDuplicateQuestionId(String id) {
    return 'Another question already uses the id $id.';
  }

  @override
  String importIssueDuplicateOptionId(String id) {
    return 'The option $id appears twice in this question.';
  }

  @override
  String get importIssueTooFewOptions =>
      'A question needs at least two options.';

  @override
  String get importIssueInvalidTrueFalseOptions =>
      'A true/false question needs two options with the ids true and false.';

  @override
  String get importIssueMissingCorrectAnswer => 'No correct answer is marked.';

  @override
  String importIssueCorrectAnswerNotInOptions(String id) {
    return 'The answer $id is not one of the question options.';
  }

  @override
  String get importIssueMissingExplanation =>
      'This question has no explanation.';

  @override
  String get importIssueUnsupportedAnswer =>
      'This answer is not backed by a source.';

  @override
  String importIssueUnknownSourceReference(String id) {
    return 'The source $id is not in the exam source list.';
  }

  @override
  String importIssueQuestionNumber(String number) {
    return 'Question $number';
  }
}
