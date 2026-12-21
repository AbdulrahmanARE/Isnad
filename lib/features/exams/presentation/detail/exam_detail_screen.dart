import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam.dart';
import '../../domain/models/question.dart';
import '../../domain/models/question_option.dart';
import '../../domain/models/source_evidence.dart';
import 'exam_detail_cubit.dart';
import 'exam_detail_state.dart';

/// Reads one exam: every question with its answer, its explanation, and the
/// source line it came from.
class ExamDetailScreen extends StatelessWidget {
  const ExamDetailScreen({super.key});

  static Route<void> route({required int examId}) {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ExamDetailCubit>(
        create: (BuildContext context) =>
            getIt<ExamDetailCubit>(param1: examId)..load(),
        child: const ExamDetailScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<ExamDetailCubit, ExamDetailState>(
      builder: (BuildContext context, ExamDetailState state) {
        final ThemeData theme = Theme.of(context);

        final Exam? exam = state.exam;

        return Scaffold(
          body: SafeArea(
            child: Column(
              children: <Widget>[
                AppHeader(
                  title: exam?.title ?? l10n.examDetailTitle,
                  onBack: () => Navigator.of(context).maybePop(),
                ),
                Expanded(
                  child: switch (state.status) {
                    ExamDetailStatus.loading =>
                      const Center(child: CircularProgressIndicator()),
                    ExamDetailStatus.notFound =>
                      Center(child: Text(l10n.examDetailNotFound)),
                    ExamDetailStatus.failure =>
                      Center(child: Text(l10n.examListError)),
                    ExamDetailStatus.ready => Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                            child: Text(
                              '${l10n.runCountValue(exam!.questions.length)}'
                              ' · ${exam.subject.name}',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Expanded(
                            child: ListView.separated(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 32),
                              itemCount: exam.questions.length,
                              separatorBuilder:
                                  (BuildContext context, int index) =>
                                      const SizedBox(height: 12),
                              itemBuilder: (BuildContext context, int index) {
                                return _QuestionCard(
                                  number: index + 1,
                                  question: exam.questions[index],
                                  theme: theme,
                                  l10n: l10n,
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({
    required this.number,
    required this.question,
    required this.theme,
    required this.l10n,
  });

  final int number;
  final Question question;
  final ThemeData theme;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    question.text,
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final QuestionOption option in question.options)
              _OptionRow(
                option: option,
                isCorrect: question.correctOptionIds.contains(option.id),
                theme: theme,
              ),
            if (question.explanation != null &&
                question.explanation!.trim().isNotEmpty) ...<Widget>[
              const SizedBox(height: 12),
              _SectionLabel(text: l10n.examDetailExplanation, theme: theme),
              const SizedBox(height: 4),
              Text(question.explanation!, style: theme.textTheme.bodyMedium),
            ],
            if (question.sourceEvidence != null) ...<Widget>[
              const SizedBox(height: 12),
              _SectionLabel(text: l10n.examDetailSource, theme: theme),
              const SizedBox(height: 4),
              Text(
                _evidenceLabel(question.sourceEvidence!, l10n),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              for (final SourceReference reference
                  in question.sourceEvidence!.references)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _referenceLabel(reference),
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  String _evidenceLabel(SourceEvidence evidence, AppLocalizations l10n) {
    return switch (evidence.status) {
      EvidenceStatus.supported => l10n.examDetailEvidenceSupported,
      EvidenceStatus.inferred => l10n.examDetailEvidenceInferred,
      EvidenceStatus.notFound => l10n.examDetailEvidenceNotFound,
    };
  }

  String _referenceLabel(SourceReference reference) {
    final List<String> parts = <String>[
      if (reference.fileName != null) reference.fileName!,
      if (reference.page != null) 'page ${reference.page}',
    ];
    final String head = parts.isEmpty ? reference.sourceId : parts.join(' · ');
    return '$head: "${reference.quote}"';
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.option,
    required this.isCorrect,
    required this.theme,
  });

  final QuestionOption option;
  final bool isCorrect;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final Color accent = theme.colorScheme.primary;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isCorrect ? accent.withValues(alpha: 0.08) : null,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isCorrect ? accent : theme.colorScheme.outlineVariant,
            width: isCorrect ? 1.4 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(
              isCorrect ? Icons.check_circle : Icons.circle_outlined,
              size: 18,
              color: isCorrect ? accent : theme.colorScheme.outlineVariant,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                option.text,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: isCorrect ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text, required this.theme});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.primary,
      ),
    );
  }
}
