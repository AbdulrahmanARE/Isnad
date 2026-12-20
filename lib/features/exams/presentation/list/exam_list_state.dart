import 'package:equatable/equatable.dart';

import '../../domain/models/exam_summary.dart';

enum ExamListStatus { loading, ready, failure }

class ExamListState extends Equatable {
  const ExamListState({
    required this.status,
    this.exams = const <ExamSummary>[],
  });

  const ExamListState.loading() : this(status: ExamListStatus.loading);

  final ExamListStatus status;
  final List<ExamSummary> exams;

  bool get isEmpty => status == ExamListStatus.ready && exams.isEmpty;

  @override
  List<Object?> get props => <Object?>[status, exams];
}
