import 'package:equatable/equatable.dart';

import '../domain/stats_summary.dart';

enum StatsStatus { loading, ready, failure }

class StatsState extends Equatable {
  const StatsState({
    required this.status,
    this.summary = const StatsSummary.empty(),
  });

  const StatsState.loading() : this(status: StatsStatus.loading);

  final StatsStatus status;
  final StatsSummary summary;

  @override
  List<Object?> get props => <Object?>[status, summary];
}
