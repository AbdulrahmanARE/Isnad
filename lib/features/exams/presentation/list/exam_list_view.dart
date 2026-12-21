import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/models/exam_run.dart';
import '../../domain/models/exam_summary.dart';
import '../run/exam_run_screen.dart';
import '../run/exam_run_settings_screen.dart';
import 'exam_list_cubit.dart';
import 'exam_list_state.dart';

/// The body of the home tab: every exam the user has imported.
class ExamListView extends StatelessWidget {
  const ExamListView({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return BlocBuilder<ExamListCubit, ExamListState>(
      builder: (BuildContext context, ExamListState state) {
        return switch (state.status) {
          ExamListStatus.loading =>
            const Center(child: CircularProgressIndicator()),
          ExamListStatus.failure => _LoadFailure(
              message: l10n.examListError,
              retryLabel: l10n.examListRetry,
              onRetry: () => context.read<ExamListCubit>().load(),
            ),
          ExamListStatus.ready when state.exams.isEmpty =>
            _EmptyState(title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody),
          ExamListStatus.ready when state.visibleExams.isEmpty => ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                _SubjectFilter(state: state),
                const SizedBox(height: 32),
                Center(child: Text(l10n.examFilterEmpty)),
              ],
            ),
          ExamListStatus.ready => RefreshIndicator(
              onRefresh: () => context.read<ExamListCubit>().load(),
              child: _ExamListBody(state: state),
            ),
        };
      },
    );
  }
}

class _ExamListBody extends StatelessWidget {
  const _ExamListBody({required this.state});

  final ExamListState state;

  @override
  Widget build(BuildContext context) {
    final ExamRun? openRun = state.openRun;
    final int headerCount = openRun == null ? 0 : 1;
    final List<ExamSummary> exams = state.visibleExams;

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: exams.length + headerCount,
      separatorBuilder: (BuildContext context, int index) =>
          const SizedBox(height: 12),
      itemBuilder: (BuildContext context, int index) {
        if (headerCount == 1 && index == 0) {
          return _ContinueBanner(
            run: openRun!,
            examTitle: _titleOf(state, openRun.examId),
          );
        }
        final ExamSummary exam = exams[index - headerCount];
        final bool firstOfList = index == headerCount;

        // The subject filter rides on top of the first card.
        if (firstOfList && state.subjects.length > 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              _SubjectFilter(state: state),
              const SizedBox(height: 12),
              _ExamTile(exam: exam),
            ],
          );
        }
        return _ExamTile(exam: exam);
      },
    );
  }

  String _titleOf(ExamListState state, int examId) {
    for (final ExamSummary exam in state.exams) {
      if (exam.id == examId) {
        return exam.title;
      }
    }
    return '';
  }
}

class _SubjectFilter extends StatelessWidget {
  const _SubjectFilter({required this.state});

  final ExamListState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(l10n.examFilterAll),
              selected: state.subject == null,
              onSelected: (_) => context.read<ExamListCubit>().filterBySubject(
                    null,
                  ),
            ),
          ),
          for (final String subject in state.subjects)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(subject),
                selected: state.subject == subject,
                onSelected: (_) =>
                    context.read<ExamListCubit>().filterBySubject(subject),
              ),
            ),
        ],
      ),
    );
  }
}

/// The unfinished attempt, made impossible to miss: the whole card is in the
/// primary colour and reads like a button that says "continue".
class _ContinueBanner extends StatelessWidget {
  const _ContinueBanner({required this.run, required this.examTitle});

  final ExamRun run;
  final String examTitle;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final Color foreground = theme.colorScheme.onPrimary;

    return Material(
      color: theme.colorScheme.primary,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.of(context).push(
          ExamRunScreen.resumeRoute(examId: run.examId),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: <Widget>[
              Icon(Icons.play_circle_fill, color: foreground, size: 36),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      l10n.runResume,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (examTitle.isNotEmpty) ...<Widget>[
                      const SizedBox(height: 2),
                      Text(
                        examTitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 2),
                    Text(
                      l10n.runResumeProgress(run.answers.length, run.total),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: foreground.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(Icons.arrow_forward, color: foreground),
            ],
          ),
        ),
      ),
    );
  }
}

class _ExamTile extends StatelessWidget {
  const _ExamTile({required this.exam});

  final ExamSummary exam;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        // An open attempt goes straight back to where it stopped; a finished
        // one starts a new attempt from the settings screen.
        onTap: () => Navigator.of(context).push(
          exam.hasOpenRun
              ? ExamRunScreen.resumeRoute(examId: exam.id)
              : ExamRunSettingsScreen.route(examId: exam.id),
        ),
        title: Text(
          exam.title,
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                '${exam.subjectName} · '
                '${l10n.importQuestionCount(exam.questionCount)}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              if (exam.lastScorePercent != null)
                Text(
                  l10n.runLastScore(exam.lastScorePercent!),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (exam.hasOpenRun)
              TextButton(
                onPressed: () => Navigator.of(context).push(
                  ExamRunScreen.resumeRoute(examId: exam.id),
                ),
                child: Text(l10n.runResumeAction),
              )
            else
              const Icon(Icons.chevron_right),
            PopupMenuButton<String>(
              tooltip: l10n.examMenuTooltip,
              onSelected: (String action) {
                if (action == 'rename') {
                  _rename(context, exam);
                } else if (action == 'delete') {
                  _delete(context, exam);
                }
              },
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                PopupMenuItem<String>(
                  value: 'rename',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.drive_file_rename_outline),
                    title: Text(l10n.examMenuRename),
                  ),
                ),
                PopupMenuItem<String>(
                  value: 'delete',
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.delete_outline),
                    title: Text(l10n.examMenuDelete),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  Future<void> _rename(BuildContext context, ExamSummary exam) async {
    final ExamListCubit cubit = context.read<ExamListCubit>();

    final String? title = await showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => _RenameDialog(initial: exam.title),
    );

    if (title == null || title.isEmpty || title == exam.title) {
      return;
    }
    await cubit.rename(exam.id, title);
  }

  Future<void> _delete(BuildContext context, ExamSummary exam) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ExamListCubit cubit = context.read<ExamListCubit>();

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.examDeleteTitle),
        content: Text(l10n.examDeleteBody(exam.title)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.examDeleteConfirm),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await cubit.delete(exam.id);
    }
  }

}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.library_books_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadFailure extends StatelessWidget {
  const _LoadFailure({
    required this.message,
    required this.retryLabel,
    required this.onRetry,
  });

  final String message;
  final String retryLabel;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              Icons.error_outline,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: onRetry, child: Text(retryLabel)),
          ],
        ),
      ),
    );
  }
}

/// The rename dialog owns its controller, so the text field is never left
/// pointing at a disposed controller while the dialog closes.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});

  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return AlertDialog(
      title: Text(l10n.examRenameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.importNameLabel),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l10n.examRenameSave),
        ),
      ],
    );
  }
}
