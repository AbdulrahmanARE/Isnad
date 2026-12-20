import 'package:equatable/equatable.dart';

import '../../domain/exam_parser.dart';

enum ImportExamStatus { idle, parsing, ready, saving, saved }

class ImportExamState extends Equatable {
  const ImportExamState.idle()
      : status = ImportExamStatus.idle,
        result = null,
        savedExamId = null,
        sourceName = null;

  const ImportExamState.parsing({this.sourceName})
      : status = ImportExamStatus.parsing,
        result = null,
        savedExamId = null;

  const ImportExamState.ready(this.result, {this.sourceName})
      : status = ImportExamStatus.ready,
        savedExamId = null;

  const ImportExamState.saving(this.result, {this.sourceName})
      : status = ImportExamStatus.saving,
        savedExamId = null;

  const ImportExamState.saved(this.savedExamId, this.result, {this.sourceName})
      : status = ImportExamStatus.saved;

  final ImportExamStatus status;
  final ExamParseResult? result;
  final int? savedExamId;
  final String? sourceName;

  bool get isBusy =>
      status == ImportExamStatus.parsing || status == ImportExamStatus.saving;

  bool get canImport =>
      status == ImportExamStatus.ready && (result?.isImportable ?? false);

  @override
  List<Object?> get props => [status, result, savedExamId, sourceName];
}
