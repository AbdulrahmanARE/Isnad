import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/exam_repository.dart';
import '../../domain/models/exam_summary.dart';
import 'exam_list_state.dart';

/// Feeds the home list. It reloads after an import so a new exam shows up
/// without the user having to restart the app.
class ExamListCubit extends Cubit<ExamListState> {
  ExamListCubit(this._repository) : super(const ExamListState.loading());

  final ExamRepository _repository;

  Future<void> load() async {
    emit(const ExamListState.loading());
    try {
      final List<ExamSummary> exams = await _repository.listExams();
      if (isClosed) {
        return;
      }
      emit(ExamListState(status: ExamListStatus.ready, exams: exams));
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(const ExamListState(status: ExamListStatus.failure));
    }
  }
}
