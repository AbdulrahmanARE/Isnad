import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../data/exam_run_repository.dart';
import '../../domain/models/exam_run.dart';
import '../../domain/models/exam_summary.dart';
import 'exam_list_state.dart';

/// Feeds the home list. It reloads after an import so a new exam shows up
/// without the user having to restart the app.
class ExamListCubit extends Cubit<ExamListState> {
  ExamListCubit(this._repository, this._runs)
      : super(const ExamListState.loading());

  final ExamRepository _repository;
  final ExamRunRepository _runs;

  /// Narrows the list to one subject; null shows everything.
  void filterBySubject(String? subject) {
    emit(
      ExamListState(
        status: state.status,
        exams: state.exams,
        openRun: state.openRun,
        subject: subject,
      ),
    );
  }

  Future<void> rename(int examId, String title) async {
    await _repository.renameExam(examId, title);
    await load();
  }

  Future<void> delete(int examId) async {
    await _repository.deleteExam(examId);
    await load();
  }

  Future<void> load() async {
    emit(const ExamListState.loading());
    try {
      final List<ExamSummary> exams = await _repository.listExams();
      final ExamRun? openRun = await _runs.latestOpenRun();
      if (isClosed) {
        return;
      }
      emit(
        ExamListState(
          status: ExamListStatus.ready,
          exams: exams,
          openRun: openRun,
          // Keep the filter only while that subject still has exams.
          subject: exams.any(
            (ExamSummary exam) => exam.subjectName == state.subject,
          )
              ? state.subject
              : null,
        ),
      );
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(const ExamListState(status: ExamListStatus.failure));
    }
  }
}
