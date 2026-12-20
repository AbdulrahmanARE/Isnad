import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static const Color seedColor = Color(0xFF1B6B5A);

  static ThemeData get light => ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seedColor),
      );

  static ThemeData get dark => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seedColor,
          brightness: Brightness.dark,
        ),
      );
}
