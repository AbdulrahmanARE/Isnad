import 'package:equatable/equatable.dart';

import '../../domain/exam_parser.dart';

enum ImportExamStatus { idle, parsing, ready, saving, saved }

class ImportExamState extends Equatable {
  const ImportExamState.idle()
      : status = ImportExamStatus.idle,
        result = null,
        savedExamId = null,
        sourceName = null,
        title = '',
        subject = '',
        subjects = const <String>[];

  const ImportExamState.parsing({this.sourceName})
      : status = ImportExamStatus.parsing,
        result = null,
        savedExamId = null,
        title = '',
        subject = '',
        subjects = const <String>[];

  const ImportExamState.ready(
    this.result, {
    this.sourceName,
    this.title = '',
    this.subject = '',
    this.subjects = const <String>[],
  })  : status = ImportExamStatus.ready,
        savedExamId = null;

  const ImportExamState.saving(
    this.result, {
    this.sourceName,
    this.title = '',
    this.subject = '',
    this.subjects = const <String>[],
  })  : status = ImportExamStatus.saving,
        savedExamId = null;

  const ImportExamState.saved(
    this.savedExamId,
    this.result, {
    this.sourceName,
    this.title = '',
    this.subject = '',
    this.subjects = const <String>[],
  }) : status = ImportExamStatus.saved;

  final ImportExamStatus status;
  final ExamParseResult? result;
  final int? savedExamId;
  final String? sourceName;

  /// The name the exam will be saved under. It starts as the name inside the
  /// JSON and the user can change it before saving.
  final String title;

  /// The subject the exam is filed under. It is picked from the subjects the
  /// user already has, so one subject never shows up twice under two names.
  final String subject;

  /// The subject names that already exist, for the picker.
  final List<String> subjects;

  bool get isBusy =>
      status == ImportExamStatus.parsing || status == ImportExamStatus.saving;

  bool get canImport =>
      status == ImportExamStatus.ready && (result?.isImportable ?? false);

  ImportExamState copyWith({String? title, String? subject}) {
    return ImportExamState._(
      status: status,
      result: result,
      savedExamId: savedExamId,
      sourceName: sourceName,
      title: title ?? this.title,
      subject: subject ?? this.subject,
      subjects: subjects,
    );
  }

  /// Whether a subject is chosen. Saving waits for it, because subjects only
  /// come from the list the user keeps in settings.
  bool get hasSubject => subject.trim().isNotEmpty;

  /// Same state with a fresh subject list and the subject it resolves to,
  /// used when the picker loads.
  ImportExamState withSubjects(List<String> subjects, String subject) {
    return ImportExamState._(
      status: status,
      result: result,
      savedExamId: savedExamId,
      sourceName: sourceName,
      title: title,
      subject: subject,
      subjects: subjects,
    );
  }

  const ImportExamState._({
    required this.status,
    this.result,
    this.savedExamId,
    this.sourceName,
    this.title = '',
    this.subject = '',
    this.subjects = const <String>[],
  });

  @override
  List<Object?> get props =>
      [status, result, savedExamId, sourceName, title, subject, subjects];
}
