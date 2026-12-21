import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/exam_run.dart';
import '../run/exam_result_screen.dart';
import '../run/exam_run_cubit.dart';
import '../run/run_models.dart';
import 'exam_history_cubit.dart';
import 'exam_history_state.dart';

/// Every finished attempt of one exam. Tapping one opens its result, so the
/// mistakes of an old attempt can still be reviewed.
class ExamHistoryScreen extends StatelessWidget {
  const ExamHistoryScreen({super.key});

  static Route<void> route({required int examId}) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamHistoryCubit>(
        create: (BuildContext context) =>
            getIt<ExamHistoryCubit>(param1: examId)..load(),
        child: const ExamHistoryScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppHeader(
              title: l10n.historyTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<ExamHistoryCubit, ExamHistoryState>(
                builder: (BuildContext context, ExamHistoryState state) {
                  final ExamHistoryCubit cubit = context.read<ExamHistoryCubit>();

                  return switch (state.status) {
                    ExamHistoryStatus.loading =>
                      const Center(child: CircularProgressIndicator()),
                    ExamHistoryStatus.failure => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(l10n.examListError),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: cubit.load,
                              child: Text(l10n.examListRetry),
                            ),
                          ],
                        ),
                      ),
                    ExamHistoryStatus.ready => RefreshIndicator(
                        onRefresh: cubit.load,
                        child: state.runs.isEmpty
                            ? ListView(
                                padding: const EdgeInsets.all(24),
                                children: <Widget>[
                                  const SizedBox(height: 80),
                                  Center(
                                    child: Text(
                                      l10n.historyEmpty,
                                      textAlign: TextAlign.center,
                                    ),
                                  ),
                                ],
                              )
                            : ListView.separated(
                                padding: const EdgeInsets.all(16),
                                itemCount: state.runs.length,
                                separatorBuilder: (BuildContext context, int index) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (BuildContext context, int index) {
                                  return _RunTile(
                                    run: state.runs[index],
                                    exam: state.exam,
                                  );
                                },
                              ),
                      ),
                  };
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RunTile extends StatelessWidget {
  const _RunTile({required this.run, required this.exam});

  final ExamRun run;
  final Exam? exam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final DateTime? finishedAt = run.finishedAt;

    return Card(
      child: ListTile(
        onTap: exam == null ? null : () => _openResult(context, exam!),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Text(
            '${run.scorePercent ?? 0}%',
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        title: Text(
          l10n.historyScoreLine(run.correctCount ?? 0, run.total),
          style: theme.textTheme.titleSmall,
        ),
        subtitle: finishedAt == null
            ? null
            : Text(
                run.elapsedSeconds > 0
                    ? '${_formatDate(finishedAt)} · '
                        '${formatElapsed(run.elapsedSeconds)}'
                    : _formatDate(finishedAt),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
        trailing: const Icon(Icons.chevron_right),
      ),
    );
  }

  void _openResult(BuildContext context, Exam exam) {
    final ExamRunCubit cubit = ExamRunCubit.restore(
      exam,
      run.config,
      questionIds: run.questionIds,
      answers: run.answers,
      index: 0,
    );
    Navigator.of(context).push(
      ExamResultScreen.route(
        cubit: cubit,
        elapsedSeconds: run.elapsedSeconds,
      ),
    );
  }

  String _formatDate(DateTime date) {
    String two(int value) => value.toString().padLeft(2, '0');
    return '${date.year}/${two(date.month)}/${two(date.day)} '
        '${two(date.hour)}:${two(date.minute)}';
  }
}
