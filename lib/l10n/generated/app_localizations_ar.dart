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
  String get homeImportExam => 'ضيف امتحان';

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

  @override
  String get importTitle => 'ضيف امتحان';

  @override
  String get importModeFile => 'من ملف';

  @override
  String get importModePaste => 'لصق نص';

  @override
  String get importPickFile => 'اختار ملف JSON';

  @override
  String get importPasteLabel => 'نص الـJSON';

  @override
  String get importPasteHint => 'الصق الامتحان هنا';

  @override
  String get importChecking => 'بيتحقق...';

  @override
  String get importErrors => 'أخطاء';

  @override
  String get importWarnings => 'تحذيرات';

  @override
  String get importReady => 'الملف سليم وجاهز للحفظ';

  @override
  String get importSave => 'احفظ الامتحان';

  @override
  String get importSaved => 'الامتحان اتحفظ';

  @override
  String importQuestionCount(int count) {
    return '$count سؤال';
  }

  @override
  String get importNoIssues => 'مفيش أي مشاكل';

  @override
  String get importCopyPrompt => 'انسخ الـPrompt';

  @override
  String get importPromptCopied =>
      'البرومبت اتنسخ. ابعته للـ AI مع مادتك، وبعدين استورد الملف من تحت.';

  @override
  String get promptTitle => 'البرومبت';

  @override
  String get promptIntro => 'قبل ما تنسخ، اعمل الخطوات دي:';

  @override
  String get promptCopy => 'انسخ';

  @override
  String get promptCopied => 'اتنسخ';

  @override
  String get promptOutputLabel => 'عايز الناتج إزاي';

  @override
  String get promptOutputFile => 'ملف JSON';

  @override
  String get promptOutputBlock => 'بلوك قابل للنسخ';

  @override
  String get promptStep1 =>
      'نزّل ملفات المادة (السلايدات والملزمة وملفات أسئلة الدكتور).';

  @override
  String get promptStep2 =>
      'افتح أداة AI زي Gemini أو ChatGPT أو Instinct، ارفع الملفات مع بعض، وبعدين الصق البرومبت اللي تحت وابعته.';

  @override
  String get promptStep3 =>
      'خد ملف الـ JSON اللي هيرجعلك والزقه في شاشة ضيف امتحان.';

  @override
  String get navMyExams => 'امتحاناتي';

  @override
  String get navAddExam => 'ضيف امتحان';

  @override
  String get homeEmptyTitle => 'لسه مفيش امتحانات';

  @override
  String get homeEmptyBody => 'أول ما تضيف امتحان هيظهر هنا مع مواده وأسئلته.';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get settingsThemeSystem => 'زي الجهاز';

  @override
  String get settingsThemeLight => 'فاتح';

  @override
  String get settingsThemeDark => 'غامق';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguageArabic => 'عربي';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get examListError => 'معرفتش أحمّل الامتحانات';

  @override
  String get examListRetry => 'جرب تاني';

  @override
  String get examDetailTitle => 'الامتحان';

  @override
  String get examDetailNotFound => 'الامتحان مش موجود';

  @override
  String get examDetailExplanation => 'الشرح';

  @override
  String get examDetailSource => 'المصدر';

  @override
  String get examDetailEvidenceSupported => 'مدعوم بالمصدر';

  @override
  String get examDetailEvidenceInferred => 'مستنتج من المصدر';

  @override
  String get examDetailEvidenceNotFound => 'مش موجود في المصدر';

  @override
  String get runSettingsTitle => 'إعداد الامتحان';

  @override
  String get runSettingsIntro => 'اضبط الامتحان قبل ما تبدأ.';

  @override
  String get runTypeTitle => 'نوع الأسئلة';

  @override
  String get runTypeAll => 'الكل مع بعض';

  @override
  String get runTypeMcq => 'أسئلة MCQ بس';

  @override
  String get runTypeTf => 'أسئلة صح وغلط بس';

  @override
  String get runOrderTitle => 'ترتيب الأسئلة';

  @override
  String get runOrderOriginal => 'بالترتيب الأصلي';

  @override
  String get runOrderRandom => 'عشوائي';

  @override
  String get runOptionsOrderTitle => 'ترتيب الاختيارات';

  @override
  String get runOptionsOrderOriginal => 'بالترتيب الأصلي';

  @override
  String get runOptionsOrderRandom => 'عشوائي';

  @override
  String get runCountTitle => 'عدد الأسئلة';

  @override
  String get runAutoAdvanceSpeed => 'السرعة';

  @override
  String runAutoAdvanceSeconds(String seconds) {
    return '$seconds ث';
  }

  @override
  String get runAutoAdvanceTitle => 'الانتقال التلقائي';

  @override
  String get runAutoAdvanceLabel => 'انتقل للسؤال التالي لما الإجابة تبقى صح';

  @override
  String get runAutoAdvanceHint =>
      'لو الإجابة غلط أو ما جاوبتش، الشاشة بتستنى ضغطتك';

  @override
  String get runStart => 'ابدأ الامتحان';

  @override
  String runQuestionOf(int current, int total) {
    return 'سؤال $current من $total';
  }

  @override
  String runAnswered(int answered, int total) {
    return 'تمت الإجابة على $answered من $total';
  }

  @override
  String get runHintShow => 'عرض التلميح';

  @override
  String get runHintHide => 'إخفاء التلميح';

  @override
  String get runExplanation => 'الشرح';

  @override
  String get runPrevious => 'السابق';

  @override
  String get runNext => 'التالي';

  @override
  String get runFinish => 'إنهاء الامتحان';

  @override
  String get runGrid => 'شبكة الأسئلة';

  @override
  String get resultTitle => 'النتيجة';

  @override
  String get resultPercent => 'النسبة المئوية';

  @override
  String get resultCorrect => 'صح';

  @override
  String get resultWrong => 'غلط';

  @override
  String get resultUnanswered => 'ما اتحلتش';

  @override
  String get resultByType => 'الأداء حسب نوع الأسئلة';

  @override
  String get resultMcq => 'أسئلة MCQ';

  @override
  String get resultTf => 'أسئلة صح وغلط';

  @override
  String get resultReviewWrong => 'مراجعة الأسئلة الخاطئة';

  @override
  String get resultRestart => 'إعادة الامتحان بنفس الإعدادات';

  @override
  String runCountAll(int count) {
    return 'الكل ($count)';
  }

  @override
  String runCountValue(int count) {
    return '$count سؤال';
  }

  @override
  String get runReadAll => 'اعرض كل الأسئلة والإجابات';

  @override
  String get runResume => 'كمل الامتحان';

  @override
  String get runNoOpenAttempt => 'مفيش امتحان مفتوح تكملّه';

  @override
  String runLastScore(int percent) {
    return 'آخر نتيجة: $percent%';
  }

  @override
  String get runResumeAction => 'كمل';

  @override
  String get runStartNew => 'ابدأ من الأول';

  @override
  String runResumeProgress(int answered, int total) {
    return 'جاوبت $answered من $total';
  }

  @override
  String get importNameLabel => 'اسم الامتحان';

  @override
  String get importNameHint => 'سمّيه باسم تعرفه بيه';

  @override
  String get examMenuTooltip => 'خيارات الامتحان';

  @override
  String get examMenuRename => 'إعادة تسمية';

  @override
  String get examMenuDelete => 'حذف الامتحان';

  @override
  String get examRenameTitle => 'الاسم الجديد';

  @override
  String get examRenameSave => 'احفظ';

  @override
  String get examDeleteTitle => 'تحذف الامتحان؟';

  @override
  String examDeleteBody(String title) {
    return '$title هيتشال هو وكل محاولاته، ومش هينفع ترجعه.';
  }

  @override
  String get examDeleteConfirm => 'احذف';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get navStats => 'الإحصائيات';

  @override
  String get statsAverage => 'متوسط نتايجك';

  @override
  String get statsAttempts => 'محاولة';

  @override
  String get statsAnswered => 'سؤال محلول';

  @override
  String get statsBest => 'أحسن نتيجة';

  @override
  String get statsBySubject => 'بالمواد';

  @override
  String get statsNoSubject => 'من غير مادة';

  @override
  String statsSubjectLine(int attempts, int best, int correct, int answered) {
    return '$attempts محاولة · أحسن $best% · $correct من $answered صح';
  }

  @override
  String get statsEmptyTitle => 'لسه ماعملتش أي امتحان';

  @override
  String get statsEmptyBody =>
      'أول ما تخلص امتحان هتلاقي هنا نسبتك ومتوسطك وتقدمك في كل مادة.';

  @override
  String get examFilterAll => 'الكل';

  @override
  String get examFilterEmpty => 'مفيش امتحانات في المادة دي';

  @override
  String get historyTitle => 'سجل المحاولات';

  @override
  String get historyEmpty => 'لسه ماعملتش محاولة في الامتحان ده';

  @override
  String historyScoreLine(int correct, int total) {
    return '$correct من $total صح';
  }

  @override
  String get subjectsTitle => 'المواد';

  @override
  String get subjectsIntro =>
      'المواد اللي عندك. أي امتحان تضيفه بيختار من القائمة دي، فأسماء المواد بتفضل موحدة.';

  @override
  String get subjectsEmpty => 'لسه مفيش مواد. ضيف أول مادة من تحت.';

  @override
  String get subjectsAdd => 'ضيف مادة';

  @override
  String get subjectsNameTitle => 'اسم المادة';

  @override
  String get subjectsNameLabel => 'اسم المادة';

  @override
  String subjectsDeleteBody(String name) {
    return '$name هتتشال من قايمة المواد.';
  }

  @override
  String get subjectsDeleteBlockedTitle => 'مش هينفع تحذفها';

  @override
  String subjectsDeleteBlockedBody(String name, int count) {
    return '$name فيها $count امتحان. احذف الامتحانات الأول أو غيّر مادتها.';
  }

  @override
  String get settingsSubjects => 'المواد';

  @override
  String get importSubjectLabel => 'المادة';

  @override
  String get settingsSubjectsHint =>
      'قايمة المواد اللي بتختار منها وقت إضافة امتحان';

  @override
  String get importSubjectNone =>
      'لسه مفيش مواد عندك. ضيف مادة من الإعدادات الأول.';

  @override
  String get importSubjectManage => 'افتح المواد';

  @override
  String importSubjectFromFile(String name) {
    return 'المادة في الملف: $name';
  }

  @override
  String get importSubjectRequired => 'اختار المادة الأول عشان تحفظ.';

  @override
  String get settingsCredit => 'AbdulrahmanARE ®';

  @override
  String resultDuration(String duration) {
    return 'الوقت: $duration';
  }

  @override
  String get importPromptStep => '١. البرومبت';

  @override
  String get importImportStep => '٢. استورد الامتحان';

  @override
  String get importPromptHint =>
      'انسخ البرومبت وابعته للـ AI مع مادتك، وهو بيرجعلك ملف JSON.';

  @override
  String get importPromptOpen => 'شوف البرومبت كامل';
}
