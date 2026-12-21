import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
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

  @override
  void initState() {
    super.initState();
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
      appBar: AppBar(
        title: Text(l10n.importTitle),
        actions: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).push(PromptScreen.route()),
            icon: const Icon(Icons.description_outlined),
            tooltip: l10n.promptTitle,
          ),
        ],
      ),
      body: BlocConsumer<ImportExamCubit, ImportExamState>(
        listenWhen: (ImportExamState previous, ImportExamState current) =>
            current.result?.exam != null &&
            previous.result?.exam != current.result?.exam,
        // A freshly parsed exam puts its own name in the field; the user can
        // then change it before saving.
        listener: (BuildContext context, ImportExamState state) {
          _titleController.text = state.title;
        },
        builder: (BuildContext context, ImportExamState state) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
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
                    prefixIcon: const Icon(Icons.drive_file_rename_outline),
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
        if (state.canImport)
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => context.read<ImportExamCubit>().save(),
              icon: const Icon(Icons.save_outlined),
              label: Text(l10n.importSave),
            ),
          ),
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

/// Picks the subject from the user's own list, or types a new one. The JSON
/// subject is only the starting suggestion.
class _SubjectPicker extends StatefulWidget {
  const _SubjectPicker({required this.state});

  final ImportExamState state;

  @override
  State<_SubjectPicker> createState() => _SubjectPickerState();
}

class _SubjectPickerState extends State<_SubjectPicker> {
  static const String _newValue = '__new__';

  final TextEditingController _controller = TextEditingController();
  bool _typing = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.state.subject;
    _typing = widget.state.subject.isEmpty ||
        !widget.state.subjects.contains(widget.state.subject);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final ImportExamCubit cubit = context.read<ImportExamCubit>();
    final List<String> subjects = <String>[
      ...widget.state.subjects,
      if (widget.state.subject.isNotEmpty &&
          !widget.state.subjects.contains(widget.state.subject))
        widget.state.subject,
    ];

    if (_typing) {
      return TextField(
        controller: _controller,
        onChanged: cubit.setSubject,
        decoration: InputDecoration(
          labelText: l10n.importSubjectLabel,
          hintText: l10n.importSubjectHint,
          border: const OutlineInputBorder(),
          prefixIcon: const Icon(Icons.menu_book_outlined),
          suffixIcon: subjects.isEmpty
              ? null
              : IconButton(
                  tooltip: l10n.importSubjectPick,
                  icon: const Icon(Icons.list),
                  onPressed: () => setState(() => _typing = false),
                ),
        ),
      );
    }

    return DropdownButtonFormField<String>(
      initialValue: widget.state.subject.isEmpty
          ? (subjects.isEmpty ? null : subjects.first)
          : widget.state.subject,
      decoration: InputDecoration(
        labelText: l10n.importSubjectLabel,
        border: const OutlineInputBorder(),
        prefixIcon: const Icon(Icons.menu_book_outlined),
      ),
      items: <DropdownMenuItem<String>>[
        for (final String subject in subjects)
          DropdownMenuItem<String>(value: subject, child: Text(subject)),
        DropdownMenuItem<String>(
          value: _newValue,
          child: Text(l10n.importSubjectNew),
        ),
      ],
      onChanged: (String? value) {
        if (value == null) {
          return;
        }
        if (value == _newValue) {
          _controller.text = '';
          setState(() => _typing = true);
          return;
        }
        cubit.setSubject(value);
      },
    );
  }
}
