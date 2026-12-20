import 'package:equatable/equatable.dart';

import '../../domain/models/exam.dart';

enum ExamDetailStatus { loading, ready, notFound, failure }

class ExamDetailState extends Equatable {
  const ExamDetailState({required this.status, this.exam});

  const ExamDetailState.loading() : this(status: ExamDetailStatus.loading);

  final ExamDetailStatus status;
  final Exam? exam;

  @override
  List<Object?> get props => <Object?>[status, exam];
}
