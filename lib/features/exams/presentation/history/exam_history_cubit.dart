import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../data/exam_run_repository.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/exam_run.dart';
import 'exam_history_state.dart';

/// Every finished attempt of one exam, newest first.
class ExamHistoryCubit extends Cubit<ExamHistoryState> {
  ExamHistoryCubit(this._exams, this._runs, this.examId)
      : super(const ExamHistoryState.loading());

  final ExamRepository _exams;
  final ExamRunRepository _runs;
  final int examId;

  Future<void> load() async {
    emit(const ExamHistoryState.loading());
    try {
      final Exam? exam = await _exams.loadExam(examId);
      final List<ExamRun> runs = await _runs.finishedRuns(examId);
      if (isClosed) {
        return;
      }
      emit(
        ExamHistoryState(
          status: ExamHistoryStatus.ready,
          exam: exam,
          runs: runs,
        ),
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(const ExamHistoryState(status: ExamHistoryStatus.failure));
    }
  }
}
