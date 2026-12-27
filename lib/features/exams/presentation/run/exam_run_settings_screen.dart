import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../core/widgets/section_card.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/question.dart';
import '../detail/exam_detail_cubit.dart';
import '../detail/exam_detail_screen.dart';
import '../history/exam_history_screen.dart';
import '../detail/exam_detail_state.dart';
import 'exam_run_screen.dart';
import 'run_models.dart';

/// The screen from the prototype: pick the type, the order, the option order
/// and how many questions before the run starts.
class ExamRunSettingsScreen extends StatelessWidget {
  const ExamRunSettingsScreen({super.key, required this.examId});

  final int examId;

  static Route<void> route({required int examId}) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamDetailCubit>(
        create: (BuildContext context) =>
            getIt<ExamDetailCubit>(param1: examId)..load(),
        child: ExamRunSettingsScreen(examId: examId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<ExamDetailCubit, ExamDetailState>(
          builder: (BuildContext context, ExamDetailState state) {
            return Column(
              children: <Widget>[
                AppHeader(
                  title: state.exam?.title ?? l10n.runSettingsTitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: switch (state.status) {
                    ExamDetailStatus.ready => _SettingsBody(
                      exam: state.exam!,
                      examId: examId,
                    ),
                    ExamDetailStatus.notFound => Center(
                      child: Text(l10n.examDetailNotFound),
                    ),
                    ExamDetailStatus.failure => Center(
                      child: Text(l10n.examListError),
                    ),
                    ExamDetailStatus.loading => const Center(
                      child: CircularProgressIndicator(),
                    ),
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _SettingsBody extends StatefulWidget {
  const _SettingsBody({required this.exam, required this.examId});

  final Exam exam;
  final int examId;

  @override
  State<_SettingsBody> createState() => _SettingsBodyState();
}

class _SettingsBodyState extends State<_SettingsBody> {
  RunQuestionFilter _filter = RunQuestionFilter.all;
  bool _shuffleQuestions = false;
  bool _shuffleOptions = false;
  bool _autoAdvance = true;
  int _autoAdvanceMs = RunConfig.defaultAutoAdvanceDelayMs;
  int? _count;

  List<Question> get _filtered {
    return widget.exam.questions.where((Question question) {
      return switch (_filter) {
        RunQuestionFilter.all => true,
        RunQuestionFilter.mcqOnly => question.type == QuestionType.mcq,
        RunQuestionFilter.tfOnly => question.type == QuestionType.tf,
      };
    }).toList();
  }

  /// "0.5", "0.9", "2": whole seconds lose the decimal.
  String _secondsLabel(int ms) =>
      (ms / 1000).toStringAsFixed(ms % 1000 == 0 ? 0 : 1);

  int get _mcqCount => widget.exam.questions
      .where((Question q) => q.type == QuestionType.mcq)
      .length;

  int get _tfCount => widget.exam.questions
      .where((Question q) => q.type == QuestionType.tf)
      .length;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final int available = _filtered.length;
    final int chosen = (_count ?? available).clamp(0, available);

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 2, 14, 24),
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Text(
            l10n.runSettingsIntro,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        SectionCard(
          title: l10n.runTypeTitle,
          icon: Icons.category_outlined,
          children: <Widget>[
            _ChoiceRow(
              label: l10n.runTypeAll,
              count: '${widget.exam.questions.length}',
              selected: _filter == RunQuestionFilter.all,
              onTap: () => _setFilter(RunQuestionFilter.all),
            ),
            _ChoiceRow(
              label: l10n.runTypeMcq,
              count: '$_mcqCount',
              selected: _filter == RunQuestionFilter.mcqOnly,
              onTap: () => _setFilter(RunQuestionFilter.mcqOnly),
            ),
            _ChoiceRow(
              label: l10n.runTypeTf,
              count: '$_tfCount',
              selected: _filter == RunQuestionFilter.tfOnly,
              onTap: () => _setFilter(RunQuestionFilter.tfOnly),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: l10n.runOrderTitle,
          icon: Icons.sort,
          children: <Widget>[
            _ChoiceRow(
              label: l10n.runOrderOriginal,
              selected: !_shuffleQuestions,
              onTap: () => setState(() => _shuffleQuestions = false),
            ),
            _ChoiceRow(
              label: l10n.runOrderRandom,
              selected: _shuffleQuestions,
              onTap: () => setState(() => _shuffleQuestions = true),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: l10n.runOptionsOrderTitle,
          icon: Icons.shuffle,
          children: <Widget>[
            _ChoiceRow(
              label: l10n.runOptionsOrderOriginal,
              selected: !_shuffleOptions,
              onTap: () => setState(() => _shuffleOptions = false),
            ),
            _ChoiceRow(
              label: l10n.runOptionsOrderRandom,
              selected: _shuffleOptions,
              onTap: () => setState(() => _shuffleOptions = true),
            ),
          ],
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: l10n.runAutoAdvanceTitle,
          icon: Icons.skip_next,
          children: <Widget>[
            SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(horizontal: 2),
              value: _autoAdvance,
              onChanged: (bool value) => setState(() => _autoAdvance = value),
              title: Text(l10n.runAutoAdvanceLabel),
              subtitle: Text(
                l10n.runAutoAdvanceHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (_autoAdvance)
              Padding(
                padding: const EdgeInsets.fromLTRB(2, 4, 2, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.runAutoAdvanceSpeed,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        for (final int ms in RunConfig.autoAdvanceDelayChoices)
                          ChoiceChip(
                            label: Text(
                              l10n.runAutoAdvanceSeconds(_secondsLabel(ms)),
                            ),
                            selected: _autoAdvanceMs == ms,
                            onSelected: (_) =>
                                setState(() => _autoAdvanceMs = ms),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        SectionCard(
          title: l10n.runCountTitle,
          icon: Icons.format_list_numbered,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: <Widget>[
                  ChoiceChip(
                    label: Text(l10n.runCountAll(available)),
                    selected: chosen == available,
                    onSelected: (_) => setState(() => _count = available),
                  ),
                  for (final int size in <int>[20, 50, 100, 150])
                    if (size < available)
                      ChoiceChip(
                        label: Text(l10n.runCountValue(size)),
                        selected: chosen == size,
                        onSelected: (_) => setState(() => _count = size),
                      ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            onPressed: available == 0
                ? null
                : () => Navigator.of(context).push(
                    ExamRunScreen.route(
                      exam: widget.exam,
                      examId: widget.examId,
                      config: RunConfig(
                        filter: _filter,
                        shuffleQuestions: _shuffleQuestions,
                        shuffleOptions: _shuffleOptions,
                        count: chosen,
                        autoAdvanceOnCorrect: _autoAdvance,
                      ),
                    ),
                  ),
            child: Text(l10n.runStart),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: <Widget>[
            Expanded(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(ExamDetailScreen.route(examId: widget.examId)),
                child: Text(l10n.runReadAll),
              ),
            ),
            Expanded(
              child: TextButton(
                onPressed: () =>
                    Navigator.of(context)
                        .push(ExamHistoryScreen.route(examId: widget.examId)),
                child: Text(l10n.historyTitle),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _setFilter(RunQuestionFilter filter) {
    setState(() {
      _filter = filter;
      _count = null;
    });
  }
}

/// One option in a section: the label on the reading side, its count and the
/// round selector at the end.
class _ChoiceRow extends StatelessWidget {
  const _ChoiceRow({
    required this.label,
    required this.selected,
    required this.onTap,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? count;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return SectionRow(
      label: label,
      onTap: onTap,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (count != null)
            Text(
              count!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(width: 10),
          SectionRadio(selected: selected),
        ],
      ),
    );
  }
}
