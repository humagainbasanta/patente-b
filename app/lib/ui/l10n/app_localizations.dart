// ignore_for_file: deprecated_member_use
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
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
  /// **'{count} cards due for review'**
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
