import 'package:equatable/equatable.dart';

import '../../domain/models/exam_run.dart';
import '../../domain/models/exam_summary.dart';

enum ExamListStatus { loading, ready, failure }

class ExamListState extends Equatable {
  const ExamListState({
    required this.status,
    this.exams = const <ExamSummary>[],
    this.openRun,
  });

  const ExamListState.loading() : this(status: ExamListStatus.loading);

  final ExamListStatus status;
  final List<ExamSummary> exams;

  /// The attempt the user left unfinished, shown as a continue banner.
  final ExamRun? openRun;

  /// The exams under the subject they belong to, in the order the subjects
  /// first appear. The page reads subject by subject, like the course each
  /// exam comes from.
  List<ExamGroup> get groups {
    final List<ExamGroup> groups = <ExamGroup>[];
    for (final ExamSummary exam in exams) {
      final int at = groups.indexWhere(
        (ExamGroup group) => group.subject == exam.subjectName,
      );
      if (at == -1) {
        groups.add(
          ExamGroup(subject: exam.subjectName, exams: <ExamSummary>[exam]),
        );
      } else {
        groups[at].exams.add(exam);
      }
    }
    return groups;
  }

  bool get isEmpty => status == ExamListStatus.ready && exams.isEmpty;

  @override
  List<Object?> get props => <Object?>[status, exams, openRun];
}

/// One subject and the exams filed under it.
class ExamGroup {
  ExamGroup({required this.subject, required this.exams});

  final String subject;
  final List<ExamSummary> exams;
}
