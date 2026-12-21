import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/stats_repository.dart';
import '../domain/stats_summary.dart';
import 'stats_state.dart';

class StatsCubit extends Cubit<StatsState> {
  StatsCubit(this._repository) : super(const StatsState.loading());

  final StatsRepository _repository;

  Future<void> load() async {
    emit(const StatsState.loading());
    try {
      final StatsSummary summary = await _repository.load();
      if (isClosed) {
        return;
      }
      emit(StatsState(status: StatsStatus.ready, summary: summary));
    } catch (_) {
      if (isClosed) {
        return;
      }
      emit(const StatsState(status: StatsStatus.failure));
    }
  }
}
