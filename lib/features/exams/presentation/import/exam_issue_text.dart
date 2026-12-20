import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam_issue.dart';

/// Turns an issue code into a sentence in the user's language.
String examIssueText(AppLocalizations l10n, ExamIssue issue) {
  final String field = issue.params['field'] ?? '';
  final String id = issue.params['id'] ?? '';

  return switch (issue.code) {
    ExamIssueCode.invalidJson => l10n.importIssueInvalidJson,
    ExamIssueCode.unsupportedSchemaVersion =>
      l10n.importIssueUnsupportedSchemaVersion(
        issue.params['version'] ?? '',
        issue.params['supported'] ?? '',
      ),
    ExamIssueCode.missingExam => l10n.importIssueMissingExam,
    ExamIssueCode.missingTitle => l10n.importIssueMissingTitle,
    ExamIssueCode.missingSubject => l10n.importIssueMissingSubject,
    ExamIssueCode.emptyQuestions => l10n.importIssueEmptyQuestions,
    ExamIssueCode.questionNotObject => l10n.importIssueQuestionNotObject,
    ExamIssueCode.fieldMissing => l10n.importIssueFieldMissing(field),
    ExamIssueCode.fieldWrongType => l10n.importIssueFieldWrongType(field),
    ExamIssueCode.fieldEmpty => l10n.importIssueFieldEmpty(field),
    ExamIssueCode.duplicateQuestionId =>
      l10n.importIssueDuplicateQuestionId(id),
    ExamIssueCode.duplicateOptionId => l10n.importIssueDuplicateOptionId(id),
    ExamIssueCode.tooFewOptions => l10n.importIssueTooFewOptions,
    ExamIssueCode.invalidTrueFalseOptions =>
      l10n.importIssueInvalidTrueFalseOptions,
    ExamIssueCode.missingCorrectAnswer => l10n.importIssueMissingCorrectAnswer,
    ExamIssueCode.correctAnswerNotInOptions =>
      l10n.importIssueCorrectAnswerNotInOptions(id),
    ExamIssueCode.missingExplanation => l10n.importIssueMissingExplanation,
    ExamIssueCode.unsupportedAnswer => l10n.importIssueUnsupportedAnswer,
    ExamIssueCode.unknownSourceReference =>
      l10n.importIssueUnknownSourceReference(id),
  };
}
