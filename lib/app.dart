import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'core/settings/settings_cubit.dart';
import 'core/settings/settings_state.dart';
import 'core/theme/app_theme.dart';
import 'features/home/presentation/home_screen.dart';
import 'l10n/generated/app_localizations.dart';

class IsnadApp extends StatelessWidget {
  const IsnadApp({super.key, required this.settingsCubit});

  final SettingsCubit settingsCubit;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SettingsCubit>.value(
      value: settingsCubit,
      child: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (BuildContext context, SettingsState settings) {
          return MaterialApp(
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context).appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: settings.themeMode,
            // Picking a mode repaints at once instead of fading for a fifth
            // of a second.
            themeAnimationDuration: Duration.zero,
            locale: settings.locale ?? const Locale('ar'),
            // The Material delegates come from material_ui itself, the same
            // package the widgets come from. Taking them from
            // flutter_localizations instead loads a different
            // MaterialLocalizations type, and every AppBar fails at runtime
            // with "No MaterialLocalizations found".
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
