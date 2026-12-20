import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// The two things the user can choose for the whole app: how it looks and
/// which language it speaks.
class SettingsState extends Equatable {
  const SettingsState({
    required this.themeMode,
    required this.locale,
  });

  final ThemeMode themeMode;

  /// Null means "follow the phone", which is the default before the user picks.
  final Locale? locale;

  SettingsState copyWith({
    ThemeMode? themeMode,
    Locale? locale,
  }) {
    return SettingsState(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
    );
  }

  @override
  List<Object?> get props => <Object?>[themeMode, locale];
}
