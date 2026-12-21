import 'package:equatable/equatable.dart';

import '../../domain/models/exam.dart';
import '../../domain/models/exam_run.dart';

enum ExamHistoryStatus { loading, ready, failure }

class ExamHistoryState extends Equatable {
  const ExamHistoryState({
    required this.status,
    this.exam,
    this.runs = const <ExamRun>[],
  });

  const ExamHistoryState.loading() : this(status: ExamHistoryStatus.loading);

  final ExamHistoryStatus status;
  final Exam? exam;
  final List<ExamRun> runs;

  @override
  List<Object?> get props => <Object?>[status, exam, runs];
}
