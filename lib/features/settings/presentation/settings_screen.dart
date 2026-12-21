import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/settings_cubit.dart';
import '../../../../core/settings/settings_state.dart';
import '../../../../l10n/generated/app_localizations.dart';
import '../../subjects/presentation/subjects_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static Route<void> route() {
    return MaterialPageRoute<void>(
      builder: (BuildContext context) => const SettingsScreen(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState state) {
          final SettingsCubit cubit = context.read<SettingsCubit>();
          final String language = state.locale?.languageCode ?? 'ar';

          return ListView(
            children: <Widget>[
              _SectionHeader(text: l10n.settingsTheme),
              _ChoiceTile(
                label: l10n.settingsThemeSystem,
                selected: state.themeMode == ThemeMode.system,
                onTap: () => cubit.setThemeMode(ThemeMode.system),
              ),
              _ChoiceTile(
                label: l10n.settingsThemeLight,
                selected: state.themeMode == ThemeMode.light,
                onTap: () => cubit.setThemeMode(ThemeMode.light),
              ),
              _ChoiceTile(
                label: l10n.settingsThemeDark,
                selected: state.themeMode == ThemeMode.dark,
                onTap: () => cubit.setThemeMode(ThemeMode.dark),
              ),
              const Divider(),
              _SectionHeader(text: l10n.settingsSubjects),
              ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(l10n.subjectsTitle),
                subtitle: Text(l10n.settingsSubjectsHint),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    Navigator.of(context).push(SubjectsScreen.route()),
              ),
              const Divider(),
              _SectionHeader(text: l10n.settingsLanguage),
              _ChoiceTile(
                label: l10n.settingsLanguageArabic,
                selected: language == 'ar',
                onTap: () => cubit.setLocale(const Locale('ar')),
              ),
              _ChoiceTile(
                label: l10n.settingsLanguageEnglish,
                selected: language == 'en',
                onTap: () => cubit.setLocale(const Locale('en')),
              ),
              const SizedBox(height: 32),
              Center(
                child: Text(
                  l10n.settingsCredit,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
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
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      selected: selected,
      leading: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        color: selected
            ? theme.colorScheme.primary
            : theme.colorScheme.onSurfaceVariant,
      ),
      title: Text(label),
    );
  }
}
