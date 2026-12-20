import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/question.dart';
import '../../domain/models/question_option.dart';
import 'exam_result_screen.dart';
import 'exam_run_cubit.dart';
import 'exam_run_state.dart';
import 'run_models.dart';

/// Solving one exam: one question at a time, instant feedback, a hint when the
/// question has one, and a grid to jump around.
class ExamRunScreen extends StatelessWidget {
  const ExamRunScreen({super.key});

  static Route<void> route({
    required Exam exam,
    required RunConfig config,
  }) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamRunCubit>(
        create: (BuildContext context) => ExamRunCubit(exam, config),
        child: const ExamRunScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<ExamRunCubit, ExamRunState>(
      builder: (BuildContext context, ExamRunState state) {
        final ExamRunCubit cubit = context.read<ExamRunCubit>();
        final RunQuestion current = state.current;
        final bool answered = state.currentAnswered;

        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.exam.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: <Widget>[
              IconButton(
                tooltip: l10n.runGrid,
                onPressed: () => _openGrid(context, state),
                icon: const Icon(Icons.grid_view_outlined),
              ),
              IconButton(
                tooltip: l10n.runFinish,
                onPressed: () => _finish(context, state),
                icon: const Icon(Icons.flag_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: <Widget>[
                _ProgressHeader(state: state),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    children: <Widget>[
                      _QuestionCard(
                        question: current.question,
                        options: current.options,
                        selected: state.currentSelection,
                        answered: answered,
                        onSelect: cubit.select,
                      ),
                    ],
                  ),
                ),
                _BottomBar(
                  state: state,
                  cubit: cubit,
                  onFinish: () => _finish(context, state),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _openGrid(BuildContext context, ExamRunState state) async {
    final ExamRunCubit cubit = context.read<ExamRunCubit>();
    final int? target = await showModalBottomSheet<int>(
      context: context,
      builder: (BuildContext sheetContext) => _QuestionGrid(state: state),
    );
    if (target != null) {
      cubit.jumpTo(target);
    }
  }

  void _finish(BuildContext context, ExamRunState state) {
    Navigator.of(context).push(
      ExamResultScreen.route(cubit: context.read<ExamRunCubit>()),
    );
  }
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({required this.state});

  final ExamRunState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final double progress =
        state.total == 0 ? 0 : state.answeredCount / state.total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.runQuestionOf(state.index + 1, state.total),
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                l10n.runAnswered(state.answeredCount, state.total),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(value: progress, minHeight: 6),
          ),
        ],
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.question,
    required this.options,
    required this.selected,
    required this.answered,
    required this.onSelect,
  });

  final Question question;
  final List<QuestionOption> options;
  final Set<String> selected;
  final bool answered;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                _Badge(
                  text: question.type == QuestionType.mcq ? 'MCQ' : 'T/F',
                ),
                if (question.topic != null) ...<Widget>[
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      question.topic!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(question.text, style: theme.textTheme.titleMedium),
            if (question.hint != null && question.hint!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              _HintBox(text: question.hint!),
            ],
            const SizedBox(height: 16),
            for (final QuestionOption option in options)
              _OptionTile(
                option: option,
                isCorrect: question.correctOptionIds.contains(option.id),
                isSelected: selected.contains(option.id),
                answered: answered,
                onTap: () => onSelect(option.id),
              ),
            if (answered &&
                question.explanation != null &&
                question.explanation!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                l10n.runExplanation,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(height: 4),
              Text(question.explanation!, style: theme.textTheme.bodyMedium),
            ],
          ],
        ),
      ),
    );
  }
}

class _HintBox extends StatefulWidget {
  const _HintBox({required this.text});

  final String text;

  @override
  State<_HintBox> createState() => _HintBoxState();
}

class _HintBoxState extends State<_HintBox> {
  bool _shown = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        TextButton.icon(
          onPressed: () => setState(() => _shown = !_shown),
          icon: Icon(
            _shown ? Icons.lightbulb : Icons.lightbulb_outline,
            size: 18,
          ),
          label: Text(_shown ? l10n.runHintHide : l10n.runHintShow),
        ),
        if (_shown)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.secondaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              widget.text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
      ],
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.option,
    required this.isCorrect,
    required this.isSelected,
    required this.answered,
    required this.onTap,
  });

  final QuestionOption option;
  final bool isCorrect;
  final bool isSelected;
  final bool answered;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    Color? border;
    Color? background;
    IconData icon = Icons.circle_outlined;
    Color iconColor = theme.colorScheme.outlineVariant;

    if (answered) {
      if (isCorrect) {
        border = theme.colorScheme.primary;
        background = theme.colorScheme.primaryContainer;
        icon = Icons.check_circle;
        iconColor = theme.colorScheme.primary;
      } else if (isSelected) {
        border = theme.colorScheme.error;
        background = theme.colorScheme.errorContainer;
        icon = Icons.cancel;
        iconColor = theme.colorScheme.error;
      }
    } else if (isSelected) {
      border = theme.colorScheme.primary;
      icon = Icons.radio_button_checked;
      iconColor = theme.colorScheme.primary;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: answered ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(
              color: border ?? theme.colorScheme.outlineVariant,
            ),
            borderRadius: BorderRadius.circular(12),
            color: background,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 10),
              Expanded(child: Text(option.text)),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSecondaryContainer,
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.state,
    required this.cubit,
    required this.onFinish,
  });

  final ExamRunState state;
  final ExamRunCubit cubit;
  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final bool isLast = state.index + 1 >= state.total;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        children: <Widget>[
          Expanded(
            child: OutlinedButton(
              onPressed: state.index == 0 ? null : cubit.previous,
              child: Text(l10n.runPrevious),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            // On the last question the next step is the result, not another
            // question, so the button becomes the finish button.
            child: isLast
                ? FilledButton.icon(
                    onPressed: onFinish,
                    icon: const Icon(Icons.flag_outlined, size: 18),
                    label: Text(l10n.runFinish),
                  )
                : FilledButton(
                    onPressed: cubit.next,
                    child: Text(l10n.runNext),
                  ),
          ),
        ],
      ),
    );
  }
}

class _QuestionGrid extends StatelessWidget {
  const _QuestionGrid({required this.state});

  final ExamRunState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(l10n.runGrid, style: theme.textTheme.titleSmall),
            const SizedBox(height: 12),
            Flexible(
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    for (var i = 0; i < state.total; i++)
                      _GridCell(
                        number: i + 1,
                        isCurrent: i == state.index,
                        answered: state.isAnswered(i),
                        correct: state.isAnswered(i) && state.isCorrect(i),
                        onTap: () => Navigator.of(context).pop(i),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GridCell extends StatelessWidget {
  const _GridCell({
    required this.number,
    required this.isCurrent,
    required this.answered,
    required this.correct,
    required this.onTap,
  });

  final int number;
  final bool isCurrent;
  final bool answered;
  final bool correct;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    Color background = theme.colorScheme.surfaceContainerHighest;
    Color foreground = theme.colorScheme.onSurfaceVariant;
    if (answered) {
      background = correct
          ? theme.colorScheme.primaryContainer
          : theme.colorScheme.errorContainer;
      foreground = correct
          ? theme.colorScheme.onPrimaryContainer
          : theme.colorScheme.onErrorContainer;
    }
    if (isCurrent) {
      background = theme.colorScheme.primary;
      foreground = theme.colorScheme.onPrimary;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          '$number',
          style: theme.textTheme.labelLarge?.copyWith(color: foreground),
        ),
      ),
    );
  }
}
