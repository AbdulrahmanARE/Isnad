import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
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

    return BlocBuilder<ExamDetailCubit, ExamDetailState>(
      builder: (BuildContext context, ExamDetailState state) {
        return Scaffold(
          appBar: AppBar(
            title: Text(
              state.exam?.title ?? l10n.runSettingsTitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          body: switch (state.status) {
            ExamDetailStatus.ready =>
              _SettingsBody(exam: state.exam!, examId: examId),
            ExamDetailStatus.notFound =>
              Center(child: Text(l10n.examDetailNotFound)),
            ExamDetailStatus.failure => Center(child: Text(l10n.examListError)),
            ExamDetailStatus.loading =>
              const Center(child: CircularProgressIndicator()),
          },
        );
      },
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
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: <Widget>[
        Text(l10n.runSettingsIntro, style: theme.textTheme.bodyMedium),
        const SizedBox(height: 20),
        _SectionTitle(text: l10n.runTypeTitle),
        _ChoiceTile(
          label: l10n.runTypeAll,
          trailing: '${widget.exam.questions.length}',
          selected: _filter == RunQuestionFilter.all,
          onTap: () => _setFilter(RunQuestionFilter.all),
        ),
        _ChoiceTile(
          label: l10n.runTypeMcq,
          trailing: '$_mcqCount',
          selected: _filter == RunQuestionFilter.mcqOnly,
          onTap: () => _setFilter(RunQuestionFilter.mcqOnly),
        ),
        _ChoiceTile(
          label: l10n.runTypeTf,
          trailing: '$_tfCount',
          selected: _filter == RunQuestionFilter.tfOnly,
          onTap: () => _setFilter(RunQuestionFilter.tfOnly),
        ),
        const SizedBox(height: 20),
        _SectionTitle(text: l10n.runOrderTitle),
        _ChoiceTile(
          label: l10n.runOrderOriginal,
          selected: !_shuffleQuestions,
          onTap: () => setState(() => _shuffleQuestions = false),
        ),
        _ChoiceTile(
          label: l10n.runOrderRandom,
          selected: _shuffleQuestions,
          onTap: () => setState(() => _shuffleQuestions = true),
        ),
        const SizedBox(height: 20),
        _SectionTitle(text: l10n.runOptionsOrderTitle),
        _ChoiceTile(
          label: l10n.runOptionsOrderOriginal,
          selected: !_shuffleOptions,
          onTap: () => setState(() => _shuffleOptions = false),
        ),
        _ChoiceTile(
          label: l10n.runOptionsOrderRandom,
          selected: _shuffleOptions,
          onTap: () => setState(() => _shuffleOptions = true),
        ),
        const SizedBox(height: 20),
        _SectionTitle(text: l10n.runCountTitle),
        const SizedBox(height: 4),
        Wrap(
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
        const SizedBox(height: 28),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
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
                        ),
                      ),
                    ),
            child: Text(l10n.runStart),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            ExamDetailScreen.route(examId: widget.examId),
          ),
          child: Text(l10n.runReadAll),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).push(
            ExamHistoryScreen.route(examId: widget.examId),
          ),
          child: Text(l10n.historyTitle),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.label,
    required this.selected,
    required this.onTap,
    this.trailing,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(label),
      trailing: trailing == null
          ? null
          : Text(trailing!, style: theme.textTheme.labelLarge),
    );
  }
}
