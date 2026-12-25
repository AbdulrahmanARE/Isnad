import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../domain/exam_parser.dart';
import '../../domain/models/exam.dart';
import '../../../subjects/data/subject_repository.dart';
import '../../../subjects/domain/subject.dart';
import '../../domain/models/exam_issue.dart';
import '../../../../core/json/invisible_marks.dart';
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

    // The list belongs to the user, not to the file, so a new parse keeps it.
    final List<String> known = state.subjects;

    emit(ImportExamState.parsing(sourceName: sourceName));

    final Object? decoded;
    try {
      // Copied text carries invisible direction marks, and some AI tools
      // escape brackets (`\[`) which JSON does not allow. Both are repaired
      // before decoding; the exam text inside the strings is left alone.
      decoded = jsonDecode(repairJsonText(trimmed));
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
          subjects: known,
        ),
      );
      return;
    }

    final ExamParseResult parsed = _parser.parse(decoded);
    final String parsedSubject = parsed.exam?.subject.name ?? '';
    emit(
      ImportExamState.ready(
        parsed,
        sourceName: sourceName,
        title: parsed.exam?.title ?? '',
        subject: _subjectFor(parsedSubject, known),
        subjects: known,
      ),
    );
  }

  /// The exam is filed under a subject the user already has. The name inside
  /// the JSON only decides which one when it matches; otherwise the user picks
  /// from the list, or adds the subject in settings first.
  String _subjectFor(String parsedSubject, List<String> known) {
    final String wanted = parsedSubject.trim().toLowerCase();
    for (final String name in known) {
      if (name.trim().toLowerCase() == wanted) {
        return name;
      }
    }
    return known.length == 1 ? known.single : '';
  }

  /// Loads the subjects the user keeps in settings, for the picker.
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
    // Keep the current pick only while it is still one of the user's
    // subjects; with a single subject there is nothing to choose.
    final String current = state.subject;
    final String subject = subjects.contains(current)
        ? current
        : subjects.length == 1
        ? subjects.single
        : '';
    emit(state.withSubjects(subjects, subject));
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

    // Nothing is saved under a subject the user has not picked, so the list in
    // settings stays the only place a subject can come from.
    final String subject = current.subject.trim();
    if (subject.isEmpty) {
      return false;
    }

    final Exam exam = result.exam!;
    final String title =
        current.title.trim().isEmpty ? exam.title : current.title.trim();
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
        subject: subject,
        subjects: current.subjects,
      ),
    );
    final int examId = await _repository.saveExam(toSave);
    emit(
      ImportExamState.saved(
        examId,
        result,
        sourceName: current.sourceName,
        title: title,
        subject: subject,
        subjects: current.subjects,
      ),
    );
    return true;
  }

  void reset() =>
      emit(const ImportExamState.idle().withSubjects(state.subjects, ''));
}
