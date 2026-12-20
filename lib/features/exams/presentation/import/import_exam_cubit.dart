import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../domain/exam_parser.dart';
import '../../domain/models/exam_issue.dart';
import 'import_exam_state.dart';

/// Reads exam text the user pasted or picked from a file, then saves it.
///
/// It never saves a file that has errors: the user sees every problem first.
class ImportExamCubit extends Cubit<ImportExamState> {
  ImportExamCubit(this._parser, this._repository)
      : super(const ImportExamState.idle());

  final ExamParser _parser;
  final ExamRepository _repository;

  void parseText(String text, {String? sourceName}) {
    final String trimmed = text.trim();
    if (trimmed.isEmpty) {
      emit(const ImportExamState.idle());
      return;
    }

    emit(ImportExamState.parsing(sourceName: sourceName));

    final Object? decoded;
    try {
      decoded = jsonDecode(trimmed);
    } on FormatException {
      emit(
        ImportExamState.ready(
          const ExamParseResult(
            issues: <ExamIssue>[
              ExamIssue(
                severity: ExamIssueSeverity.error,
                code: ExamIssueCode.invalidJson,
                path: '',
              ),
            ],
          ),
          sourceName: sourceName,
        ),
      );
      return;
    }

    emit(
      ImportExamState.ready(_parser.parse(decoded), sourceName: sourceName),
    );
  }

  Future<bool> save() async {
    final ImportExamState current = state;
    final ExamParseResult? result = current.result;
    if (result == null || !result.isImportable) {
      return false;
    }

    emit(ImportExamState.saving(result, sourceName: current.sourceName));
    final int examId = await _repository.saveExam(result.exam!);
    emit(
      ImportExamState.saved(
        examId,
        result,
        sourceName: current.sourceName,
      ),
    );
    return true;
  }

  void reset() => emit(const ImportExamState.idle());
}
