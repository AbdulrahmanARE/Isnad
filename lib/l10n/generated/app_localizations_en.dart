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
  String get homeImportExam => 'Add exam';

  @override
  String get homeImportComingSoon => 'Import lands in the next step';

  @override
  String get importIssueInvalidJson => 'The text is not valid JSON.';

  @override
  String importIssueUnsupportedSchemaVersion(String version, String supported) {
    return 'Unsupported file version $version. This app reads version $supported.';
  }

  @override
  String get importIssueMissingExam => 'The file has no exam in it.';

  @override
  String get importIssueMissingTitle => 'The exam has no title.';

  @override
  String get importIssueMissingSubject => 'The exam has no subject.';

  @override
  String get importIssueEmptyQuestions => 'The exam has no questions.';

  @override
  String get importIssueQuestionNotObject =>
      'This question is not a valid object.';

  @override
  String importIssueFieldMissing(String field) {
    return 'The field $field is missing.';
  }

  @override
  String importIssueFieldWrongType(String field) {
    return 'The field $field has the wrong type.';
  }

  @override
  String importIssueFieldEmpty(String field) {
    return 'The field $field is empty.';
  }

  @override
  String importIssueDuplicateQuestionId(String id) {
    return 'Another question already uses the id $id.';
  }

  @override
  String importIssueDuplicateOptionId(String id) {
    return 'The option $id appears twice in this question.';
  }

  @override
  String get importIssueTooFewOptions =>
      'A question needs at least two options.';

  @override
  String get importIssueInvalidTrueFalseOptions =>
      'A true/false question needs two options with the ids true and false.';

  @override
  String get importIssueMissingCorrectAnswer => 'No correct answer is marked.';

  @override
  String importIssueCorrectAnswerNotInOptions(String id) {
    return 'The answer $id is not one of the question options.';
  }

  @override
  String get importIssueMissingExplanation =>
      'This question has no explanation.';

  @override
  String get importIssueUnsupportedAnswer =>
      'This answer is not backed by a source.';

  @override
  String importIssueUnknownSourceReference(String id) {
    return 'The source $id is not in the exam source list.';
  }

  @override
  String importIssueQuestionNumber(String number) {
    return 'Question $number';
  }

  @override
  String get importTitle => 'Add exam';

  @override
  String get importModeFile => 'From a file';

  @override
  String get importModePaste => 'Paste text';

  @override
  String get importPickFile => 'Choose a JSON file';

  @override
  String get importPasteLabel => 'JSON text';

  @override
  String get importPasteHint => 'Paste the exam here';

  @override
  String get importChecking => 'Checking…';

  @override
  String get importErrors => 'Errors';

  @override
  String get importWarnings => 'Warnings';

  @override
  String get importReady => 'The file is valid and ready to save';

  @override
  String get importSave => 'Save the exam';

  @override
  String get importSaved => 'The exam is saved';

  @override
  String importQuestionCount(int count) {
    return '$count questions';
  }

  @override
  String get importNoIssues => 'No problems found';

  @override
  String get importCopyPrompt => 'Copy the prompt';

  @override
  String get importPromptCopied =>
      'Prompt copied. Send it to the AI with your material, then import the file below.';

  @override
  String get promptTitle => 'The prompt';

  @override
  String get promptIntro => 'Before you copy, do these steps:';

  @override
  String get promptCopy => 'Copy';

  @override
  String get promptCopied => 'Copied';

  @override
  String get promptOutputLabel => 'How you want the result';

  @override
  String get promptOutputFile => 'A JSON file';

  @override
  String get promptOutputBlock => 'A copyable block';

  @override
  String get promptStep1 =>
      'Download the course files (slides, notes, the doctor\'s question files).';

  @override
  String get promptStep2 =>
      'Open an AI tool such as Gemini, ChatGPT or Instinct, upload the files together, then paste the prompt below and send it.';

  @override
  String get promptStep3 =>
      'Bring back the JSON file it gives you and paste it on the add exam screen.';

  @override
  String get navMyExams => 'My exams';

  @override
  String get navAddExam => 'Add exam';

  @override
  String get homeEmptyTitle => 'No exams yet';

  @override
  String get homeEmptyBody =>
      'Your first exam shows up here with its subject and questions.';

  @override
  String get navSettings => 'Settings';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get settingsThemeSystem => 'Match the phone';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguageArabic => 'عربي';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get examListError => 'Could not load your exams';

  @override
  String get examListRetry => 'Try again';

  @override
  String get examDetailTitle => 'Exam';

  @override
  String get examDetailNotFound => 'That exam is gone';

  @override
  String get examDetailExplanation => 'Explanation';

  @override
  String get examDetailSource => 'Source';

  @override
  String get examDetailEvidenceSupported => 'Supported by the source';

  @override
  String get examDetailEvidenceInferred => 'Inferred from the source';

  @override
  String get examDetailEvidenceNotFound => 'Not found in the source';

  @override
  String get runSettingsTitle => 'Exam settings';

  @override
  String get runSettingsIntro => 'Set the exam up before you start.';

  @override
  String get runTypeTitle => 'Question type';

  @override
  String get runTypeAll => 'All together';

  @override
  String get runTypeMcq => 'Multiple choice only';

  @override
  String get runTypeTf => 'True / false only';

  @override
  String get runOrderTitle => 'Question order';

  @override
  String get runOrderOriginal => 'Original order';

  @override
  String get runOrderRandom => 'Random';

  @override
  String get runOptionsOrderTitle => 'Option order';

  @override
  String get runOptionsOrderOriginal => 'Original order';

  @override
  String get runOptionsOrderRandom => 'Random';

  @override
  String get runCountTitle => 'How many questions';

  @override
  String get runAutoAdvanceSpeed => 'Speed';

  @override
  String runAutoAdvanceSeconds(String seconds) {
    return '${seconds}s';
  }

  @override
  String get runAutoAdvanceTitle => 'Auto-advance';

  @override
  String get runAutoAdvanceLabel => 'Move on when the answer is correct';

  @override
  String get runAutoAdvanceHint =>
      'A wrong or unanswered question waits for you';

  @override
  String get runStart => 'Start the exam';

  @override
  String runQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String runAnswered(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String get runHintShow => 'Show the hint';

  @override
  String get runHintHide => 'Hide the hint';

  @override
  String get runExplanation => 'Explanation';

  @override
  String get runPrevious => 'Previous';

  @override
  String get runNext => 'Next';

  @override
  String get runFinish => 'Finish';

  @override
  String get runGrid => 'Question grid';

  @override
  String get resultTitle => 'Result';

  @override
  String get resultPercent => 'Score';

  @override
  String get resultCorrect => 'Correct';

  @override
  String get resultWrong => 'Wrong';

  @override
  String get resultUnanswered => 'Unanswered';

  @override
  String get resultByType => 'How you did by question type';

  @override
  String get resultMcq => 'Multiple choice';

  @override
  String get resultTf => 'True / false';

  @override
  String get resultReviewWrong => 'Review the wrong answers';

  @override
  String get resultRestart => 'Run it again with the same settings';

  @override
  String runCountAll(int count) {
    return 'All ($count)';
  }

  @override
  String runCountValue(int count) {
    return '$count questions';
  }

  @override
  String get runReadAll => 'Read every question and answer';

  @override
  String get runResume => 'Continue the exam';

  @override
  String get runNoOpenAttempt => 'There is no open attempt to continue';

  @override
  String runLastScore(int percent) {
    return 'Last score: $percent%';
  }

  @override
  String get runResumeAction => 'Continue';

  @override
  String get runStartNew => 'Start over';

  @override
  String runResumeProgress(int answered, int total) {
    return '$answered of $total answered';
  }

  @override
  String get importNameLabel => 'Exam name';

  @override
  String get importNameHint => 'Name it so you recognise it';

  @override
  String get examMenuTooltip => 'Exam options';

  @override
  String get examMenuRename => 'Rename';

  @override
  String get examMenuDelete => 'Delete exam';

  @override
  String get examRenameTitle => 'New name';

  @override
  String get examRenameSave => 'Save';

  @override
  String get examDeleteTitle => 'Delete this exam?';

  @override
  String examDeleteBody(String title) {
    return '$title goes away with all of its attempts, and it cannot be undone.';
  }

  @override
  String get examDeleteConfirm => 'Delete';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get navStats => 'Stats';

  @override
  String get statsAverage => 'Your average';

  @override
  String get statsAttempts => 'Attempts';

  @override
  String get statsAnswered => 'Questions solved';

  @override
  String get statsBest => 'Best score';

  @override
  String get statsBySubject => 'By subject';

  @override
  String get statsNoSubject => 'No subject';

  @override
  String statsSubjectLine(int attempts, int best, int correct, int answered) {
    return '$attempts attempts · best $best% · $correct of $answered right';
  }

  @override
  String get statsEmptyTitle => 'No exams solved yet';

  @override
  String get statsEmptyBody =>
      'Finish an exam and your score, average and progress per subject show up here.';

  @override
  String get examFilterAll => 'All';

  @override
  String get examFilterEmpty => 'No exams in this subject yet';

  @override
  String get historyTitle => 'Attempt history';

  @override
  String get historyEmpty => 'No attempts for this exam yet';

  @override
  String historyScoreLine(int correct, int total) {
    return '$correct of $total right';
  }

  @override
  String get subjectsTitle => 'Subjects';

  @override
  String get subjectsIntro =>
      'Your subjects. Every exam you add picks from this list, so one subject keeps one name.';

  @override
  String get subjectsEmpty => 'No subjects yet. Add the first one below.';

  @override
  String get subjectsAdd => 'Add a subject';

  @override
  String get subjectsNameTitle => 'Subject name';

  @override
  String get subjectsNameLabel => 'Subject name';

  @override
  String subjectsDeleteBody(String name) {
    return '$name is removed from your subject list.';
  }

  @override
  String get subjectsDeleteBlockedTitle => 'It cannot be deleted';

  @override
  String subjectsDeleteBlockedBody(String name, int count) {
    return '$name still has $count exams. Delete those exams or move them to another subject first.';
  }

  @override
  String get settingsSubjects => 'Subjects';

  @override
  String get importSubjectLabel => 'Subject';

  @override
  String get settingsSubjectsHint =>
      'The subjects you pick from when you add an exam';

  @override
  String get importSubjectNone =>
      'You have no subjects yet. Add one in settings first.';

  @override
  String get importSubjectManage => 'Open subjects';

  @override
  String importSubjectFromFile(String name) {
    return 'Subject in the file: $name';
  }

  @override
  String get importSubjectRequired => 'Pick a subject before saving.';

  @override
  String get settingsCredit => 'AbdulrahmanARE ®';

  @override
  String resultDuration(String duration) {
    return 'Time: $duration';
  }

  @override
  String get importPromptStep => '1. The prompt';

  @override
  String get importImportStep => '2. Import the exam';

  @override
  String get importPromptHint =>
      'Copy the prompt and send it to an AI with your material; it hands you a JSON file back.';

  @override
  String get importPromptOpen => 'See the whole prompt';
}
