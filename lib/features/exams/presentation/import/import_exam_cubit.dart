import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../domain/exam_parser.dart';
import '../../domain/models/exam.dart';
import '../../../subjects/data/subject_repository.dart';
import '../../../subjects/domain/subject.dart';
import '../../domain/models/exam_issue.dart';
import 'import_exam_state.dart';

/// Reads exam text the user pasted or picked from a file, then saves it.
///
/// It never saves a file that has errors: the user sees every problem first.
class ImportExamCubit extends Cubit<ImportExamState> {
  ImportExamCubit(this._parser, this._repository, [this._subjects])
      : super(const ImportExamState.idle());

  final ExamParser _parser;
  final ExamRepository _repository;

  /// The user's own subject list. Without it the picker falls back to the
  /// subject names already used by imported exams.
  final SubjectRepository? _subjects;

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

    final ExamParseResult parsed = _parser.parse(decoded);
    final String parsedSubject = parsed.exam?.subject.name ?? '';
    final List<String> known = state.subjects;
    emit(
      ImportExamState.ready(
        parsed,
        sourceName: sourceName,
        title: parsed.exam?.title ?? '',
        subject: parsedSubject,
        subjects: known,
      ),
    );
    // A subject the user already has wins over the exact JSON spelling.
    for (final String name in known) {
      if (name.trim().toLowerCase() == parsedSubject.trim().toLowerCase() &&
          name != parsedSubject) {
        emit(state.copyWith(subject: name));
        break;
      }
    }
  }

  /// The user can rename the exam before it is saved; the name inside the JSON
  /// is only the starting point.
  /// Loads the subject names the user already has, for the picker.
  Future<void> loadSubjects() async {
    final SubjectRepository? subjectRepository = _subjects;
    final List<String> subjects = subjectRepository == null
        ? await _repository.listSubjectNames()
        : (await subjectRepository.list())
            .map((Subject subject) => subject.name)
            .toList(growable: false);
    if (isClosed) {
      return;
    }
    emit(state.withSubjects(subjects));
  }

  /// The subject comes from the user's own list, not from the JSON, so one
  /// subject never ends up saved under two different names.
  void setSubject(String subject) {
    if (state.result == null) {
      return;
    }
    emit(state.copyWith(subject: subject));
  }

  void setTitle(String title) {
    if (state.result == null) {
      return;
    }
    emit(state.copyWith(title: title));
  }

  Future<bool> save() async {
    final ImportExamState current = state;
    final ExamParseResult? result = current.result;
    if (result == null || !result.isImportable) {
      return false;
    }

    final Exam exam = result.exam!;
    final String title =
        current.title.trim().isEmpty ? exam.title : current.title.trim();
    final String subject = current.subject.trim().isEmpty
        ? exam.subject.name
        : current.subject.trim();
    final Exam toSave = Exam(
      title: title,
      description: exam.description,
      subject: ExamSubject(name: subject, code: exam.subject.code),
      language: exam.language,
      sources: exam.sources,
      questions: exam.questions,
    );

    emit(
      ImportExamState.saving(
        result,
        sourceName: current.sourceName,
        title: title,
      ),
    );
    final int examId = await _repository.saveExam(toSave);
    // The subject joins the user's list, so it shows up in settings and in the
    // picker from now on.
    await _subjects?.add(subject);
    emit(
      ImportExamState.saved(
        examId,
        result,
        sourceName: current.sourceName,
        title: title,
      ),
    );
    return true;
  }

  void reset() => emit(const ImportExamState.idle());
}
