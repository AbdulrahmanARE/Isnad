import '../../../core/json/json_field_exception.dart';
import '../../../core/json/json_reader.dart';
import 'models/exam.dart';
import 'models/exam_issue.dart';
import 'models/question.dart';
import 'models/source_evidence.dart';

/// The outcome of reading an exam file: the exam when it is usable, and every
/// problem found on the way. A file with any error never becomes an [Exam], so
/// a half-broken file cannot reach the database.
class ExamParseResult {
  const ExamParseResult({required this.issues, this.exam});

  final Exam? exam;
  final List<ExamIssue> issues;

  List<ExamIssue> get errors =>
      issues.where((ExamIssue issue) => issue.isError).toList(growable: false);

  List<ExamIssue> get warnings =>
      issues.where((ExamIssue issue) => !issue.isError).toList(growable: false);

  bool get hasErrors => issues.any((ExamIssue issue) => issue.isError);

  bool get isImportable => exam != null && !hasErrors;
}

class ExamParser {
  const ExamParser();

  static const String supportedSchemaVersion = '1.0';

  ExamParseResult parse(Object? raw) {
    final List<ExamIssue> issues = <ExamIssue>[];

    final Map<String, dynamic>? root = _asMap(raw);
    if (root == null) {
      return ExamParseResult(
        issues: <ExamIssue>[
          const ExamIssue(
            severity: ExamIssueSeverity.error,
            code: ExamIssueCode.missingExam,
            path: '',
          ),
        ],
      );
    }

    final Object? version = root['schemaVersion'];
    if (version != supportedSchemaVersion) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.unsupportedSchemaVersion,
          path: 'schemaVersion',
          params: <String, String>{
            'version': '${version ?? ''}',
            'supported': supportedSchemaVersion,
          },
        ),
      );
      return ExamParseResult(issues: issues);
    }

    final Map<String, dynamic>? examJson = _asMap(root['exam']);
    if (examJson == null) {
      issues.add(
        const ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.missingExam,
          path: 'exam',
        ),
      );
      return ExamParseResult(issues: issues);
    }

    final String title = _readTitle(examJson, issues);
    final ExamSubject? subject = _readSubject(examJson, issues);
    final ExamLanguage language = _readLanguage(examJson);
    final List<ExamSource> sources = _readSources(examJson);
    final Set<String> sourceIds =
        sources.map((ExamSource source) => source.id).toSet();

    final List<dynamic> questionsJson =
        _asList(examJson['questions']) ?? const <dynamic>[];
    if (questionsJson.isEmpty) {
      issues.add(
        const ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.emptyQuestions,
          path: 'exam.questions',
        ),
      );
    }

    final List<Question> questions = <Question>[];
    final Set<String> seenIds = <String>{};

    for (var index = 0; index < questionsJson.length; index++) {
      final String path = 'exam.questions[$index]';
      final Map<String, dynamic>? questionJson = _asMap(questionsJson[index]);
      if (questionJson == null) {
        issues.add(
          ExamIssue(
            severity: ExamIssueSeverity.error,
            code: ExamIssueCode.questionNotObject,
            path: path,
            questionIndex: index,
          ),
        );
        continue;
      }

      final Question question;
      try {
        question = Question.fromJson(questionJson, path: path);
      } on JsonFieldException catch (error) {
        issues.add(
          ExamIssue(
            severity: ExamIssueSeverity.error,
            code: _codeFor(error.problem),
            path: error.fullPath,
            params: <String, String>{'field': error.fullPath},
            questionIndex: index,
            questionId: questionJson['id'] is String
                ? questionJson['id'] as String
                : null,
          ),
        );
        continue;
      }

      _checkQuestion(
        question: question,
        index: index,
        path: path,
        sourceIds: sourceIds,
        seenIds: seenIds,
        issues: issues,
      );
      questions.add(question);
    }

    if (issues.any((ExamIssue issue) => issue.isError)) {
      return ExamParseResult(issues: issues);
    }

    return ExamParseResult(
      issues: issues,
      exam: Exam(
        title: title,
        description: _asString(examJson['description']),
        subject: subject!,
        language: language,
        sources: List<ExamSource>.unmodifiable(sources),
        questions: List<Question>.unmodifiable(questions),
      ),
    );
  }

  void _checkQuestion({
    required Question question,
    required int index,
    required String path,
    required Set<String> sourceIds,
    required Set<String> seenIds,
    required List<ExamIssue> issues,
  }) {
    final String questionId = question.id;

    if (!seenIds.add(questionId)) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.duplicateQuestionId,
          path: '$path.id',
          params: <String, String>{'id': questionId},
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }

    final Set<String> optionIds = <String>{};
    for (var optionIndex = 0;
        optionIndex < question.options.length;
        optionIndex++) {
      final String optionId = question.options[optionIndex].id;
      if (!optionIds.add(optionId)) {
        issues.add(
          ExamIssue(
            severity: ExamIssueSeverity.error,
            code: ExamIssueCode.duplicateOptionId,
            path: '$path.options[$optionIndex].id',
            params: <String, String>{'id': optionId},
            questionIndex: index,
            questionId: questionId,
          ),
        );
      }
    }

    if (question.options.length < 2) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.tooFewOptions,
          path: '$path.options',
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }

    if (question.type == QuestionType.tf &&
        !(question.options.length == 2 &&
            optionIds.containsAll(<String>['true', 'false']))) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.invalidTrueFalseOptions,
          path: '$path.options',
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }

    if (question.correctOptionIds.isEmpty) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.missingCorrectAnswer,
          path: '$path.correctAnswer.optionIds',
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }

    for (final String correctId in question.correctOptionIds) {
      if (!optionIds.contains(correctId)) {
        issues.add(
          ExamIssue(
            severity: ExamIssueSeverity.error,
            code: ExamIssueCode.correctAnswerNotInOptions,
            path: '$path.correctAnswer.optionIds',
            params: <String, String>{'id': correctId},
            questionIndex: index,
            questionId: questionId,
          ),
        );
      }
    }

    if (_isBlank(question.explanation)) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.warning,
          code: ExamIssueCode.missingExplanation,
          path: '$path.explanation',
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }

    final SourceEvidence? evidence = question.sourceEvidence;
    if (evidence == null) {
      return;
    }
    if (evidence.status == EvidenceStatus.notFound) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.warning,
          code: ExamIssueCode.unsupportedAnswer,
          path: '$path.sourceEvidence.status',
          questionIndex: index,
          questionId: questionId,
        ),
      );
    }
    for (final SourceReference reference in evidence.references) {
      if (!sourceIds.contains(reference.sourceId)) {
        issues.add(
          ExamIssue(
            severity: ExamIssueSeverity.warning,
            code: ExamIssueCode.unknownSourceReference,
            path: '$path.sourceEvidence.references',
            params: <String, String>{'id': reference.sourceId},
            questionIndex: index,
            questionId: questionId,
          ),
        );
      }
    }
  }

  String _readTitle(Map<String, dynamic> examJson, List<ExamIssue> issues) {
    try {
      return readString(examJson, 'title', path: 'exam');
    } on JsonFieldException catch (error) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.missingTitle,
          path: error.fullPath,
        ),
      );
      return '';
    }
  }

  ExamSubject? _readSubject(
    Map<String, dynamic> examJson,
    List<ExamIssue> issues,
  ) {
    final Map<String, dynamic>? subjectJson = _asMap(examJson['subject']);
    if (subjectJson == null) {
      issues.add(
        const ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.missingSubject,
          path: 'exam.subject',
        ),
      );
      return null;
    }
    try {
      return ExamSubject(
        name: readString(subjectJson, 'name', path: 'exam.subject'),
        code: readOptionalString(subjectJson, 'code', path: 'exam.subject'),
      );
    } on JsonFieldException catch (error) {
      issues.add(
        ExamIssue(
          severity: ExamIssueSeverity.error,
          code: ExamIssueCode.missingSubject,
          path: error.fullPath,
        ),
      );
      return null;
    }
  }

  ExamLanguage _readLanguage(Map<String, dynamic> examJson) {
    final String? value = _asString(examJson['language']);
    if (value == null) {
      return ExamLanguage.mixed;
    }
    try {
      return ExamLanguage.fromJson(value);
    } on JsonFieldException {
      return ExamLanguage.mixed;
    }
  }

  List<ExamSource> _readSources(Map<String, dynamic> examJson) {
    final List<dynamic> raw = _asList(examJson['sources']) ?? const <dynamic>[];
    final List<ExamSource> sources = <ExamSource>[];
    for (var index = 0; index < raw.length; index++) {
      final Map<String, dynamic>? sourceJson = _asMap(raw[index]);
      if (sourceJson == null) {
        continue;
      }
      try {
        sources.add(
          ExamSource.fromJson(sourceJson, path: 'exam.sources[$index]'),
        );
      } on JsonFieldException {
        continue;
      }
    }
    return sources;
  }

  static ExamIssueCode _codeFor(JsonFieldProblem problem) {
    return switch (problem) {
      JsonFieldProblem.missing => ExamIssueCode.fieldMissing,
      JsonFieldProblem.wrongType => ExamIssueCode.fieldWrongType,
      JsonFieldProblem.empty => ExamIssueCode.fieldEmpty,
    };
  }

  static Map<String, dynamic>? _asMap(Object? value) {
    if (value is Map<String, dynamic>) {
      return value;
    }
    if (value is Map) {
      return value.map(
        (Object? key, Object? item) => MapEntry<String, dynamic>('$key', item),
      );
    }
    return null;
  }

  static List<dynamic>? _asList(Object? value) => value is List ? value : null;

  static String? _asString(Object? value) =>
      value is String && value.trim().isNotEmpty ? value : null;

  static bool _isBlank(String? value) => value == null || value.trim().isEmpty;
}
