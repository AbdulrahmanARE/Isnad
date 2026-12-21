import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/widgets/app_header.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../domain/subject.dart';
import 'subjects_cubit.dart';

/// Manage the subjects the exams are filed under: add, rename, delete.
class SubjectsScreen extends StatelessWidget {
  const SubjectsScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => BlocProvider<SubjectsCubit>(
        create: (BuildContext context) => getIt<SubjectsCubit>()..load(),
        child: const SubjectsScreen(),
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
              title: l10n.subjectsTitle,
              onBack: () => Navigator.of(context).maybePop(),
            ),
            Expanded(
              child: BlocBuilder<SubjectsCubit, List<Subject>>(
                builder: (BuildContext context, List<Subject> subjects) {
                  final SubjectsCubit cubit = context.read<SubjectsCubit>();

                  return ListView(
                    padding: const EdgeInsets.all(16),
                    children: <Widget>[
                      Text(
                        l10n.subjectsIntro,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                      for (final Subject subject in subjects)
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.menu_book_outlined),
                            title: Text(subject.name),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                IconButton(
                                  tooltip: l10n.examMenuRename,
                                  icon: const Icon(Icons.drive_file_rename_outline),
                                  onPressed: () => _rename(context, cubit, subject),
                                ),
                                IconButton(
                                  tooltip: l10n.examMenuDelete,
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _delete(context, cubit, subject),
                                ),
                              ],
                            ),
                          ),
                        ),
                      if (subjects.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              l10n.subjectsEmpty,
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () => _add(context, cubit),
                        icon: const Icon(Icons.add),
                        label: Text(l10n.subjectsAdd),
                      ),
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

  Future<void> _add(BuildContext context, SubjectsCubit cubit) async {
    final String? name = await _askName(context);
    if (name != null) {
      await cubit.add(name);
    }
  }

  Future<void> _rename(
    BuildContext context,
    SubjectsCubit cubit,
    Subject subject,
  ) async {
    final String? name = await _askName(context, initial: subject.name);
    if (name != null) {
      await cubit.rename(subject, name);
    }
  }

  Future<void> _delete(
    BuildContext context,
    SubjectsCubit cubit,
    Subject subject,
  ) async {
    final AppLocalizations l10n = AppLocalizations.of(context);
    final int count = await cubit.examCount(subject);
    if (!context.mounted) {
      return;
    }

    if (count > 0) {
      await showDialog<void>(
        context: context,
        builder: (BuildContext dialogContext) => AlertDialog(
          title: Text(l10n.subjectsDeleteBlockedTitle),
          content: Text(l10n.subjectsDeleteBlockedBody(subject.name, count)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.commonCancel),
            ),
          ],
        ),
      );
      return;
    }

    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(l10n.examDeleteTitle),
        content: Text(l10n.subjectsDeleteBody(subject.name)),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.examDeleteConfirm),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      await cubit.delete(subject);
    }
  }

  Future<String?> _askName(BuildContext context, {String initial = ''}) {
    return showDialog<String>(
      context: context,
      builder: (BuildContext dialogContext) => _NameDialog(initial: initial),
    );
  }
}

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.initial});

  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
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
      title: Text(l10n.subjectsNameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(labelText: l10n.subjectsNameLabel),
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
