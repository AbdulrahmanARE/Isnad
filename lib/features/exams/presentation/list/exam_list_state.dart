import 'package:equatable/equatable.dart';

import '../../domain/models/exam_run.dart';
import '../../domain/models/exam_summary.dart';

enum ExamListStatus { loading, ready, failure }

class ExamListState extends Equatable {
  const ExamListState({
    required this.status,
    this.exams = const <ExamSummary>[],
    this.openRun,
    this.subject,
  });

  const ExamListState.loading() : this(status: ExamListStatus.loading);

  final ExamListStatus status;
  final List<ExamSummary> exams;

  /// The attempt the user left unfinished, shown as a continue banner.
  final ExamRun? openRun;

  /// The subject the list is filtered by; null means every subject.
  final String? subject;

  /// Every subject that has at least one exam, in the order they appear.
  List<String> get subjects {
    final List<String> names = <String>[];
    for (final ExamSummary exam in exams) {
      if (!names.contains(exam.subjectName)) {
        names.add(exam.subjectName);
      }
    }
    return names;
  }

  List<ExamSummary> get visibleExams {
    final String? current = subject;
    if (current == null) {
      return exams;
    }
    return exams
        .where((ExamSummary exam) => exam.subjectName == current)
        .toList(growable: false);
  }

  bool get isEmpty => status == ExamListStatus.ready && exams.isEmpty;

  @override
  List<Object?> get props => <Object?>[status, exams, openRun, subject];
}
