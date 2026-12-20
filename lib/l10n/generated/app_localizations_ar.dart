// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'إسناد';

  @override
  String get homeTagline => 'امتحانات من مصادرك، وكل إجابة وراها دليل.';

  @override
  String get homeImportExam => 'استورد امتحان';

  @override
  String get homeImportComingSoon => 'الاستيراد هيتبني في الخطوة الجاية';

  @override
  String get importIssueInvalidJson => 'النص ده مش JSON صالح.';

  @override
  String importIssueUnsupportedSchemaVersion(String version, String supported) {
    return 'نسخة الملف $version غير مدعومة. التطبيق بيقرأ نسخة $supported.';
  }

  @override
  String get importIssueMissingExam => 'الملف مفيهوش امتحان.';

  @override
  String get importIssueMissingTitle => 'الامتحان مفيهوش عنوان.';

  @override
  String get importIssueMissingSubject => 'الامتحان مفيهوش مادة.';

  @override
  String get importIssueEmptyQuestions => 'الامتحان مفيهوش أي سؤال.';

  @override
  String get importIssueQuestionNotObject => 'السؤال ده مش object صالح.';

  @override
  String importIssueFieldMissing(String field) {
    return 'الحقل $field ناقص.';
  }

  @override
  String importIssueFieldWrongType(String field) {
    return 'الحقل $field نوعه غلط.';
  }

  @override
  String importIssueFieldEmpty(String field) {
    return 'الحقل $field فاضي.';
  }

  @override
  String importIssueDuplicateQuestionId(String id) {
    return 'فيه سؤال تاني بنفس المعرف $id.';
  }

  @override
  String importIssueDuplicateOptionId(String id) {
    return 'الاختيار $id متكرر جوه نفس السؤال.';
  }

  @override
  String get importIssueTooFewOptions =>
      'السؤال لازم يكون فيه اختيارين على الأقل.';

  @override
  String get importIssueInvalidTrueFalseOptions =>
      'سؤال صح/غلط لازم يكون فيه اختيارين بمعرفين true و false.';

  @override
  String get importIssueMissingCorrectAnswer => 'مفيش إجابة صحيحة محددة.';

  @override
  String importIssueCorrectAnswerNotInOptions(String id) {
    return 'الإجابة $id مش موجودة في اختيارات السؤال.';
  }

  @override
  String get importIssueMissingExplanation => 'السؤال ده مفيهوش شرح.';

  @override
  String get importIssueUnsupportedAnswer => 'الإجابة دي مش مدعومة بمصدر.';

  @override
  String importIssueUnknownSourceReference(String id) {
    return 'المرجع $id مش موجود في قائمة مصادر الامتحان.';
  }

  @override
  String importIssueQuestionNumber(String number) {
    return 'سؤال $number';
  }
}
