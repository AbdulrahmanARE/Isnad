import 'package:equatable/equatable.dart';

enum ExamIssueSeverity { error, warning }

/// Everything that can go wrong in an imported file, as a code rather than a
/// sentence, so the screen can show it in the user's language.
enum ExamIssueCode {
  invalidJson,
  unsupportedSchemaVersion,
  missingExam,
  missingTitle,
  missingSubject,
  emptyQuestions,
  questionNotObject,
  fieldMissing,
  fieldWrongType,
  fieldEmpty,
  duplicateQuestionId,
  duplicateOptionId,
  tooFewOptions,
  invalidTrueFalseOptions,
  missingCorrectAnswer,
  correctAnswerNotInOptions,
  missingExplanation,
  unsupportedAnswer,
  unknownSourceReference,
}

/// One thing wrong (or worth flagging) in an imported exam file.
class ExamIssue extends Equatable {
  const ExamIssue({
    required this.severity,
    required this.code,
    required this.path,
    this.params = const <String, String>{},
    this.questionId,
    this.questionIndex,
  });

  final ExamIssueSeverity severity;
  final ExamIssueCode code;
  final String path;
  final Map<String, String> params;
  final String? questionId;
  final int? questionIndex;

  bool get isError => severity == ExamIssueSeverity.error;

  @override
  List<Object?> get props => [
        severity,
        code,
        path,
        params.entries
            .map((MapEntry<String, String> e) => '${e.key}=${e.value}')
            .join('|'),
        questionId,
        questionIndex,
      ];
}
