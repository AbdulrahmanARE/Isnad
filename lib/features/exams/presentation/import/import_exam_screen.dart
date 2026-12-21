import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../subjects/presentation/subjects_screen.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../domain/exam_parser.dart';
import '../../domain/models/exam_issue.dart';
import 'exam_issue_text.dart';
import '../prompt/prompt_screen.dart';
import 'import_exam_cubit.dart';
import 'import_exam_state.dart';

enum ImportMode { file, paste }

class ImportExamScreen extends StatelessWidget {
  const ImportExamScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<ImportExamCubit>(
        create: (BuildContext context) => getIt<ImportExamCubit>(),
        child: const ImportExamScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const _ImportExamView();
  }
}

class _ImportExamView extends StatefulWidget {
  const _ImportExamView();

  @override
  State<_ImportExamView> createState() => _ImportExamViewState();
}

class _ImportExamViewState extends State<_ImportExamView> {
  final TextEditingController _controller = TextEditingController();
  final TextEditingController _titleController = TextEditingController();
  ImportMode _mode = ImportMode.file;
  String? _prompt;

  @override
  void initState() {
    super.initState();
    _loadPrompt();
    // The picker needs the user's subjects before anything is pasted.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<ImportExamCubit>().loadSubjects();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _loadPrompt() async {
    final String text = await rootBundle.loadString('assets/prompt_v1.md');
    if (mounted) {
      setState(() => _prompt = text);
    }
  }

  /// The prompt is the first thing an exam needs, so it is copied from here
  /// rather than from a screen the user has to find.
  Future<void> _copyPrompt() async {
    // Loaded up front when it can be, and on demand otherwise.
    final String prompt =
        _prompt ?? await rootBundle.loadString('assets/prompt_v1.md');
    _prompt = prompt;
    await Clipboard.setData(ClipboardData(text: prompt));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).importPromptCopied)),
    );
  }

  Future<void> _pickFile() async {
    final PlatformFile? file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: <String>['json'],
    );
    if (!mounted || file == null) {
      return;
    }
    final String text = utf8.decode(
      await file.readAsBytes(),
      allowMalformed: true,
    );
    if (!mounted) {
      return;
    }
    _controller.text = text;
    context.read<ImportExamCubit>().parseText(text, sourceName: file.name);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            AppHeader(
              title: l10n.importTitle,
              // It is a tab in the home shell, so there is nothing to go back
              // to; pushed, it keeps the way out.
              onBack: Navigator.of(context).canPop()
                  ? () => Navigator.of(context).maybePop()
                  : null,
            ),
            Expanded(
              child: BlocConsumer<ImportExamCubit, ImportExamState>(
                listenWhen:
                    (ImportExamState previous, ImportExamState current) =>
                        current.result?.exam != null &&
                        previous.result?.exam != current.result?.exam,
                // A freshly parsed exam puts its own name in the field; the
                // user can then change it before saving.
                listener: (BuildContext context, ImportExamState state) {
                  _titleController.text = state.title;
                },
                builder: (BuildContext context, ImportExamState state) {
                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: <Widget>[
                      _StepHeader(text: l10n.importPromptStep),
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                l10n.promptIntro,
                                style: Theme.of(context).textTheme.titleSmall,
                              ),
                              const SizedBox(height: 10),
                              _NumberedStep(number: 1, text: l10n.promptStep1),
                              const SizedBox(height: 8),
                              _NumberedStep(number: 2, text: l10n.promptStep2),
                              const SizedBox(height: 8),
                              _NumberedStep(number: 3, text: l10n.promptStep3),
                              const SizedBox(height: 16),
                              Text(
                                l10n.importPromptHint,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.tonalIcon(
                                  onPressed: _copyPrompt,
                                  icon: const Icon(Icons.copy_all_outlined),
                                  label: Text(l10n.importCopyPrompt),
                                ),
                              ),
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: TextButton(
                                  onPressed: () => Navigator.of(context)
                                      .push(PromptScreen.route()),
                                  child: Text(l10n.importPromptOpen),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      _StepHeader(text: l10n.importImportStep),
                      const SizedBox(height: 8),
                      SegmentedButton<ImportMode>(
                        segments: <ButtonSegment<ImportMode>>[
                          ButtonSegment<ImportMode>(
                            value: ImportMode.file,
                            label: Text(l10n.importModeFile),
                            icon: const Icon(Icons.folder_open_outlined),
                          ),
                          ButtonSegment<ImportMode>(
                            value: ImportMode.paste,
                            label: Text(l10n.importModePaste),
                            icon: const Icon(Icons.content_paste_outlined),
                          ),
                        ],
                        selected: <ImportMode>{_mode},
                        onSelectionChanged: (Set<ImportMode> selection) {
                          setState(() => _mode = selection.first);
                        },
                      ),
                      const SizedBox(height: 16),
                      if (_mode == ImportMode.file)
                        OutlinedButton.icon(
                          onPressed: state.isBusy ? null : _pickFile,
                          icon: const Icon(Icons.upload_file_outlined),
                          label: Text(l10n.importPickFile),
                        )
                      else ...<Widget>[
                        TextField(
                          controller: _controller,
                          minLines: 8,
                          maxLines: 14,
                          style: const TextStyle(fontFamily: 'monospace'),
                          decoration: InputDecoration(
                            labelText: l10n.importPasteLabel,
                            hintText: l10n.importPasteHint,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        FilledButton.tonalIcon(
                          onPressed: state.isBusy
                              ? null
                              : () => context
                                  .read<ImportExamCubit>()
                                  .parseText(_controller.text),
                          icon: const Icon(Icons.fact_check_outlined),
                          label: Text(l10n.importReady),
                        ),
                      ],
                      if (state.isBusy) ...<Widget>[
                        const SizedBox(height: 24),
                        const Center(child: CircularProgressIndicator()),
                      ],
                      if (state.result?.exam != null) ...<Widget>[
                        const SizedBox(height: 24),
                        TextField(
                          controller: _titleController,
                          onChanged: context.read<ImportExamCubit>().setTitle,
                          textInputAction: TextInputAction.done,
                          decoration: InputDecoration(
                            labelText: l10n.importNameLabel,
                            hintText: l10n.importNameHint,
                            border: const OutlineInputBorder(),
                            prefixIcon: const Icon(
                              Icons.drive_file_rename_outline,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        _SubjectPicker(state: state),
                      ],
                      if (state.result != null) ...<Widget>[
                        const SizedBox(height: 16),
                        _ResultSection(state: state),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One numbered step of building an exam: the prompt first, then the import.
class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.text});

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
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ResultSection extends StatelessWidget {
  const _ResultSection({required this.state});

  final ImportExamState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ExamParseResult result = state.result!;
    final List<ExamIssue> errors = result.errors;
    final List<ExamIssue> warnings = result.warnings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        if (state.status == ImportExamStatus.saved)
          Card(
            color: theme.colorScheme.secondaryContainer,
            child: ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: Text(l10n.importSaved),
            ),
          ),
        if (result.exam != null) ...<Widget>[
          // The name lives in the field above, so the summary carries the
          // subject and the question count instead of repeating it.
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(result.exam!.subject.name),
              subtitle: Text(
                l10n.importQuestionCount(result.exam!.questions.length),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
        if (errors.isEmpty && warnings.isEmpty)
          Card(
            color: theme.colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.verified_outlined),
              title: Text(l10n.importNoIssues),
            ),
          ),
        if (errors.isNotEmpty)
          _IssueGroup(
            title: l10n.importErrors,
            issues: errors,
            color: theme.colorScheme.error,
          ),
        if (warnings.isNotEmpty)
          _IssueGroup(
            title: l10n.importWarnings,
            issues: warnings,
            color: theme.colorScheme.tertiary,
          ),
        const SizedBox(height: 16),
        if (state.canImport) ...<Widget>[
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: state.hasSubject
                  ? () => context.read<ImportExamCubit>().save()
                  : null,
              icon: const Icon(Icons.save_outlined),
              label: Text(l10n.importSave),
            ),
          ),
          if (!state.hasSubject) ...<Widget>[
            const SizedBox(height: 8),
            Text(
              l10n.importSubjectRequired,
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
        ],
      ],
    );
  }
}

class _IssueGroup extends StatelessWidget {
  const _IssueGroup({
    required this.title,
    required this.issues,
    required this.color,
  });

  final String title;
  final List<ExamIssue> issues;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(
                '$title (${issues.length})',
                style: TextStyle(color: color, fontWeight: FontWeight.w700),
              ),
            ),
            for (final ExamIssue issue in issues)
              ListTile(
                dense: true,
                leading: Icon(
                  issue.isError ? Icons.error_outline : Icons.info_outline,
                  color: color,
                  size: 20,
                ),
                title: Text(examIssueText(l10n, issue)),
                subtitle: issue.questionIndex == null
                    ? null
                    : Text(
                        l10n.importIssueQuestionNumber('${issue.questionIndex! + 1}'),
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Picks the subject from the list the user keeps in settings. The name inside
/// the JSON only decides which one when it matches; nothing here adds a
/// subject, so that list stays the one place subjects come from.
class _SubjectPicker extends StatelessWidget {
  const _SubjectPicker({required this.state});

  final ImportExamState state;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ThemeData theme = Theme.of(context);
    final ImportExamCubit cubit = context.read<ImportExamCubit>();
    final List<String> subjects = state.subjects;

    if (subjects.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(l10n.importSubjectNone, style: theme.textTheme.bodySmall),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () async {
              await Navigator.of(context).push(SubjectsScreen.route());
              if (context.mounted) {
                await cubit.loadSubjects();
              }
            },
            icon: const Icon(Icons.menu_book_outlined),
            label: Text(l10n.importSubjectManage),
          ),
        ],
      );
    }

    final String inFile = state.result?.exam?.subject.name ?? '';
    final bool fileSubjectIsKnown = inFile.trim().isEmpty ||
        subjects.any(
          (String name) =>
              name.trim().toLowerCase() == inFile.trim().toLowerCase(),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DropdownButtonFormField<String>(
          // A new key per pick keeps the field showing what the cubit holds.
          key: ValueKey<String>('import-subject-${state.subject}'),
          initialValue: subjects.contains(state.subject) ? state.subject : null,
          decoration: InputDecoration(
            labelText: l10n.importSubjectLabel,
            border: const OutlineInputBorder(),
            prefixIcon: const Icon(Icons.menu_book_outlined),
          ),
          items: <DropdownMenuItem<String>>[
            for (final String subject in subjects)
              DropdownMenuItem<String>(value: subject, child: Text(subject)),
          ],
          onChanged: (String? value) {
            if (value != null) {
              cubit.setSubject(value);
            }
          },
        ),
        if (!fileSubjectIsKnown) ...<Widget>[
          const SizedBox(height: 8),
          Text(
            l10n.importSubjectFromFile(inFile),
            style: theme.textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}

/// One numbered line of the steps that come before the prompt, so the whole
/// flow reads on the import screen without opening the prompt.
class _NumberedStep extends StatelessWidget {
  const _NumberedStep({required this.number, required this.text});

  final int number;
  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 24,
          height: 24,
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
        Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
      ],
    );
  }
}
