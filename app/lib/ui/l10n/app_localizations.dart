import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ne.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
    Locale('en'),
    Locale('it'),
    Locale('ne'),
  ];

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'Patente Italiano'**
  String get appTitle;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get navReview;

  /// No description provided for @navDictionary.
  ///
  /// In en, this message translates to:
  /// **'Dictionary'**
  String get navDictionary;

  /// No description provided for @navExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get navExam;

  /// No description provided for @navProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navSettingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettingsTooltip;

  /// No description provided for @navDueBadgeSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card due for review} other{{count} cards due for review}}'**
  String navDueBadgeSemantics(int count);

  /// No description provided for @draftBadgeLabel.
  ///
  /// In en, this message translates to:
  /// **'Draft – not reviewed'**
  String get draftBadgeLabel;

  /// No description provided for @draftDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Draft study content'**
  String get draftDialogTitle;

  /// No description provided for @draftDialogBody.
  ///
  /// In en, this message translates to:
  /// **'This content is a study draft and has not yet been verified by a human language and driving-theory reviewer. Always verify road rules against official sources.'**
  String get draftDialogBody;

  /// No description provided for @draftDialogClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get draftDialogClose;

  /// No description provided for @fallbackEnglishChip.
  ///
  /// In en, this message translates to:
  /// **'English (Nepali pending)'**
  String get fallbackEnglishChip;

  /// No description provided for @fallbackEnglishSemantics.
  ///
  /// In en, this message translates to:
  /// **'Shown in English because the Nepali translation is pending'**
  String get fallbackEnglishSemantics;

  /// No description provided for @audioListenLabel.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get audioListenLabel;

  /// No description provided for @audioSlowLabel.
  ///
  /// In en, this message translates to:
  /// **'Slow 0.75×'**
  String get audioSlowLabel;

  /// No description provided for @audioStopLabel.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get audioStopLabel;

  /// No description provided for @audioListenSemantics.
  ///
  /// In en, this message translates to:
  /// **'Play Italian pronunciation at normal speed'**
  String get audioListenSemantics;

  /// No description provided for @audioSlowSemantics.
  ///
  /// In en, this message translates to:
  /// **'Play Italian pronunciation at 0.75× slow speed'**
  String get audioSlowSemantics;

  /// No description provided for @audioStopSemantics.
  ///
  /// In en, this message translates to:
  /// **'Stop audio playback'**
  String get audioStopSemantics;

  /// No description provided for @audioSpeakingAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Playing Italian pronunciation'**
  String get audioSpeakingAnnouncement;

  /// No description provided for @audioUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Offline Italian voice unavailable'**
  String get audioUnavailableTitle;

  /// No description provided for @audioUnavailableSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You can keep studying with text, or install an offline Italian voice in Android Settings.'**
  String get audioUnavailableSubtitle;

  /// No description provided for @audioInstallGuideButton.
  ///
  /// In en, this message translates to:
  /// **'How to install'**
  String get audioInstallGuideButton;

  /// No description provided for @audioInstallGuideTitle.
  ///
  /// In en, this message translates to:
  /// **'Install an offline Italian voice'**
  String get audioInstallGuideTitle;

  /// No description provided for @audioInstallGuideSteps.
  ///
  /// In en, this message translates to:
  /// **'1. Open Android Settings.\n2. Go to System → Languages → Text-to-speech output.\n3. Tap the settings icon next to Speech Recognition & Synthesis.\n4. Choose Install voice data → Italian (Italy) and download an offline voice.\n5. Return to Patente Italiano and tap Re-check.'**
  String get audioInstallGuideSteps;

  /// No description provided for @audioRecheckButton.
  ///
  /// In en, this message translates to:
  /// **'Re-check voice'**
  String get audioRecheckButton;

  /// No description provided for @mediaPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Visual diagram pending'**
  String get mediaPendingLabel;

  /// No description provided for @mediaErrorLabel.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get mediaErrorLabel;

  /// No description provided for @masteryNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get masteryNew;

  /// No description provided for @masteryLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get masteryLearning;

  /// No description provided for @masteryPractising.
  ///
  /// In en, this message translates to:
  /// **'Practising'**
  String get masteryPractising;

  /// No description provided for @masteryStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get masteryStrong;

  /// No description provided for @masteryNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get masteryNeedsReview;

  /// No description provided for @masterySemantics.
  ///
  /// In en, this message translates to:
  /// **'Mastery level: {label}'**
  String masterySemantics(String label);

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get feedbackCorrect;

  /// No description provided for @feedbackCorrectWithWarning.
  ///
  /// In en, this message translates to:
  /// **'Correct — check details'**
  String get feedbackCorrectWithWarning;

  /// No description provided for @feedbackIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get feedbackIncorrect;

  /// No description provided for @feedbackSkipped.
  ///
  /// In en, this message translates to:
  /// **'Answer revealed'**
  String get feedbackSkipped;

  /// No description provided for @confidencePrompt.
  ///
  /// In en, this message translates to:
  /// **'How well do you know this?'**
  String get confidencePrompt;

  /// No description provided for @confidenceNeedToLearn.
  ///
  /// In en, this message translates to:
  /// **'Need to learn well'**
  String get confidenceNeedToLearn;

  /// No description provided for @confidenceUnderstand.
  ///
  /// In en, this message translates to:
  /// **'I understand this'**
  String get confidenceUnderstand;

  /// No description provided for @confidenceKnowWell.
  ///
  /// In en, this message translates to:
  /// **'I know this well'**
  String get confidenceKnowWell;

  /// No description provided for @confidenceOverrideNotice.
  ///
  /// In en, this message translates to:
  /// **'Scheduled for review again so you can practise it independently.'**
  String get confidenceOverrideNotice;

  /// No description provided for @actionContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get actionContinue;

  /// No description provided for @actionUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get actionUndo;

  /// No description provided for @examTrueLabel.
  ///
  /// In en, this message translates to:
  /// **'Vero'**
  String get examTrueLabel;

  /// No description provided for @examFalseLabel.
  ///
  /// In en, this message translates to:
  /// **'Falso'**
  String get examFalseLabel;

  /// No description provided for @offlineIndicatorLabel.
  ///
  /// In en, this message translates to:
  /// **'Offline ready'**
  String get offlineIndicatorLabel;

  /// No description provided for @placeholderTabComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This section will be connected in the next milestone.'**
  String get placeholderTabComingSoon;

  /// No description provided for @onboardingSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip setup'**
  String get onboardingSkip;

  /// No description provided for @onboardingStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onboardingStepOf(int current, int total);

  /// No description provided for @onboardingWelcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Learn Italian for Patente B'**
  String get onboardingWelcomeTitle;

  /// No description provided for @onboardingScopeNotice.
  ///
  /// In en, this message translates to:
  /// **'Independent offline study app — not affiliated with government authorities. The official Patente B exam is in Italian.'**
  String get onboardingScopeNotice;

  /// No description provided for @onboardingLanguagePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose your support language'**
  String get onboardingLanguagePrompt;

  /// No description provided for @onboardingLangEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get onboardingLangEnglish;

  /// No description provided for @onboardingLangEnglishDesc.
  ///
  /// In en, this message translates to:
  /// **'Explanations and guidance in English'**
  String get onboardingLangEnglishDesc;

  /// No description provided for @onboardingLangNepali.
  ///
  /// In en, this message translates to:
  /// **'नेपाली (Nepali)'**
  String get onboardingLangNepali;

  /// No description provided for @onboardingLangNepaliDesc.
  ///
  /// In en, this message translates to:
  /// **'नेपालीमा व्याख्या र सहयोग'**
  String get onboardingLangNepaliDesc;

  /// No description provided for @onboardingVoiceTitle.
  ///
  /// In en, this message translates to:
  /// **'Check offline Italian voice'**
  String get onboardingVoiceTitle;

  /// No description provided for @onboardingVoiceDesc.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation uses your device\'s offline Italian voice. You can always study with text even if no voice is installed yet.'**
  String get onboardingVoiceDesc;

  /// No description provided for @onboardingVoiceReady.
  ///
  /// In en, this message translates to:
  /// **'Offline Italian voice ready'**
  String get onboardingVoiceReady;

  /// No description provided for @onboardingGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a calm daily goal'**
  String get onboardingGoalTitle;

  /// No description provided for @onboardingGoalDesc.
  ///
  /// In en, this message translates to:
  /// **'Short daily sessions build lasting recall. You can rest any day without losing progress.'**
  String get onboardingGoalDesc;

  /// No description provided for @onboardingGoalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min / day'**
  String onboardingGoalMinutes(int minutes);

  /// No description provided for @onboardingStartLearning.
  ///
  /// In en, this message translates to:
  /// **'Start learning'**
  String get onboardingStartLearning;

  /// No description provided for @actionBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get actionBack;

  /// No description provided for @homeTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today\'s study'**
  String get homeTodayTitle;

  /// No description provided for @homeGoalSummary.
  ///
  /// In en, this message translates to:
  /// **'Daily goal: {minutes} min · {scored, plural, =1{1 review today} other{{scored} reviews today}}'**
  String homeGoalSummary(int minutes, int scored);

  /// No description provided for @homeDueTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card due for review} other{{count} cards due for review}}'**
  String homeDueTitle(int count);

  /// No description provided for @homeReviewNow.
  ///
  /// In en, this message translates to:
  /// **'Review now'**
  String get homeReviewNow;

  /// No description provided for @homeStartLesson.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get homeStartLesson;

  /// No description provided for @homeResumeLesson.
  ///
  /// In en, this message translates to:
  /// **'Resume lesson'**
  String get homeResumeLesson;

  /// No description provided for @homePractiseAgain.
  ///
  /// In en, this message translates to:
  /// **'Practise again'**
  String get homePractiseAgain;

  /// No description provided for @homeLessonProgress.
  ///
  /// In en, this message translates to:
  /// **'Step {done} of {total}'**
  String homeLessonProgress(int done, int total);

  /// No description provided for @homePathHeading.
  ///
  /// In en, this message translates to:
  /// **'Module 01 · Road vocabulary'**
  String get homePathHeading;

  /// No description provided for @homePathCountHeading.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Learning path · 1 lesson} other{Learning path · {count} lessons}}'**
  String homePathCountHeading(int count);

  /// No description provided for @homeLessonNumber.
  ///
  /// In en, this message translates to:
  /// **'Lesson {number}'**
  String homeLessonNumber(int number);

  /// No description provided for @homeLessonLocked.
  ///
  /// In en, this message translates to:
  /// **'Locked'**
  String get homeLessonLocked;

  /// No description provided for @homeLessonCompletedBadge.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get homeLessonCompletedBadge;

  /// No description provided for @homeLessonPrerequisiteHint.
  ///
  /// In en, this message translates to:
  /// **'Complete “{lessonTitle}” to unlock'**
  String homeLessonPrerequisiteHint(String lessonTitle);

  /// No description provided for @homeConceptsPractised.
  ///
  /// In en, this message translates to:
  /// **'{count} of {total, plural, =1{1 word} other{{total} words}} practised'**
  String homeConceptsPractised(int count, int total);

  /// No description provided for @homeWeeklyDaysSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of 7 days studied this week} other{{count} of 7 days studied this week}}'**
  String homeWeeklyDaysSemantics(int count);

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language & study'**
  String get settingsLanguageSection;

  /// No description provided for @settingsSupportLanguage.
  ///
  /// In en, this message translates to:
  /// **'Support language'**
  String get settingsSupportLanguage;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsAllowNewBacklog.
  ///
  /// In en, this message translates to:
  /// **'Include new cards during large backlog'**
  String get settingsAllowNewBacklog;

  /// No description provided for @settingsAudioSection.
  ///
  /// In en, this message translates to:
  /// **'Pronunciation & audio'**
  String get settingsAudioSection;

  /// No description provided for @settingsDefaultSpeed.
  ///
  /// In en, this message translates to:
  /// **'Default audio speed'**
  String get settingsDefaultSpeed;

  /// No description provided for @settingsSpeedNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal 1.0×'**
  String get settingsSpeedNormal;

  /// No description provided for @settingsSpeedSlow.
  ///
  /// In en, this message translates to:
  /// **'Slow 0.75×'**
  String get settingsSpeedSlow;

  /// No description provided for @settingsAccessibilitySection.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibilitySection;

  /// No description provided for @settingsHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High contrast theme'**
  String get settingsHighContrast;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReduceMotion;

  /// No description provided for @settingsFontScaleInfo.
  ///
  /// In en, this message translates to:
  /// **'Current text scale: {percent}% (adjust in Android Display settings)'**
  String settingsFontScaleInfo(int percent);

  /// No description provided for @settingsContentSection.
  ///
  /// In en, this message translates to:
  /// **'Content & offline status'**
  String get settingsContentSection;

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsOfflinePromise.
  ///
  /// In en, this message translates to:
  /// **'100% offline — no account, no cloud upload, no ads or tracking.'**
  String get settingsOfflinePromise;

  /// No description provided for @settingsDataSection.
  ///
  /// In en, this message translates to:
  /// **'Data & privacy'**
  String get settingsDataSection;

  /// No description provided for @settingsExportButton.
  ///
  /// In en, this message translates to:
  /// **'Export progress'**
  String get settingsExportButton;

  /// No description provided for @settingsExportWarning.
  ///
  /// In en, this message translates to:
  /// **'This local export contains your learning history and may include typed Italian answers.'**
  String get settingsExportWarning;

  /// No description provided for @settingsExportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress exported.'**
  String get settingsExportSuccess;

  /// No description provided for @settingsExportError.
  ///
  /// In en, this message translates to:
  /// **'Could not export progress. Please try again.'**
  String get settingsExportError;

  /// No description provided for @settingsImportButton.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get settingsImportButton;

  /// No description provided for @settingsImportTitle.
  ///
  /// In en, this message translates to:
  /// **'Import progress?'**
  String get settingsImportTitle;

  /// No description provided for @settingsImportBody.
  ///
  /// In en, this message translates to:
  /// **'This replaces your current progress on this device with the selected backup file.'**
  String get settingsImportBody;

  /// No description provided for @settingsImportConfirm.
  ///
  /// In en, this message translates to:
  /// **'Import progress'**
  String get settingsImportConfirm;

  /// No description provided for @settingsImportSuccess.
  ///
  /// In en, this message translates to:
  /// **'Progress imported.'**
  String get settingsImportSuccess;

  /// No description provided for @settingsImportInvalidFile.
  ///
  /// In en, this message translates to:
  /// **'Could not import: this file is not a valid Patente Italiano progress backup.'**
  String get settingsImportInvalidFile;

  /// No description provided for @settingsImportError.
  ///
  /// In en, this message translates to:
  /// **'Could not import progress. Please try another file.'**
  String get settingsImportError;

  /// No description provided for @settingsResetButton.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsResetButton;

  /// No description provided for @settingsResetTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset progress?'**
  String get settingsResetTitle;

  /// No description provided for @settingsResetBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your cards, review history, bookmarks, and mock scores on this device. This cannot be undone.'**
  String get settingsResetBody;

  /// No description provided for @settingsResetConfirm.
  ///
  /// In en, this message translates to:
  /// **'Reset progress'**
  String get settingsResetConfirm;

  /// No description provided for @settingsResetDone.
  ///
  /// In en, this message translates to:
  /// **'Learning progress has been reset.'**
  String get settingsResetDone;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @lessonCheckAnswer.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get lessonCheckAnswer;

  /// No description provided for @lessonShowAnswer.
  ///
  /// In en, this message translates to:
  /// **'Show answer'**
  String get lessonShowAnswer;

  /// No description provided for @lessonSkipListening.
  ///
  /// In en, this message translates to:
  /// **'Skip listening step'**
  String get lessonSkipListening;

  /// No description provided for @lessonRepairBadge.
  ///
  /// In en, this message translates to:
  /// **'Let\'s try again'**
  String get lessonRepairBadge;

  /// No description provided for @lessonLeaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave session?'**
  String get lessonLeaveTitle;

  /// No description provided for @lessonLeaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved on this device. You can resume later.'**
  String get lessonLeaveBody;

  /// No description provided for @lessonKeepStudying.
  ///
  /// In en, this message translates to:
  /// **'Keep studying'**
  String get lessonKeepStudying;

  /// No description provided for @lessonSaveAndExit.
  ///
  /// In en, this message translates to:
  /// **'Save & exit'**
  String get lessonSaveAndExit;

  /// No description provided for @lessonUndoneNotice.
  ///
  /// In en, this message translates to:
  /// **'Last answer undone.'**
  String get lessonUndoneNotice;

  /// No description provided for @lessonTypeHint.
  ///
  /// In en, this message translates to:
  /// **'Type in Italian'**
  String get lessonTypeHint;

  /// No description provided for @lessonArticleOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Article optional, but try including it (e.g. la strada).'**
  String get lessonArticleOptionalHint;

  /// No description provided for @lessonOrderClear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get lessonOrderClear;

  /// No description provided for @lessonReportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report issue'**
  String get lessonReportIssue;

  /// No description provided for @lessonReportSaved.
  ///
  /// In en, this message translates to:
  /// **'Issue saved locally for review.'**
  String get lessonReportSaved;

  /// No description provided for @lessonCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Session complete'**
  String get lessonCompleteTitle;

  /// No description provided for @lessonCompleteSummary.
  ///
  /// In en, this message translates to:
  /// **'Completed {steps, plural, =1{1 step} other{{steps} steps}} · {correct, plural, =1{1 independent recall} other{{correct} independent recalls}}'**
  String lessonCompleteSummary(int steps, int correct);

  /// No description provided for @lessonBackToHome.
  ///
  /// In en, this message translates to:
  /// **'Back to Home'**
  String get lessonBackToHome;

  /// No description provided for @reviewStartSession.
  ///
  /// In en, this message translates to:
  /// **'Start review session'**
  String get reviewStartSession;

  /// No description provided for @reviewAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up for now'**
  String get reviewAllCaughtUp;

  /// No description provided for @reviewAllCaughtUpBody.
  ///
  /// In en, this message translates to:
  /// **'Complete a lesson or practise voluntarily below while you wait for your next scheduled reviews.'**
  String get reviewAllCaughtUpBody;

  /// No description provided for @reviewExtraPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Voluntary extra practice'**
  String get reviewExtraPracticeTitle;

  /// No description provided for @reviewExtraPracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Practise vocabulary across your lessons without changing your review schedule.'**
  String get reviewExtraPracticeDesc;

  /// No description provided for @reviewStartExtraPractice.
  ///
  /// In en, this message translates to:
  /// **'Practise vocabulary'**
  String get reviewStartExtraPractice;

  /// No description provided for @reviewQueueBreakdown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card ready across your lessons} other{{count} cards ready across your lessons}}'**
  String reviewQueueBreakdown(int count);

  /// No description provided for @reviewReasonLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning step'**
  String get reviewReasonLearning;

  /// No description provided for @reviewReasonMisconception.
  ///
  /// In en, this message translates to:
  /// **'Priority review'**
  String get reviewReasonMisconception;

  /// No description provided for @reviewReasonScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled review'**
  String get reviewReasonScheduled;

  /// No description provided for @reviewNeedsPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Needs practice'**
  String get reviewNeedsPracticeTitle;

  /// No description provided for @reviewNeedsPracticeCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 card needs extra practice} other{{count} cards need extra practice}}'**
  String reviewNeedsPracticeCount(int count);

  /// No description provided for @reviewNeedsPracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Words missed twice recently or missed when marked “I know this well”. Get two right in a row to clear them.'**
  String get reviewNeedsPracticeDesc;

  /// No description provided for @reviewStartNeedsPractice.
  ///
  /// In en, this message translates to:
  /// **'Practise tricky cards'**
  String get reviewStartNeedsPractice;

  /// No description provided for @reviewBookmarkedTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved word} other{{count} saved words}}'**
  String reviewBookmarkedTitle(int count);

  /// No description provided for @dictSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search Italian, English, or Nepali...'**
  String get dictSearchHint;

  /// No description provided for @dictFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get dictFilterAll;

  /// No description provided for @dictFilterNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get dictFilterNeedsReview;

  /// No description provided for @dictFilterSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get dictFilterSaved;

  /// No description provided for @dictEmptyResult.
  ///
  /// In en, this message translates to:
  /// **'No matching words found.'**
  String get dictEmptyResult;

  /// No description provided for @dictClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get dictClearFilters;

  /// No description provided for @dictBookmarkSemantics.
  ///
  /// In en, this message translates to:
  /// **'Save word'**
  String get dictBookmarkSemantics;

  /// No description provided for @dictUnbookmarkSemantics.
  ///
  /// In en, this message translates to:
  /// **'Remove saved word'**
  String get dictUnbookmarkSemantics;

  /// No description provided for @dictPluralLabel.
  ///
  /// In en, this message translates to:
  /// **'Plural: {plural}'**
  String dictPluralLabel(String plural);

  /// No description provided for @dictRelatedHeading.
  ///
  /// In en, this message translates to:
  /// **'Related & easily confused terms'**
  String get dictRelatedHeading;

  /// No description provided for @dictPractiseWord.
  ///
  /// In en, this message translates to:
  /// **'Practise this word'**
  String get dictPractiseWord;

  /// No description provided for @progressDueNow.
  ///
  /// In en, this message translates to:
  /// **'Due now'**
  String get progressDueNow;

  /// No description provided for @progressActiveWeek.
  ///
  /// In en, this message translates to:
  /// **'Active this week'**
  String get progressActiveWeek;

  /// No description provided for @progressDelayedRecall.
  ///
  /// In en, this message translates to:
  /// **'Delayed recall (≥24h)'**
  String get progressDelayedRecall;

  /// No description provided for @progressNotEnoughData.
  ///
  /// In en, this message translates to:
  /// **'Review on another day to see delayed recall'**
  String get progressNotEnoughData;

  /// No description provided for @progressMasteryHeading.
  ///
  /// In en, this message translates to:
  /// **'Word mastery breakdown'**
  String get progressMasteryHeading;

  /// No description provided for @progressErrorsHeading.
  ///
  /// In en, this message translates to:
  /// **'Recurring errors'**
  String get progressErrorsHeading;

  /// No description provided for @progressNoErrorsYet.
  ///
  /// In en, this message translates to:
  /// **'No recurring errors recorded yet.'**
  String get progressNoErrorsYet;

  /// No description provided for @progressReadinessHeading.
  ///
  /// In en, this message translates to:
  /// **'Exam readiness estimate'**
  String get progressReadinessHeading;

  /// No description provided for @progressReadinessDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Heuristic estimate based on recent timed mocks (≤3 errors), not a guarantee of passing the official exam.'**
  String get progressReadinessDisclaimer;

  /// No description provided for @examDraftPracticeBanner.
  ///
  /// In en, this message translates to:
  /// **'Draft practice preview — the core pack does not yet include the 30-question official Patente B exam bank.'**
  String get examDraftPracticeBanner;

  /// No description provided for @examRulesSummary.
  ///
  /// In en, this message translates to:
  /// **'Official Patente B rules: 30 Vero/Falso questions · 20 minutes (no pause) · pass with ≤3 errors · Italian only during the test.'**
  String get examRulesSummary;

  /// No description provided for @examStartPreview.
  ///
  /// In en, this message translates to:
  /// **'Start draft practice preview'**
  String get examStartPreview;

  /// No description provided for @examQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String examQuestionOf(int current, int total);

  /// No description provided for @examOverviewButton.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get examOverviewButton;

  /// No description provided for @examFlagQuestion.
  ///
  /// In en, this message translates to:
  /// **'Flag'**
  String get examFlagQuestion;

  /// No description provided for @examPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get examPrevious;

  /// No description provided for @examNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get examNext;

  /// No description provided for @examFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get examFinish;

  /// No description provided for @examFinishDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit practice exam?'**
  String get examFinishDialogTitle;

  /// No description provided for @examFinishDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Answered: {answered} of {total} · Unanswered: {unanswered, plural, =1{1 (counts as an error)} other{{unanswered} (counted as errors)}}.'**
  String examFinishDialogBody(int answered, int total, int unanswered);

  /// No description provided for @examErrorCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 error} other{{count} errors}}'**
  String examErrorCount(int count);

  /// No description provided for @progressMocksCompleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of 5 full timed mocks completed} other{{count} of 5 full timed mocks completed}}'**
  String progressMocksCompleted(int count);

  /// No description provided for @examSubmitConfirm.
  ///
  /// In en, this message translates to:
  /// **'Submit exam'**
  String get examSubmitConfirm;

  /// No description provided for @examPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get examPassed;

  /// No description provided for @examNotPassed.
  ///
  /// In en, this message translates to:
  /// **'Not passed'**
  String get examNotPassed;

  /// No description provided for @examReviewHeading.
  ///
  /// In en, this message translates to:
  /// **'Post-submit review'**
  String get examReviewHeading;

  /// No description provided for @examShowStudyExplanation.
  ///
  /// In en, this message translates to:
  /// **'Unofficial study note'**
  String get examShowStudyExplanation;

  /// No description provided for @examSimulationTitle.
  ///
  /// In en, this message translates to:
  /// **'Official Exam Simulation'**
  String get examSimulationTitle;

  /// No description provided for @examSimulationStart.
  ///
  /// In en, this message translates to:
  /// **'Start 30-question exam'**
  String get examSimulationStart;

  /// No description provided for @examSignsGroupHeading.
  ///
  /// In en, this message translates to:
  /// **'Traffic signs & signals · {count} chapters'**
  String examSignsGroupHeading(int count);

  /// No description provided for @examRulesGroupHeading.
  ///
  /// In en, this message translates to:
  /// **'Rules, vehicles & safety · {count} chapters'**
  String examRulesGroupHeading(int count);

  /// No description provided for @examChapterMeta.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question} other{{count} questions}} · {percent}% correct'**
  String examChapterMeta(int count, int percent);

  /// No description provided for @examTapToZoom.
  ///
  /// In en, this message translates to:
  /// **'Tap image to zoom'**
  String get examTapToZoom;

  /// No description provided for @examWordHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Word help (tap a word)'**
  String get examWordHelpTitle;

  /// No description provided for @examCorrectAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String examCorrectAnswerLabel(String answer);

  /// No description provided for @examNextQuestion.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get examNextQuestion;

  /// No description provided for @examBackToChapters.
  ///
  /// In en, this message translates to:
  /// **'Back to chapters'**
  String get examBackToChapters;

  /// No description provided for @examMistakesHeading.
  ///
  /// In en, this message translates to:
  /// **'Mistakes ({count})'**
  String examMistakesHeading(int count);

  /// No description provided for @examNoMistakes.
  ///
  /// In en, this message translates to:
  /// **'Zero mistakes — great job!'**
  String get examNoMistakes;

  /// No description provided for @examHistoryHeading.
  ///
  /// In en, this message translates to:
  /// **'Recent simulations'**
  String get examHistoryHeading;

  /// No description provided for @homeChapterLabel.
  ///
  /// In en, this message translates to:
  /// **'Chapter {number}'**
  String homeChapterLabel(int number);

  /// No description provided for @homeChapterProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String homeChapterProgress(int done, int total);

  /// No description provided for @signsScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'Road signs'**
  String get signsScreenTitle;

  /// No description provided for @signsOpenFromDictionary.
  ///
  /// In en, this message translates to:
  /// **'Italian road signs'**
  String get signsOpenFromDictionary;

  /// No description provided for @signsOpenFromDictionarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Browse real road signs grouped by type'**
  String get signsOpenFromDictionarySubtitle;

  /// No description provided for @signsOpenFromExam.
  ///
  /// In en, this message translates to:
  /// **'Browse real road signs'**
  String get signsOpenFromExam;

  /// No description provided for @signsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No road signs bundled yet'**
  String get signsEmptyTitle;

  /// No description provided for @signsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Real Italian road signs from Wikimedia Commons appear here once approved in the review queue.'**
  String get signsEmptyBody;

  /// No description provided for @signsQuizCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exam question} other{{count} exam questions}}'**
  String signsQuizCount(int count);

  /// No description provided for @signsPractiseQuestions.
  ///
  /// In en, this message translates to:
  /// **'Practise questions with this sign ({count})'**
  String signsPractiseQuestions(int count);

  /// No description provided for @signsNoLinkedQuestions.
  ///
  /// In en, this message translates to:
  /// **'No official questions match this sign name yet.'**
  String get signsNoLinkedQuestions;

  /// No description provided for @signsAddToReview.
  ///
  /// In en, this message translates to:
  /// **'Add to review'**
  String get signsAddToReview;

  /// No description provided for @signsAddedToReview.
  ///
  /// In en, this message translates to:
  /// **'Added to your review queue.'**
  String get signsAddedToReview;

  /// No description provided for @signsAlreadyInReview.
  ///
  /// In en, this message translates to:
  /// **'In your review queue'**
  String get signsAlreadyInReview;

  /// No description provided for @signsAttributionHeading.
  ///
  /// In en, this message translates to:
  /// **'Road sign images'**
  String get signsAttributionHeading;

  /// No description provided for @signsAttributionButton.
  ///
  /// In en, this message translates to:
  /// **'Road sign images ({count})'**
  String signsAttributionButton(int count);

  /// No description provided for @signsAttributionEmpty.
  ///
  /// In en, this message translates to:
  /// **'No Wikimedia Commons road sign images are bundled yet.'**
  String get signsAttributionEmpty;

  /// No description provided for @signsLicenseLabel.
  ///
  /// In en, this message translates to:
  /// **'Licence'**
  String get signsLicenseLabel;

  /// No description provided for @signsAuthorLabel.
  ///
  /// In en, this message translates to:
  /// **'Author'**
  String get signsAuthorLabel;

  /// No description provided for @signsSourceLabel.
  ///
  /// In en, this message translates to:
  /// **'Source'**
  String get signsSourceLabel;

  /// No description provided for @signsOfficialRefLabel.
  ///
  /// In en, this message translates to:
  /// **'Official reference (DPR 495/1992)'**
  String get signsOfficialRefLabel;

  /// No description provided for @signsReviewPrompt.
  ///
  /// In en, this message translates to:
  /// **'What does this road sign mean?'**
  String get signsReviewPrompt;

  /// No description provided for @examEndAction.
  ///
  /// In en, this message translates to:
  /// **'End exam'**
  String get examEndAction;

  /// No description provided for @examEndDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'End the exam?'**
  String get examEndDialogTitle;

  /// No description provided for @examEndDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Your answers so far will be scored. Answered: {answered} of {total} · Unanswered: {unanswered, plural, =0{0} =1{1 (counts as wrong)} other{{unanswered} (count as wrong)}}.'**
  String examEndDialogBody(int answered, int total, int unanswered);

  /// No description provided for @examContinueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue exam'**
  String get examContinueAction;

  /// No description provided for @examEndAndSeeResult.
  ///
  /// In en, this message translates to:
  /// **'End and see result'**
  String get examEndAndSeeResult;

  /// No description provided for @examResultCorrectCount.
  ///
  /// In en, this message translates to:
  /// **'Correct: {correct}/{total}'**
  String examResultCorrectCount(int correct, int total);

  /// No description provided for @examResultWrongCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 wrong} =1{1 wrong} other{{count} wrong}}'**
  String examResultWrongCount(int count);

  /// No description provided for @examResultUnansweredCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{0 unanswered} =1{1 unanswered (counted as wrong)} other{{count} unanswered (counted as wrong)}}'**
  String examResultUnansweredCount(int count);

  /// No description provided for @examYourAnswerLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String examYourAnswerLabel(String answer);

  /// No description provided for @examUnansweredLabel.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get examUnansweredLabel;

  /// No description provided for @examHistoryCardTitle.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get examHistoryCardTitle;

  /// No description provided for @examTrendChartTitle.
  ///
  /// In en, this message translates to:
  /// **'Score trend (% correct)'**
  String get examTrendChartTitle;

  /// No description provided for @examTrendPassLineLabel.
  ///
  /// In en, this message translates to:
  /// **'90% pass line'**
  String get examTrendPassLineLabel;

  /// No description provided for @examTrendFirstVsLast.
  ///
  /// In en, this message translates to:
  /// **'First {window} avg: {firstAvg}% · Last {window} avg: {lastAvg}% ({delta})'**
  String examTrendFirstVsLast(
    int window,
    int firstAvg,
    int lastAvg,
    String delta,
  );

  /// No description provided for @examHistoryTapToReview.
  ///
  /// In en, this message translates to:
  /// **'Tap to review mistakes'**
  String get examHistoryTapToReview;

  /// No description provided for @examHistoryReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Simulation review'**
  String get examHistoryReviewTitle;

  /// No description provided for @examHistoryDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration: {duration}'**
  String examHistoryDurationLabel(String duration);

  /// No description provided for @examChapterSessionsTrend.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 session} other{{count} sessions}}: {trend}'**
  String examChapterSessionsTrend(int count, String trend);

  /// No description provided for @examWhyHeading.
  ///
  /// In en, this message translates to:
  /// **'Why?'**
  String get examWhyHeading;

  /// No description provided for @examAboutThisSign.
  ///
  /// In en, this message translates to:
  /// **'About this sign'**
  String get examAboutThisSign;

  /// No description provided for @audioListenAgainLabel.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get audioListenAgainLabel;

  /// No description provided for @settingsAutoPlayWords.
  ///
  /// In en, this message translates to:
  /// **'Play words automatically'**
  String get settingsAutoPlayWords;

  /// No description provided for @dictPracticeButton.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get dictPracticeButton;

  /// No description provided for @dictVocabQuizButton.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary quiz'**
  String get dictVocabQuizButton;

  /// No description provided for @dictFilterWithPictures.
  ///
  /// In en, this message translates to:
  /// **'With pictures'**
  String get dictFilterWithPictures;

  /// No description provided for @dictPracticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Dictionary practice'**
  String get dictPracticeTitle;

  /// No description provided for @dictPracticeReveal.
  ///
  /// In en, this message translates to:
  /// **'Show meaning'**
  String get dictPracticeReveal;

  /// No description provided for @dictPracticeDidNotKnow.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t know'**
  String get dictPracticeDidNotKnow;

  /// No description provided for @dictPracticeCompleted.
  ///
  /// In en, this message translates to:
  /// **'Practised {count, plural, =1{1 word} other{{count} words}}'**
  String dictPracticeCompleted(int count);

  /// No description provided for @dictPracticeEmptyFilter.
  ///
  /// In en, this message translates to:
  /// **'No words match this filter.'**
  String get dictPracticeEmptyFilter;

  /// No description provided for @dictPracticeAgain.
  ///
  /// In en, this message translates to:
  /// **'Practise again'**
  String get dictPracticeAgain;

  /// No description provided for @vocabQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Vocabulary quiz'**
  String get vocabQuizTitle;

  /// No description provided for @vocabQuizPickMeaning.
  ///
  /// In en, this message translates to:
  /// **'Pick the meaning'**
  String get vocabQuizPickMeaning;

  /// No description provided for @vocabQuizPickWordAudio.
  ///
  /// In en, this message translates to:
  /// **'Listen and pick the Italian word'**
  String get vocabQuizPickWordAudio;

  /// No description provided for @vocabQuizPickPicture.
  ///
  /// In en, this message translates to:
  /// **'Pick the matching picture'**
  String get vocabQuizPickPicture;

  /// No description provided for @vocabQuizScoreSummary.
  ///
  /// In en, this message translates to:
  /// **'Score: {correct}/{total} ({percent}%)'**
  String vocabQuizScoreSummary(int correct, int total, int percent);

  /// No description provided for @vocabQuizSavedToHistory.
  ///
  /// In en, this message translates to:
  /// **'Saved to quiz history.'**
  String get vocabQuizSavedToHistory;

  /// No description provided for @vocabQuizPlayAgain.
  ///
  /// In en, this message translates to:
  /// **'New 20-question quiz'**
  String get vocabQuizPlayAgain;

  /// No description provided for @signLessonPickNamePrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick the Italian name for this sign'**
  String get signLessonPickNamePrompt;

  /// No description provided for @signLessonPickSignPrompt.
  ///
  /// In en, this message translates to:
  /// **'Pick the matching road sign'**
  String get signLessonPickSignPrompt;

  /// No description provided for @signLessonListenPickPrompt.
  ///
  /// In en, this message translates to:
  /// **'Listen and pick the road sign'**
  String get signLessonListenPickPrompt;

  /// No description provided for @signLessonOfficialTfPrompt.
  ///
  /// In en, this message translates to:
  /// **'Official exam check (Vero / Falso)'**
  String get signLessonOfficialTfPrompt;

  /// No description provided for @signLessonSignsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 sign} other{{count} signs}}'**
  String signLessonSignsCount(int count);

  /// No description provided for @practiceHubTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice words'**
  String get practiceHubTitle;

  /// No description provided for @practiceHubDesc.
  ///
  /// In en, this message translates to:
  /// **'Pick a list and word type. Words come in random order with the meaning shown.'**
  String get practiceHubDesc;

  /// No description provided for @practiceSourceNeedsReview.
  ///
  /// In en, this message translates to:
  /// **'Needs review'**
  String get practiceSourceNeedsReview;

  /// No description provided for @practiceSourceMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get practiceSourceMistakes;

  /// No description provided for @practiceSourceConfusing.
  ///
  /// In en, this message translates to:
  /// **'Confusing words'**
  String get practiceSourceConfusing;

  /// No description provided for @practiceSourceLookedUp.
  ///
  /// In en, this message translates to:
  /// **'Looked up in questions'**
  String get practiceSourceLookedUp;

  /// No description provided for @practiceSourceSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved words'**
  String get practiceSourceSaved;

  /// No description provided for @practiceSourceAll.
  ///
  /// In en, this message translates to:
  /// **'All words (random)'**
  String get practiceSourceAll;

  /// No description provided for @wordTypeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get wordTypeAll;

  /// No description provided for @wordTypeNouns.
  ///
  /// In en, this message translates to:
  /// **'Nouns'**
  String get wordTypeNouns;

  /// No description provided for @wordTypeVerbs.
  ///
  /// In en, this message translates to:
  /// **'Verbs'**
  String get wordTypeVerbs;

  /// No description provided for @wordTypeAdjectives.
  ///
  /// In en, this message translates to:
  /// **'Adjectives'**
  String get wordTypeAdjectives;

  /// No description provided for @wordTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get wordTypeOther;

  /// No description provided for @wordPracticeKnown.
  ///
  /// In en, this message translates to:
  /// **'I knew it'**
  String get wordPracticeKnown;

  /// No description provided for @wordPracticeMissed.
  ///
  /// In en, this message translates to:
  /// **'Still learning'**
  String get wordPracticeMissed;

  /// No description provided for @wordPracticeEmpty.
  ///
  /// In en, this message translates to:
  /// **'No words in this list yet.'**
  String get wordPracticeEmpty;

  /// No description provided for @wordPracticeDone.
  ///
  /// In en, this message translates to:
  /// **'Practised {count} words'**
  String wordPracticeDone(int count);

  /// No description provided for @wordPracticeMore.
  ///
  /// In en, this message translates to:
  /// **'Practise more'**
  String get wordPracticeMore;

  /// No description provided for @wordPracticeFinish.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get wordPracticeFinish;

  /// No description provided for @wordPracticeProgress.
  ///
  /// In en, this message translates to:
  /// **'{current} / {total}'**
  String wordPracticeProgress(int current, int total);

  /// No description provided for @dictWordCount.
  ///
  /// In en, this message translates to:
  /// **'{count} words'**
  String dictWordCount(int count);

  /// No description provided for @dictFilterMistakes.
  ///
  /// In en, this message translates to:
  /// **'Mistakes'**
  String get dictFilterMistakes;

  /// No description provided for @dictFilterConfusing.
  ///
  /// In en, this message translates to:
  /// **'Confusing'**
  String get dictFilterConfusing;

  /// No description provided for @dictFilterLookedUp.
  ///
  /// In en, this message translates to:
  /// **'Looked up'**
  String get dictFilterLookedUp;

  /// No description provided for @dictClearAllFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get dictClearAllFilters;

  /// No description provided for @wordsCountShort.
  ///
  /// In en, this message translates to:
  /// **'{count}'**
  String wordsCountShort(int count);

  /// No description provided for @practiceSourcePhrases.
  ///
  /// In en, this message translates to:
  /// **'Phrases'**
  String get practiceSourcePhrases;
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
      <String>['en', 'it', 'ne'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'it':
      return AppLocalizationsIt();
    case 'ne':
      return AppLocalizationsNe();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
