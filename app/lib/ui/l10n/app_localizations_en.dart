// ignore_for_file: deprecated_member_use

// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Patente Italiano';

  @override
  String get navLearn => 'Learn';

  @override
  String get navReview => 'Review';

  @override
  String get navDictionary => 'Dictionary';

  @override
  String get navExam => 'Exam';

  @override
  String get navProgress => 'Progress';

  @override
  String get navSettingsTooltip => 'Settings';

  @override
  String navDueBadgeSemantics(int count) {
    return '$count cards due for review';
  }

  @override
  String get draftBadgeLabel => 'Draft – not reviewed';

  @override
  String get draftDialogTitle => 'Draft study content';

  @override
  String get draftDialogBody =>
      'This content is a study draft and has not yet been verified by a human language and driving-theory reviewer. Always verify road rules against official sources.';

  @override
  String get draftDialogClose => 'Close';

  @override
  String get fallbackEnglishChip => 'English (Nepali pending)';

  @override
  String get fallbackEnglishSemantics =>
      'Shown in English because the Nepali translation is pending';

  @override
  String get audioListenLabel => 'Listen';

  @override
  String get audioSlowLabel => 'Slow 0.75×';

  @override
  String get audioStopLabel => 'Stop';

  @override
  String get audioListenSemantics =>
      'Play Italian pronunciation at normal speed';

  @override
  String get audioSlowSemantics =>
      'Play Italian pronunciation at 0.75× slow speed';

  @override
  String get audioStopSemantics => 'Stop audio playback';

  @override
  String get audioSpeakingAnnouncement => 'Playing Italian pronunciation';

  @override
  String get audioUnavailableTitle => 'Offline Italian voice unavailable';

  @override
  String get audioUnavailableSubtitle =>
      'You can keep studying with text, or install an offline Italian voice in Android Settings.';

  @override
  String get audioInstallGuideButton => 'How to install';

  @override
  String get audioInstallGuideTitle => 'Install an offline Italian voice';

  @override
  String get audioInstallGuideSteps =>
      '1. Open Android Settings.\n2. Go to System → Languages → Text-to-speech output.\n3. Tap the settings icon next to Speech Recognition & Synthesis.\n4. Choose Install voice data → Italian (Italy) and download an offline voice.\n5. Return to Patente Italiano and tap Re-check.';

  @override
  String get audioRecheckButton => 'Re-check voice';

  @override
  String get mediaPendingLabel => 'Visual diagram pending';

  @override
  String get mediaErrorLabel => 'Image unavailable';

  @override
  String get masteryNew => 'New';

  @override
  String get masteryLearning => 'Learning';

  @override
  String get masteryPractising => 'Practising';

  @override
  String get masteryStrong => 'Strong';

  @override
  String get masteryNeedsReview => 'Needs review';

  @override
  String masterySemantics(String label) {
    return 'Mastery level: $label';
  }

  @override
  String get feedbackCorrect => 'Correct';

  @override
  String get feedbackCorrectWithWarning => 'Correct — check details';

  @override
  String get feedbackIncorrect => 'Not quite';

  @override
  String get feedbackSkipped => 'Answer revealed';

  @override
  String get confidencePrompt => 'How well do you know this?';

  @override
  String get confidenceNeedToLearn => 'Need to learn well';

  @override
  String get confidenceUnderstand => 'I understand this';

  @override
  String get confidenceKnowWell => 'I know this well';

  @override
  String get confidenceOverrideNotice =>
      'Scheduled for review again so you can practise it independently.';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionUndo => 'Undo';

  @override
  String get examTrueLabel => 'Vero';

  @override
  String get examFalseLabel => 'Falso';

  @override
  String get offlineIndicatorLabel => 'Offline ready';

  @override
  String get placeholderTabComingSoon =>
      'This section will be connected in the next milestone.';
}
