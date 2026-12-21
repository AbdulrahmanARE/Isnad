import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../../../core/widgets/app_header.dart';
import '../../domain/models/question.dart';
import 'exam_run_cubit.dart';
import 'exam_run_state.dart';
import 'run_models.dart';

/// The end of a run: the score, the split by question type, and the two things
/// worth doing next (review the misses, or go again).
class ExamResultScreen extends StatelessWidget {
  const ExamResultScreen({super.key, this.elapsedSeconds = 0});

  /// How long the attempt ran. Zero hides the line, for an old attempt saved
  /// before the time was recorded.
  final int elapsedSeconds;

  static Route<void> route({
    required ExamRunCubit cubit,
    int elapsedSeconds = 0,
  }) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamRunCubit>.value(
        value: cubit,
        child: ExamResultScreen(elapsedSeconds: elapsedSeconds),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return BlocBuilder<ExamRunCubit, ExamRunState>(
      builder: (BuildContext context, ExamRunState state) {
        final ExamRunCubit cubit = context.read<ExamRunCubit>();
        final int firstWrong = _firstWrongIndex(state);

        return Scaffold(
              body: SafeArea(
        child: Column(
          children: <Widget>[
            AppHeader(
              title: l10n.resultTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
                    children: <Widget>[
                      Center(
                        child: Column(
                          children: <Widget>[
                            Text(
                              '${state.percent}%',
                              style: theme.textTheme.displayMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              l10n.resultPercent,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _StatCard(
                              label: l10n.resultCorrect,
                              value: '${state.correctCount}',
                              color: theme.colorScheme.primary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: l10n.resultWrong,
                              value: '${state.wrongCount}',
                              color: theme.colorScheme.error,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _StatCard(
                              label: l10n.resultUnanswered,
                              value: '${state.unansweredCount}',
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                      if (elapsedSeconds > 0) ...<Widget>[
                        const SizedBox(height: 16),
                        Center(
                          child: Text(
                            l10n.resultDuration(formatElapsed(elapsedSeconds)),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Text(l10n.resultByType, style: theme.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      _TypeAccuracy(
                        label: l10n.resultMcq,
                        correct: state.typeCorrect(QuestionType.mcq),
                        total: state.typeTotal(QuestionType.mcq),
                      ),
                      const SizedBox(height: 12),
                      _TypeAccuracy(
                        label: l10n.resultTf,
                        correct: state.typeCorrect(QuestionType.tf),
                        total: state.typeTotal(QuestionType.tf),
                      ),
                      const SizedBox(height: 28),
                      if (firstWrong >= 0)
                        OutlinedButton(
                          onPressed: () {
                            cubit.jumpTo(firstWrong);
                            Navigator.of(context).pop();
                          },
                          child: Text(l10n.resultReviewWrong),
                        ),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: () {
                          cubit.restart();
                          Navigator.of(context).pop();
                        },
                        child: Text(l10n.resultRestart),
                      ),
                    ],
                  ),
            ),
          ],
        ),
      ),
        );
      },
    );
  }

  int _firstWrongIndex(ExamRunState state) {
    for (var i = 0; i < state.total; i++) {
      if (state.isAnswered(i) && !state.isCorrect(i)) {
        return i;
      }
    }
    return -1;
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: <Widget>[
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                color: color,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeAccuracy extends StatelessWidget {
  const _TypeAccuracy({
    required this.label,
    required this.correct,
    required this.total,
  });

  final String label;
  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double value = total == 0 ? 0 : correct / total;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          children: <Widget>[
            Text(label, style: theme.textTheme.bodyMedium),
            const Spacer(),
            Text(
              '$correct/$total',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: value, minHeight: 6),
        ),
      ],
    );
  }
}
