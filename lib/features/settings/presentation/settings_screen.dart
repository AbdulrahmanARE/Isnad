import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/settings/settings_cubit.dart';
import '../../../../core/settings/settings_state.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/widgets/section_card.dart';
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
      body: SafeArea(
        child: BlocBuilder<SettingsCubit, SettingsState>(
          builder: (BuildContext context, SettingsState state) {
            final SettingsCubit cubit = context.read<SettingsCubit>();
            final String language = state.locale?.languageCode ?? 'ar';

            final List<Widget> cards = <Widget>[
              SectionCard(
                title: l10n.settingsTheme,
                icon: Icons.palette_outlined,
                children: <Widget>[
                  SectionRow(
                    label: l10n.settingsThemeSystem,
                    icon: Icons.brightness_auto_outlined,
                    trailing: SectionRadio(
                      selected: state.themeMode == ThemeMode.system,
                    ),
                    onTap: () => cubit.setThemeMode(ThemeMode.system),
                  ),
                  SectionRow(
                    label: l10n.settingsThemeLight,
                    icon: Icons.wb_sunny_outlined,
                    trailing: SectionRadio(
                      selected: state.themeMode == ThemeMode.light,
                    ),
                    onTap: () => cubit.setThemeMode(ThemeMode.light),
                  ),
                  SectionRow(
                    label: l10n.settingsThemeDark,
                    icon: Icons.dark_mode_outlined,
                    trailing: SectionRadio(
                      selected: state.themeMode == ThemeMode.dark,
                    ),
                    onTap: () => cubit.setThemeMode(ThemeMode.dark),
                  ),
                ],
              ),
              SectionCard(
                title: l10n.settingsSubjects,
                icon: Icons.menu_book_outlined,
                children: <Widget>[
                  SectionRow(
                    label: l10n.settingsSubjectsHint,
                    icon: Icons.menu_book_outlined,
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () =>
                        Navigator.of(context).push(SubjectsScreen.route()),
                  ),
                ],
              ),
              SectionCard(
                title: l10n.settingsLanguage,
                icon: Icons.language,
                children: <Widget>[
                  SectionRow(
                    label: l10n.settingsLanguageArabic,
                    trailing: SectionRadio(selected: language == 'ar'),
                    onTap: () => cubit.setLocale(const Locale('ar')),
                  ),
                  SectionRow(
                    label: l10n.settingsLanguageEnglish,
                    trailing: SectionRadio(selected: language == 'en'),
                    onTap: () => cubit.setLocale(const Locale('en')),
                  ),
                ],
              ),
            ];

            return Column(
              children: <Widget>[
                _SettingsHeader(title: l10n.settingsTitle),
                Expanded(
                  child: LayoutBuilder(
                    builder: (BuildContext context, BoxConstraints space) {
                      // The cards keep their own height; the page only scrolls
                      // when they no longer fit, and the credit stays at the
                      // bottom of a taller screen.
                      return SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(14, 2, 14, 0),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: space.maxHeight - 2,
                          ),
                          child: IntrinsicHeight(
                            child: Column(
                              children: <Widget>[
                                for (final Widget card in cards) ...<Widget>[
                                  card,
                                  const SizedBox(height: 14),
                                ],
                                CreditLine(text: l10n.settingsCredit),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The bar at the top: the way back, the title, and the app's mark.
class _SettingsHeader extends StatelessWidget {
  const _SettingsHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 6, 10, 8),
      child: Row(
        children: <Widget>[
          IconButton(
            onPressed: () => Navigator.of(context).maybePop(),
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.arrow_back, size: 20),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppPalette.row(context),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.border(context)),
            ),
            child: Icon(
              Icons.settings_outlined,
              color: AppPalette.icon(context),
              size: 20,
            ),
          ),
        ],
      ),
    );
  }
}
