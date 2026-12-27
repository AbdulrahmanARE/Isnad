import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Isnad'**
  String get appTitle;

  /// No description provided for @homeTagline.
  ///
  /// In en, this message translates to:
  /// **'Exams from your own material, with a source behind every answer.'**
  String get homeTagline;

  /// No description provided for @homeImportExam.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get homeImportExam;

  /// No description provided for @homeImportComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Import lands in the next step'**
  String get homeImportComingSoon;

  /// No description provided for @importIssueInvalidJson.
  ///
  /// In en, this message translates to:
  /// **'The text is not valid JSON.'**
  String get importIssueInvalidJson;

  /// No description provided for @importIssueUnsupportedSchemaVersion.
  ///
  /// In en, this message translates to:
  /// **'Unsupported file version {version}. This app reads version {supported}.'**
  String importIssueUnsupportedSchemaVersion(String version, String supported);

  /// No description provided for @importIssueMissingExam.
  ///
  /// In en, this message translates to:
  /// **'The file has no exam in it.'**
  String get importIssueMissingExam;

  /// No description provided for @importIssueMissingTitle.
  ///
  /// In en, this message translates to:
  /// **'The exam has no title.'**
  String get importIssueMissingTitle;

  /// No description provided for @importIssueMissingSubject.
  ///
  /// In en, this message translates to:
  /// **'The exam has no subject.'**
  String get importIssueMissingSubject;

  /// No description provided for @importIssueEmptyQuestions.
  ///
  /// In en, this message translates to:
  /// **'The exam has no questions.'**
  String get importIssueEmptyQuestions;

  /// No description provided for @importIssueQuestionNotObject.
  ///
  /// In en, this message translates to:
  /// **'This question is not a valid object.'**
  String get importIssueQuestionNotObject;

  /// No description provided for @importIssueFieldMissing.
  ///
  /// In en, this message translates to:
  /// **'The field {field} is missing.'**
  String importIssueFieldMissing(String field);

  /// No description provided for @importIssueFieldWrongType.
  ///
  /// In en, this message translates to:
  /// **'The field {field} has the wrong type.'**
  String importIssueFieldWrongType(String field);

  /// No description provided for @importIssueFieldEmpty.
  ///
  /// In en, this message translates to:
  /// **'The field {field} is empty.'**
  String importIssueFieldEmpty(String field);

  /// No description provided for @importIssueDuplicateQuestionId.
  ///
  /// In en, this message translates to:
  /// **'Another question already uses the id {id}.'**
  String importIssueDuplicateQuestionId(String id);

  /// No description provided for @importIssueDuplicateOptionId.
  ///
  /// In en, this message translates to:
  /// **'The option {id} appears twice in this question.'**
  String importIssueDuplicateOptionId(String id);

  /// No description provided for @importIssueTooFewOptions.
  ///
  /// In en, this message translates to:
  /// **'A question needs at least two options.'**
  String get importIssueTooFewOptions;

  /// No description provided for @importIssueInvalidTrueFalseOptions.
  ///
  /// In en, this message translates to:
  /// **'A true/false question needs two options with the ids true and false.'**
  String get importIssueInvalidTrueFalseOptions;

  /// No description provided for @importIssueMissingCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'No correct answer is marked.'**
  String get importIssueMissingCorrectAnswer;

  /// No description provided for @importIssueCorrectAnswerNotInOptions.
  ///
  /// In en, this message translates to:
  /// **'The answer {id} is not one of the question options.'**
  String importIssueCorrectAnswerNotInOptions(String id);

  /// No description provided for @importIssueMissingExplanation.
  ///
  /// In en, this message translates to:
  /// **'This question has no explanation.'**
  String get importIssueMissingExplanation;

  /// No description provided for @importIssueUnsupportedAnswer.
  ///
  /// In en, this message translates to:
  /// **'This answer is not backed by a source.'**
  String get importIssueUnsupportedAnswer;

  /// No description provided for @importIssueUnknownSourceReference.
  ///
  /// In en, this message translates to:
  /// **'The source {id} is not in the exam source list.'**
  String importIssueUnknownSourceReference(String id);

  /// No description provided for @importIssueQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String importIssueQuestionNumber(String number);

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get importTitle;

  /// No description provided for @importModeFile.
  ///
  /// In en, this message translates to:
  /// **'From a file'**
  String get importModeFile;

  /// No description provided for @importModePaste.
  ///
  /// In en, this message translates to:
  /// **'Paste text'**
  String get importModePaste;

  /// No description provided for @importPickFile.
  ///
  /// In en, this message translates to:
  /// **'Choose a JSON file'**
  String get importPickFile;

  /// No description provided for @importPasteLabel.
  ///
  /// In en, this message translates to:
  /// **'JSON text'**
  String get importPasteLabel;

  /// No description provided for @importPasteHint.
  ///
  /// In en, this message translates to:
  /// **'Paste the exam here'**
  String get importPasteHint;

  /// No description provided for @importChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get importChecking;

  /// No description provided for @importErrors.
  ///
  /// In en, this message translates to:
  /// **'Errors'**
  String get importErrors;

  /// No description provided for @importWarnings.
  ///
  /// In en, this message translates to:
  /// **'Warnings'**
  String get importWarnings;

  /// No description provided for @importReady.
  ///
  /// In en, this message translates to:
  /// **'The file is valid and ready to save'**
  String get importReady;

  /// No description provided for @importSave.
  ///
  /// In en, this message translates to:
  /// **'Save the exam'**
  String get importSave;

  /// No description provided for @importSaved.
  ///
  /// In en, this message translates to:
  /// **'The exam is saved'**
  String get importSaved;

  /// No description provided for @importQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String importQuestionCount(int count);

  /// No description provided for @importNoIssues.
  ///
  /// In en, this message translates to:
  /// **'No problems found'**
  String get importNoIssues;

  /// No description provided for @importCopyPrompt.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt'**
  String get importCopyPrompt;

  /// No description provided for @importPromptCopied.
  ///
  /// In en, this message translates to:
  /// **'Prompt copied. Send it to the AI with your material, then import the file below.'**
  String get importPromptCopied;

  /// No description provided for @promptTitle.
  ///
  /// In en, this message translates to:
  /// **'The prompt'**
  String get promptTitle;

  /// No description provided for @promptIntro.
  ///
  /// In en, this message translates to:
  /// **'Before you copy, do these steps:'**
  String get promptIntro;

  /// No description provided for @promptCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get promptCopy;

  /// No description provided for @promptCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get promptCopied;

  /// No description provided for @promptOutputLabel.
  ///
  /// In en, this message translates to:
  /// **'How you want the result'**
  String get promptOutputLabel;

  /// No description provided for @promptOutputFile.
  ///
  /// In en, this message translates to:
  /// **'A JSON file'**
  String get promptOutputFile;

  /// No description provided for @promptOutputBlock.
  ///
  /// In en, this message translates to:
  /// **'A copyable block'**
  String get promptOutputBlock;

  /// No description provided for @promptStep1.
  ///
  /// In en, this message translates to:
  /// **'Download the course files (slides, notes, the doctor\'s question files).'**
  String get promptStep1;

  /// No description provided for @promptStep2.
  ///
  /// In en, this message translates to:
  /// **'Open an AI tool such as Gemini, ChatGPT or Instinct, upload the files together, then paste the prompt below and send it.'**
  String get promptStep2;

  /// No description provided for @promptStep3.
  ///
  /// In en, this message translates to:
  /// **'Bring back the JSON file it gives you and paste it on the add exam screen.'**
  String get promptStep3;

  /// No description provided for @navMyExams.
  ///
  /// In en, this message translates to:
  /// **'My exams'**
  String get navMyExams;

  /// No description provided for @navAddExam.
  ///
  /// In en, this message translates to:
  /// **'Add exam'**
  String get navAddExam;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exams yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Your first exam shows up here with its subject and questions.'**
  String get homeEmptyBody;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsTheme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsTheme;

  /// No description provided for @settingsThemeSystem.
  ///
  /// In en, this message translates to:
  /// **'Match the phone'**
  String get settingsThemeSystem;

  /// No description provided for @settingsThemeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// No description provided for @settingsThemeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageArabic.
  ///
  /// In en, this message translates to:
  /// **'عربي'**
  String get settingsLanguageArabic;

  /// No description provided for @settingsLanguageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// No description provided for @examListError.
  ///
  /// In en, this message translates to:
  /// **'Could not load your exams'**
  String get examListError;

  /// No description provided for @examListRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get examListRetry;

  /// No description provided for @examDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get examDetailTitle;

  /// No description provided for @examDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'That exam is gone'**
  String get examDetailNotFound;

  /// No description provided for @examDetailExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get examDetailExplanation;

  /// No description provided for @examDetailSource.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get examDetailSource;

  /// No description provided for @examDetailEvidenceSupported.
  ///
  /// In en, this message translates to:
  /// **'Supported by the source'**
  String get examDetailEvidenceSupported;

  /// No description provided for @examDetailEvidenceInferred.
  ///
  /// In en, this message translates to:
  /// **'Inferred from the source'**
  String get examDetailEvidenceInferred;

  /// No description provided for @examDetailEvidenceNotFound.
  ///
  /// In en, this message translates to:
  /// **'Not found in the source'**
  String get examDetailEvidenceNotFound;

  /// No description provided for @runSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam settings'**
  String get runSettingsTitle;

  /// No description provided for @runSettingsIntro.
  ///
  /// In en, this message translates to:
  /// **'Set the exam up before you start.'**
  String get runSettingsIntro;

  /// No description provided for @runTypeTitle.
  ///
  /// In en, this message translates to:
  /// **'Question type'**
  String get runTypeTitle;

  /// No description provided for @runTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All together'**
  String get runTypeAll;

  /// No description provided for @runTypeMcq.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice only'**
  String get runTypeMcq;

  /// No description provided for @runTypeTf.
  ///
  /// In en, this message translates to:
  /// **'True / false only'**
  String get runTypeTf;

  /// No description provided for @runOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Question order'**
  String get runOrderTitle;

  /// No description provided for @runOrderOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original order'**
  String get runOrderOriginal;

  /// No description provided for @runOrderRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get runOrderRandom;

  /// No description provided for @runOptionsOrderTitle.
  ///
  /// In en, this message translates to:
  /// **'Option order'**
  String get runOptionsOrderTitle;

  /// No description provided for @runOptionsOrderOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original order'**
  String get runOptionsOrderOriginal;

  /// No description provided for @runOptionsOrderRandom.
  ///
  /// In en, this message translates to:
  /// **'Random'**
  String get runOptionsOrderRandom;

  /// No description provided for @runCountTitle.
  ///
  /// In en, this message translates to:
  /// **'How many questions'**
  String get runCountTitle;

  /// No description provided for @runAutoAdvanceSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get runAutoAdvanceSpeed;

  /// No description provided for @runAutoAdvanceSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String runAutoAdvanceSeconds(String seconds);

  /// No description provided for @runAutoAdvanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Auto-advance'**
  String get runAutoAdvanceTitle;

  /// No description provided for @runAutoAdvanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Move on when the answer is correct'**
  String get runAutoAdvanceLabel;

  /// No description provided for @runAutoAdvanceHint.
  ///
  /// In en, this message translates to:
  /// **'A wrong or unanswered question waits for you'**
  String get runAutoAdvanceHint;

  /// No description provided for @runStart.
  ///
  /// In en, this message translates to:
  /// **'Start the exam'**
  String get runStart;

  /// No description provided for @runQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String runQuestionOf(int current, int total);

  /// No description provided for @runAnswered.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String runAnswered(int answered, int total);

  /// No description provided for @runHintShow.
  ///
  /// In en, this message translates to:
  /// **'Show the hint'**
  String get runHintShow;

  /// No description provided for @runHintHide.
  ///
  /// In en, this message translates to:
  /// **'Hide the hint'**
  String get runHintHide;

  /// No description provided for @runExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get runExplanation;

  /// No description provided for @runPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get runPrevious;

  /// No description provided for @runNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get runNext;

  /// No description provided for @runFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get runFinish;

  /// No description provided for @runGrid.
  ///
  /// In en, this message translates to:
  /// **'Question grid'**
  String get runGrid;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get resultTitle;

  /// No description provided for @resultPercent.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get resultPercent;

  /// No description provided for @resultCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get resultCorrect;

  /// No description provided for @resultWrong.
  ///
  /// In en, this message translates to:
  /// **'Wrong'**
  String get resultWrong;

  /// No description provided for @resultUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get resultUnanswered;

  /// No description provided for @resultByType.
  ///
  /// In en, this message translates to:
  /// **'How you did by question type'**
  String get resultByType;

  /// No description provided for @resultMcq.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get resultMcq;

  /// No description provided for @resultTf.
  ///
  /// In en, this message translates to:
  /// **'True / false'**
  String get resultTf;

  /// No description provided for @resultReviewWrong.
  ///
  /// In en, this message translates to:
  /// **'Review the wrong answers'**
  String get resultReviewWrong;

  /// No description provided for @resultRestart.
  ///
  /// In en, this message translates to:
  /// **'Run it again with the same settings'**
  String get resultRestart;

  /// No description provided for @runCountAll.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String runCountAll(int count);

  /// No description provided for @runCountValue.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String runCountValue(int count);

  /// No description provided for @runReadAll.
  ///
  /// In en, this message translates to:
  /// **'Read every question and answer'**
  String get runReadAll;

  /// No description provided for @runResume.
  ///
  /// In en, this message translates to:
  /// **'Continue the exam'**
  String get runResume;

  /// No description provided for @runNoOpenAttempt.
  ///
  /// In en, this message translates to:
  /// **'There is no open attempt to continue'**
  String get runNoOpenAttempt;

  /// No description provided for @runLastScore.
  ///
  /// In en, this message translates to:
  /// **'Last score: {percent}%'**
  String runLastScore(int percent);

  /// No description provided for @runResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get runResumeAction;

  /// No description provided for @runStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get runStartNew;

  /// No description provided for @runResumeProgress.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String runResumeProgress(int answered, int total);

  /// No description provided for @importNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Exam name'**
  String get importNameLabel;

  /// No description provided for @importNameHint.
  ///
  /// In en, this message translates to:
  /// **'Name it so you recognise it'**
  String get importNameHint;

  /// No description provided for @examMenuTooltip.
  ///
  /// In en, this message translates to:
  /// **'Exam options'**
  String get examMenuTooltip;

  /// No description provided for @examMenuRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get examMenuRename;

  /// No description provided for @examMenuDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete exam'**
  String get examMenuDelete;

  /// No description provided for @examRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'New name'**
  String get examRenameTitle;

  /// No description provided for @examRenameSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get examRenameSave;

  /// No description provided for @examDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this exam?'**
  String get examDeleteTitle;

  /// No description provided for @examDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{title} goes away with all of its attempts, and it cannot be undone.'**
  String examDeleteBody(String title);

  /// No description provided for @examDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get examDeleteConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @navStats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get navStats;

  /// No description provided for @statsAverage.
  ///
  /// In en, this message translates to:
  /// **'Your average'**
  String get statsAverage;

  /// No description provided for @statsAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get statsAttempts;

  /// No description provided for @statsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Questions solved'**
  String get statsAnswered;

  /// No description provided for @statsBest.
  ///
  /// In en, this message translates to:
  /// **'Best score'**
  String get statsBest;

  /// No description provided for @statsBySubject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get statsBySubject;

  /// No description provided for @statsNoSubject.
  ///
  /// In en, this message translates to:
  /// **'No subject'**
  String get statsNoSubject;

  /// No description provided for @statsSubjectLine.
  ///
  /// In en, this message translates to:
  /// **'{attempts} attempts · best {best}% · {correct} of {answered} right'**
  String statsSubjectLine(int attempts, int best, int correct, int answered);

  /// No description provided for @statsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No exams solved yet'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Finish an exam and your score, average and progress per subject show up here.'**
  String get statsEmptyBody;

  /// No description provided for @examFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get examFilterAll;

  /// No description provided for @examFilterEmpty.
  ///
  /// In en, this message translates to:
  /// **'No exams in this subject yet'**
  String get examFilterEmpty;

  /// No description provided for @historyTitle.
  ///
  /// In en, this message translates to:
  /// **'Attempt history'**
  String get historyTitle;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No attempts for this exam yet'**
  String get historyEmpty;

  /// No description provided for @historyScoreLine.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} right'**
  String historyScoreLine(int correct, int total);

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectsTitle;

  /// No description provided for @subjectsIntro.
  ///
  /// In en, this message translates to:
  /// **'Your subjects. Every exam you add picks from this list, so one subject keeps one name.'**
  String get subjectsIntro;

  /// No description provided for @subjectsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No subjects yet. Add the first one below.'**
  String get subjectsEmpty;

  /// No description provided for @subjectsAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a subject'**
  String get subjectsAdd;

  /// No description provided for @subjectsNameTitle.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get subjectsNameTitle;

  /// No description provided for @subjectsNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject name'**
  String get subjectsNameLabel;

  /// No description provided for @subjectsDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{name} is removed from your subject list.'**
  String subjectsDeleteBody(String name);

  /// No description provided for @subjectsDeleteBlockedTitle.
  ///
  /// In en, this message translates to:
  /// **'It cannot be deleted'**
  String get subjectsDeleteBlockedTitle;

  /// No description provided for @subjectsDeleteBlockedBody.
  ///
  /// In en, this message translates to:
  /// **'{name} still has {count} exams. Delete those exams or move them to another subject first.'**
  String subjectsDeleteBlockedBody(String name, int count);

  /// No description provided for @settingsSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get settingsSubjects;

  /// No description provided for @importSubjectLabel.
  ///
  /// In en, this message translates to:
  /// **'Subject'**
  String get importSubjectLabel;

  /// No description provided for @settingsSubjectsHint.
  ///
  /// In en, this message translates to:
  /// **'The subjects you pick from when you add an exam'**
  String get settingsSubjectsHint;

  /// No description provided for @importSubjectNone.
  ///
  /// In en, this message translates to:
  /// **'You have no subjects yet. Add one in settings first.'**
  String get importSubjectNone;

  /// No description provided for @importSubjectManage.
  ///
  /// In en, this message translates to:
  /// **'Open subjects'**
  String get importSubjectManage;

  /// No description provided for @importSubjectFromFile.
  ///
  /// In en, this message translates to:
  /// **'Subject in the file: {name}'**
  String importSubjectFromFile(String name);

  /// No description provided for @importSubjectRequired.
  ///
  /// In en, this message translates to:
  /// **'Pick a subject before saving.'**
  String get importSubjectRequired;

  /// No description provided for @settingsCredit.
  ///
  /// In en, this message translates to:
  /// **'AbdulrahmanARE ®'**
  String get settingsCredit;

  /// No description provided for @resultDuration.
  ///
  /// In en, this message translates to:
  /// **'Time: {duration}'**
  String resultDuration(String duration);

  /// No description provided for @importPromptStep.
  ///
  /// In en, this message translates to:
  /// **'1. The prompt'**
  String get importPromptStep;

  /// No description provided for @importImportStep.
  ///
  /// In en, this message translates to:
  /// **'2. Import the exam'**
  String get importImportStep;

  /// No description provided for @importPromptHint.
  ///
  /// In en, this message translates to:
  /// **'Copy the prompt and send it to an AI with your material; it hands you a JSON file back.'**
  String get importPromptHint;

  /// No description provided for @importPromptOpen.
  ///
  /// In en, this message translates to:
  /// **'See the whole prompt'**
  String get importPromptOpen;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
