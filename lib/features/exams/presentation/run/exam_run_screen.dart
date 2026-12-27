import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../data/exam_repository.dart';
import '../../data/exam_run_repository.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/exam_run.dart';
import '../../domain/models/question.dart';
import '../../domain/models/question_option.dart';
import 'exam_result_screen.dart';
import 'exam_run_cubit.dart';
import 'exam_run_state.dart';
import 'run_models.dart';

/// Solving one exam: one question at a time, instant feedback, a hint when the
/// question has one, and a grid to jump around. Every answer is saved, so the
/// run can be picked up later from the home screen.
class ExamRunScreen extends StatefulWidget {
  const ExamRunScreen({
    super.key,
    this.examId,
    this.runId,
    this.initialElapsedSeconds = 0,
  });

  /// The time this attempt already ran, so a resumed run shows the whole time
  /// rather than starting from zero.
  final int initialElapsedSeconds;

  /// Tests switch the running clock off: a timer that fires every second never
  /// lets pumpAndSettle settle.
  static bool clockRuns = true;

  /// The exam this run belongs to; null only in tests that do not save.
  final int? examId;

  /// Set when this run already has a saved row; a new run gets one on the
  /// first answer.
  final int? runId;

  static Route<void> route({
    required Exam exam,
    required RunConfig config,
    required int examId,
  }) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamRunCubit>(
        create: (BuildContext context) => ExamRunCubit(exam, config),
        child: ExamRunScreen(examId: examId),
      ),
    );
  }

  /// Continues the attempt that is still open for this exam.
  static Route<void> resumeRoute({required int examId}) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => _ResumeLoader(examId: examId),
    );
  }

  @override
  State<ExamRunScreen> createState() => _ExamRunScreenState();
}

class _ExamRunScreenState extends State<ExamRunScreen> {
  int? _runId;

  /// A running clock for the user to see. It changes nothing: the exam has no
  /// time limit, and the saved time is what the attempt actually took.
  Timer? _ticker;
  late int _seconds;

  /// Saves run one after another. Two writes racing each other would each add
  /// only the seconds since the last one, and the time between them would be
  /// lost.
  Future<void> _queue = Future<void>.value();

  /// How long a correct answer stays on screen before the run moves on: long
  /// enough to see the mark, short enough not to feel like waiting.
  static const Duration _autoAdvanceDelay = Duration(milliseconds: 900);

  /// The pending move to the next question. Cancelled whenever another answer
  /// lands, the screen closes, or the user moves on by hand.
  Timer? _autoAdvance;

  /// When this sitting started, and how long the attempt took before it. The
  /// two together are the attempt's time, worked out here so the number on
  /// screen and the number saved can never disagree.
  final DateTime _openedAt = DateTime.now();
  late final DateTime _sessionStart = _openedAt;
  late final int _carried = widget.initialElapsedSeconds;

  int get _elapsedNow => elapsedSoFar(
    carriedSeconds: _carried,
    sessionStart: _sessionStart,
    now: DateTime.now(),
  );

  @override
  void initState() {
    super.initState();
    _runId = widget.runId;
    _seconds = widget.initialElapsedSeconds;
    if (ExamRunScreen.clockRuns) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (Timer _) {
        if (mounted) {
          setState(() => _seconds = _elapsedNow);
        }
      });
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _autoAdvance?.cancel();
    super.dispose();
  }

  /// Moves to the next question by itself after a correct answer, when the run
  /// was set up that way. A wrong or unanswered question never moves, and the
  /// last question always waits for the finish button.
  void _scheduleAutoAdvance(ExamRunState state) {
    _autoAdvance?.cancel();
    _autoAdvance = null;
    if (!state.config.autoAdvanceOnCorrect ||
        !state.currentAnswered ||
        !state.isCorrect(state.index) ||
        state.index + 1 >= state.total) {
      return;
    }
    final int from = state.index;
    _autoAdvance = Timer(_autoAdvanceDelay, () {
      if (!mounted) {
        return;
      }
      final ExamRunCubit cubit = context.read<ExamRunCubit>();
      // The user may have moved on by hand in the meantime, so this only moves
      // when the run is still on the question that was answered.
      if (cubit.state.index == from) {
        cubit.next();
      }
    });
  }

  Future<void> _save(ExamRunState state) {
    final Future<void> next = _queue.then<void>(
      (void _) => _saveNow(state),
      onError: (Object _) {},
    );
    _queue = next;
    return next;
  }

  Future<void> _saveNow(ExamRunState state) async {
    final int? examId = widget.examId;
    if (examId == null) {
      return;
    }
    final ExamRunRepository repository = getIt<ExamRunRepository>();
    _runId ??= await repository.startRun(
      ExamRun(
        examId: examId,
        config: state.config,
        questionIds: state.questions
            .map((RunQuestion question) => question.question.id)
            .toList(growable: false),
        answers: state.answers,
        currentIndex: state.index,
        total: state.total,
      ),
      startedAt: _openedAt,
    );
    await repository.saveProgress(
      runId: _runId!,
      answers: state.answers,
      currentIndex: state.index,
      elapsedSeconds: _elapsedNow,
    );
  }

  Future<void> _finish(ExamRunState state) async {
    var elapsedSeconds = 0;
    if (widget.examId != null) {
      if (_runId == null) {
        await _save(state);
      }
      // The last answer's save must land before the score is written, or the
      // attempt keeps the time it had a moment ago.
      await _queue;
      if (_runId != null) {
        final ExamRunRepository repository = getIt<ExamRunRepository>();
        elapsedSeconds = _elapsedNow;
        await repository.finishRun(
          runId: _runId!,
          scorePercent: state.percent,
          correctCount: state.correctCount,
          elapsedSeconds: elapsedSeconds,
        );
      }
    }
    if (!mounted) {
      return;
    }
    await Navigator.of(context).push(
      ExamResultScreen.route(
        cubit: context.read<ExamRunCubit>(),
        elapsedSeconds: elapsedSeconds,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocListener<ExamRunCubit, ExamRunState>(
      listenWhen: (ExamRunState previous, ExamRunState current) =>
          previous.answers != current.answers,
      listener: (BuildContext context, ExamRunState state) =>
          _scheduleAutoAdvance(state),
      child: BlocListener<ExamRunCubit, ExamRunState>(
        listenWhen: (ExamRunState previous, ExamRunState current) =>
            previous.answers != current.answers ||
            previous.index != current.index,
        listener: (BuildContext context, ExamRunState state) => _save(state),
        child: BlocBuilder<ExamRunCubit, ExamRunState>(
          builder: (BuildContext context, ExamRunState state) {
            final ExamRunCubit cubit = context.read<ExamRunCubit>();
            final RunQuestion current = state.current;
            final bool answered = state.currentAnswered;

            return Scaffold(
              body: SafeArea(
                child: Column(
                  children: <Widget>[
                    AppHeader(
                      title: state.exam.title,
                      onBack: () => Navigator.of(context).maybePop(),
                      trailing: IconButton(
                        tooltip: l10n.runFinish,
                        visualDensity: VisualDensity.compact,
                        onPressed: () => _finish(state),
                        icon: const Icon(Icons.flag_outlined, size: 20),
                      ),
                    ),
                    _ProgressHeader(
                      state: state,
                      seconds: _seconds,
                      onGrid: () => _openGrid(context, state),
                    ),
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
                      onFinish: () => _finish(state),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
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
}

/// Loads the exam and its open attempt, then hands over to the run screen.
class _ResumeLoader extends StatefulWidget {
  const _ResumeLoader({required this.examId});

  final int examId;

  @override
  State<_ResumeLoader> createState() => _ResumeLoaderState();
}

class _ResumeLoaderState extends State<_ResumeLoader> {
  late final Future<_ResumeData?> _data = _load();

  Future<_ResumeData?> _load() async {
    final Exam? exam = await getIt<ExamRepository>().loadExam(widget.examId);
    if (exam == null) {
      return null;
    }
    final ExamRunRepository repository = getIt<ExamRunRepository>();
    final ExamRun? open = await repository.openRun(widget.examId);
    if (open == null) {
      return null;
    }
    // Restart the clock here, so the time the app sat closed is not counted.
    final ExamRun? run = await repository.resumeRun(open.id!);
    if (run == null) {
      return null;
    }
    return _ResumeData(exam: exam, run: run);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return FutureBuilder<_ResumeData?>(
      future: _data,
      builder: (BuildContext context, AsyncSnapshot<_ResumeData?> snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final _ResumeData? data = snapshot.data;
        if (data == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.runResume)),
            body: Center(child: Text(l10n.runNoOpenAttempt)),
          );
        }
        return BlocProvider<ExamRunCubit>(
          create: (BuildContext context) => ExamRunCubit.restore(
            data.exam,
            data.run.config,
            questionIds: data.run.questionIds,
            answers: data.run.answers,
            index: data.run.currentIndex,
          ),
          child: ExamRunScreen(
            examId: widget.examId,
            runId: data.run.id,
            initialElapsedSeconds: data.run.elapsedSeconds,
          ),
        );
      },
    );
  }
}

class _ResumeData {
  const _ResumeData({required this.exam, required this.run});

  final Exam exam;
  final ExamRun run;
}

class _ProgressHeader extends StatelessWidget {
  const _ProgressHeader({
    required this.state,
    required this.seconds,
    required this.onGrid,
  });

  final ExamRunState state;
  final int seconds;
  final VoidCallback onGrid;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final double progress = state.total == 0
        ? 0
        : state.answeredCount / state.total;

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
          const SizedBox(height: 4),
          Row(
            children: <Widget>[
              Icon(
                Icons.timer_outlined,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 4),
              Text(
                formatElapsed(seconds),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              IconButton(
                tooltip: l10n.runGrid,
                visualDensity: VisualDensity.compact,
                onPressed: onGrid,
                icon: const Icon(Icons.grid_view_outlined, size: 20),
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
                _Badge(text: question.type == QuestionType.mcq ? 'MCQ' : 'T/F'),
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
