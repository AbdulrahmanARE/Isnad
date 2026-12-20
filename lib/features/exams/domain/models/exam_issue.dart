import 'package:equatable/equatable.dart';

enum ExamIssueSeverity { error, warning }

/// One thing wrong (or worth flagging) in an imported exam file.
///
/// [path] points at the exact place, for example
/// `exam.questions[3].correctAnswer.optionIds`.
class ExamIssue extends Equatable {
  const ExamIssue({
    required this.severity,
    required this.path,
    required this.message,
    this.questionId,
    this.questionIndex,
  });

  const ExamIssue.error({
    required String path,
    required String message,
    String? questionId,
    int? questionIndex,
  }) : this(
          severity: ExamIssueSeverity.error,
          path: path,
          message: message,
          questionId: questionId,
          questionIndex: questionIndex,
        );

  const ExamIssue.warning({
    required String path,
    required String message,
    String? questionId,
    int? questionIndex,
  }) : this(
          severity: ExamIssueSeverity.warning,
          path: path,
          message: message,
          questionId: questionId,
          questionIndex: questionIndex,
        );

  final ExamIssueSeverity severity;
  final String path;
  final String message;
  final String? questionId;
  final int? questionIndex;

  bool get isError => severity == ExamIssueSeverity.error;

  @override
  List<Object?> get props => [severity, path, message, questionId, questionIndex];
}
