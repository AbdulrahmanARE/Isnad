import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'settings_state.dart';

/// Reads and writes the app-wide choices so they survive a restart.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._preferences)
      : super(
          SettingsState(
            themeMode: _themeFromName(
              _preferences.getString(_themeKey),
            ),
            locale: _localeFromCode(_preferences.getString(_localeKey)),
          ),
        );

  static const String _themeKey = 'settings.themeMode';
  static const String _localeKey = 'settings.locale';

  final SharedPreferences _preferences;

  static Future<SettingsCubit> load() async {
    return SettingsCubit(await SharedPreferences.getInstance());
  }

  void setThemeMode(ThemeMode mode) {
    if (mode == state.themeMode) {
      return;
    }
    emit(state.copyWith(themeMode: mode));
    _preferences.setString(_themeKey, mode.name);
  }

  void setLocale(Locale locale) {
    if (locale == state.locale) {
      return;
    }
    emit(state.copyWith(locale: locale));
    _preferences.setString(_localeKey, locale.languageCode);
  }

  static ThemeMode _themeFromName(String? name) {
    return switch (name) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  static Locale? _localeFromCode(String? code) {
    if (code == null || code.isEmpty) {
      return null;
    }
    return Locale(code);
  }
}
