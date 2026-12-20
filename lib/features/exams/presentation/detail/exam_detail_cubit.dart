import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../domain/models/exam.dart';
import 'exam_detail_state.dart';

/// Loads one exam with all of its questions so it can be read or solved.
class ExamDetailCubit extends Cubit<ExamDetailState> {
  ExamDetailCubit(this._repository, this.examId)
      : super(const ExamDetailState.loading());

  final ExamRepository _repository;
  final int examId;

  Future<void> load() async {
    emit(const ExamDetailState.loading());
    try {
      final Exam? exam = await _repository.loadExam(examId);
      if (isClosed) {
        return;
      }
      emit(
        exam == null
            ? const ExamDetailState(status: ExamDetailStatus.notFound)
            : ExamDetailState(status: ExamDetailStatus.ready, exam: exam),
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(const ExamDetailState(status: ExamDetailStatus.failure));
    }
  }
}
