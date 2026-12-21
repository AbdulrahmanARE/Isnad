import 'package:equatable/equatable.dart';

import '../../domain/exam_parser.dart';

enum ImportExamStatus { idle, parsing, ready, saving, saved }

class ImportExamState extends Equatable {
  const ImportExamState.idle()
      : status = ImportExamStatus.idle,
        result = null,
        savedExamId = null,
        sourceName = null,
        title = '';

  const ImportExamState.parsing({this.sourceName})
      : status = ImportExamStatus.parsing,
        result = null,
        savedExamId = null,
        title = '';

  const ImportExamState.ready(this.result, {this.sourceName, this.title = ''})
      : status = ImportExamStatus.ready,
        savedExamId = null;

  const ImportExamState.saving(this.result, {this.sourceName, this.title = ''})
      : status = ImportExamStatus.saving,
        savedExamId = null;

  const ImportExamState.saved(
    this.savedExamId,
    this.result, {
    this.sourceName,
    this.title = '',
  }) : status = ImportExamStatus.saved;

  final ImportExamStatus status;
  final ExamParseResult? result;
  final int? savedExamId;
  final String? sourceName;

  /// The name the exam will be saved under. It starts as the name inside the
  /// JSON and the user can change it before saving.
  final String title;

  bool get isBusy =>
      status == ImportExamStatus.parsing || status == ImportExamStatus.saving;

  bool get canImport =>
      status == ImportExamStatus.ready && (result?.isImportable ?? false);

  ImportExamState copyWith({String? title}) {
    return ImportExamState._(
      status: status,
      result: result,
      savedExamId: savedExamId,
      sourceName: sourceName,
      title: title ?? this.title,
    );
  }

  const ImportExamState._({
    required this.status,
    this.result,
    this.savedExamId,
    this.sourceName,
    this.title = '',
  });

  @override
  List<Object?> get props => [status, result, savedExamId, sourceName, title];
}
