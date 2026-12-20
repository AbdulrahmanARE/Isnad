// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Isnad';

  @override
  String get homeTagline =>
      'Exams from your own material, with a source behind every answer.';

  @override
  String get homeImportExam => 'Import an exam';

  @override
  String get homeImportComingSoon => 'Import lands in the next step';
}
