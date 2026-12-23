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
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards due for review',
      one: '1 card due for review',
    );
    return '$_temp0';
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

  @override
  String get onboardingSkip => 'Skip setup';

  @override
  String onboardingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Learn Italian for Patente B';

  @override
  String get onboardingScopeNotice =>
      'Independent offline study app — not affiliated with government authorities. The official Patente B exam is in Italian.';

  @override
  String get onboardingLanguagePrompt => 'Choose your support language';

  @override
  String get onboardingLangEnglish => 'English';

  @override
  String get onboardingLangEnglishDesc =>
      'Explanations and guidance in English';

  @override
  String get onboardingLangNepali => 'नेपाली (Nepali)';

  @override
  String get onboardingLangNepaliDesc => 'नेपालीमा व्याख्या र सहयोग';

  @override
  String get onboardingVoiceTitle => 'Check offline Italian voice';

  @override
  String get onboardingVoiceDesc =>
      'Pronunciation uses your device\'s offline Italian voice. You can always study with text even if no voice is installed yet.';

  @override
  String get onboardingVoiceReady => 'Offline Italian voice ready';

  @override
  String get onboardingGoalTitle => 'Set a calm daily goal';

  @override
  String get onboardingGoalDesc =>
      'Short daily sessions build lasting recall. You can rest any day without losing progress.';

  @override
  String onboardingGoalMinutes(int minutes) {
    return '$minutes min / day';
  }

  @override
  String get onboardingStartLearning => 'Start learning';

  @override
  String get actionBack => 'Back';

  @override
  String get homeTodayTitle => 'Today\'s study';

  @override
  String homeGoalSummary(int minutes, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored reviews today',
      one: '1 review today',
    );
    return 'Daily goal: $minutes min · $_temp0';
  }

  @override
  String homeDueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards due for review',
      one: '1 card due for review',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewNow => 'Review now';

  @override
  String get homeStartLesson => 'Start lesson';

  @override
  String get homeResumeLesson => 'Resume lesson';

  @override
  String get homePractiseAgain => 'Practise again';

  @override
  String homeLessonProgress(int done, int total) {
    return 'Step $done of $total';
  }

  @override
  String get homePathHeading => 'Module 01 · Road vocabulary';

  @override
  String homePathCountHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Learning path · $count lessons',
      one: 'Learning path · 1 lesson',
    );
    return '$_temp0';
  }

  @override
  String homeLessonNumber(int number) {
    return 'Lesson $number';
  }

  @override
  String get homeLessonLocked => 'Locked';

  @override
  String get homeLessonCompletedBadge => 'Completed';

  @override
  String homeLessonPrerequisiteHint(String lessonTitle) {
    return 'Complete “$lessonTitle” to unlock';
  }

  @override
  String homeConceptsPractised(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      total,
      locale: localeName,
      other: '$total words',
      one: '1 word',
    );
    return '$count of $_temp0 practised';
  }

  @override
  String homeWeeklyDaysSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of 7 days studied this week',
      one: '1 of 7 days studied this week',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguageSection => 'Language & study';

  @override
  String get settingsSupportLanguage => 'Support language';

  @override
  String get settingsDailyGoal => 'Daily goal';

  @override
  String get settingsAllowNewBacklog =>
      'Include new cards during large backlog';

  @override
  String get settingsAudioSection => 'Pronunciation & audio';

  @override
  String get settingsDefaultSpeed => 'Default audio speed';

  @override
  String get settingsSpeedNormal => 'Normal 1.0×';

  @override
  String get settingsSpeedSlow => 'Slow 0.75×';

  @override
  String get settingsAccessibilitySection => 'Accessibility';

  @override
  String get settingsHighContrast => 'High contrast theme';

  @override
  String get settingsReduceMotion => 'Reduce motion';

  @override
  String settingsFontScaleInfo(int percent) {
    return 'Current text scale: $percent% (adjust in Android Display settings)';
  }

  @override
  String get settingsContentSection => 'Content & offline status';

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsOfflinePromise =>
      '100% offline — no account, no cloud upload, no ads or tracking.';

  @override
  String get settingsDataSection => 'Data & privacy';

  @override
  String get settingsExportButton => 'Export progress';

  @override
  String get settingsExportWarning =>
      'This local export contains your learning history and may include typed Italian answers.';

  @override
  String get settingsExportSuccess => 'Progress exported.';

  @override
  String get settingsExportError =>
      'Could not export progress. Please try again.';

  @override
  String get settingsImportButton => 'Import progress';

  @override
  String get settingsImportTitle => 'Import progress?';

  @override
  String get settingsImportBody =>
      'This replaces your current progress on this device with the selected backup file.';

  @override
  String get settingsImportConfirm => 'Import progress';

  @override
  String get settingsImportSuccess => 'Progress imported.';

  @override
  String get settingsImportInvalidFile =>
      'Could not import: this file is not a valid Patente Italiano progress backup.';

  @override
  String get settingsImportError =>
      'Could not import progress. Please try another file.';

  @override
  String get settingsResetButton => 'Reset progress';

  @override
  String get settingsResetTitle => 'Reset progress?';

  @override
  String get settingsResetBody =>
      'This permanently deletes your cards, review history, bookmarks, and mock scores on this device. This cannot be undone.';

  @override
  String get settingsResetConfirm => 'Reset progress';

  @override
  String get settingsResetDone => 'Learning progress has been reset.';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get lessonCheckAnswer => 'Check';

  @override
  String get lessonShowAnswer => 'Show answer';

  @override
  String get lessonSkipListening => 'Skip listening step';

  @override
  String get lessonRepairBadge => 'Let\'s try again';

  @override
  String get lessonLeaveTitle => 'Leave session?';

  @override
  String get lessonLeaveBody =>
      'Your progress is saved on this device. You can resume later.';

  @override
  String get lessonKeepStudying => 'Keep studying';

  @override
  String get lessonSaveAndExit => 'Save & exit';

  @override
  String get lessonUndoneNotice => 'Last answer undone.';

  @override
  String get lessonTypeHint => 'Type in Italian';

  @override
  String get lessonArticleOptionalHint =>
      'Article optional, but try including it (e.g. la strada).';

  @override
  String get lessonOrderClear => 'Clear';

  @override
  String get lessonReportIssue => 'Report issue';

  @override
  String get lessonReportSaved => 'Issue saved locally for review.';

  @override
  String get lessonCompleteTitle => 'Session complete';

  @override
  String lessonCompleteSummary(int steps, int correct) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps steps',
      one: '1 step',
    );
    String _temp1 = intl.Intl.pluralLogic(
      correct,
      locale: localeName,
      other: '$correct independent recalls',
      one: '1 independent recall',
    );
    return 'Completed $_temp0 · $_temp1';
  }

  @override
  String get lessonBackToHome => 'Back to Home';

  @override
  String get reviewStartSession => 'Start review session';

  @override
  String get reviewAllCaughtUp => 'All caught up for now';

  @override
  String get reviewAllCaughtUpBody =>
      'Complete a lesson or practise voluntarily below while you wait for your next scheduled reviews.';

  @override
  String get reviewExtraPracticeTitle => 'Voluntary extra practice';

  @override
  String get reviewExtraPracticeDesc =>
      'Practise vocabulary across your lessons without changing your review schedule.';

  @override
  String get reviewStartExtraPractice => 'Practise vocabulary';

  @override
  String reviewQueueBreakdown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards ready across your lessons',
      one: '1 card ready across your lessons',
    );
    return '$_temp0';
  }

  @override
  String get reviewReasonLearning => 'Learning step';

  @override
  String get reviewReasonMisconception => 'Priority review';

  @override
  String get reviewReasonScheduled => 'Scheduled review';

  @override
  String get reviewNeedsPracticeTitle => 'Needs practice';

  @override
  String reviewNeedsPracticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cards need extra practice',
      one: '1 card needs extra practice',
    );
    return '$_temp0';
  }

  @override
  String get reviewNeedsPracticeDesc =>
      'Words missed twice recently or missed when marked “I know this well”. Get two right in a row to clear them.';

  @override
  String get reviewStartNeedsPractice => 'Practise tricky cards';

  @override
  String reviewBookmarkedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved words',
      one: '1 saved word',
    );
    return '$_temp0';
  }

  @override
  String get dictSearchHint => 'Search Italian, English, or Nepali...';

  @override
  String get dictFilterAll => 'All';

  @override
  String get dictFilterNeedsReview => 'Needs review';

  @override
  String get dictFilterSaved => 'Saved';

  @override
  String get dictEmptyResult => 'No matching words found.';

  @override
  String get dictClearFilters => 'Clear filters';

  @override
  String get dictBookmarkSemantics => 'Save word';

  @override
  String get dictUnbookmarkSemantics => 'Remove saved word';

  @override
  String dictPluralLabel(String plural) {
    return 'Plural: $plural';
  }

  @override
  String get dictRelatedHeading => 'Related & easily confused terms';

  @override
  String get dictPractiseWord => 'Practise this word';

  @override
  String get progressDueNow => 'Due now';

  @override
  String get progressActiveWeek => 'Active this week';

  @override
  String get progressDelayedRecall => 'Delayed recall (≥24h)';

  @override
  String get progressNotEnoughData =>
      'Review on another day to see delayed recall';

  @override
  String get progressMasteryHeading => 'Word mastery breakdown';

  @override
  String get progressErrorsHeading => 'Recurring errors';

  @override
  String get progressNoErrorsYet => 'No recurring errors recorded yet.';

  @override
  String get progressReadinessHeading => 'Exam readiness estimate';

  @override
  String get progressReadinessDisclaimer =>
      'Heuristic estimate based on recent timed mocks (≤3 errors), not a guarantee of passing the official exam.';

  @override
  String get examDraftPracticeBanner =>
      'Draft practice preview — the core pack does not yet include the 30-question official Patente B exam bank.';

  @override
  String get examRulesSummary =>
      'Official Patente B rules: 30 Vero/Falso questions · 20 minutes (no pause) · pass with ≤3 errors · Italian only during the test.';

  @override
  String get examStartPreview => 'Start draft practice preview';

  @override
  String examQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get examOverviewButton => 'Overview';

  @override
  String get examFlagQuestion => 'Flag';

  @override
  String get examPrevious => 'Previous';

  @override
  String get examNext => 'Next';

  @override
  String get examFinish => 'Finish';

  @override
  String get examFinishDialogTitle => 'Submit practice exam?';

  @override
  String examFinishDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (counted as errors)',
      one: '1 (counts as an error)',
    );
    return 'Answered: $answered of $total · Unanswered: $_temp0.';
  }

  @override
  String examErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count errors',
      one: '1 error',
    );
    return '$_temp0';
  }

  @override
  String progressMocksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of 5 full timed mocks completed',
      one: '1 of 5 full timed mocks completed',
    );
    return '$_temp0';
  }

  @override
  String get examSubmitConfirm => 'Submit exam';

  @override
  String get examPassed => 'Passed';

  @override
  String get examNotPassed => 'Not passed';

  @override
  String get examReviewHeading => 'Post-submit review';

  @override
  String get examShowStudyExplanation => 'Unofficial study note';

  @override
  String get examSimulationTitle => 'Official Exam Simulation';

  @override
  String get examSimulationStart => 'Start 30-question exam';

  @override
  String examSignsGroupHeading(int count) {
    return 'Traffic signs & signals · $count chapters';
  }

  @override
  String examRulesGroupHeading(int count) {
    return 'Rules, vehicles & safety · $count chapters';
  }

  @override
  String examChapterMeta(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0 · $percent% correct';
  }

  @override
  String get examTapToZoom => 'Tap image to zoom';

  @override
  String get examWordHelpTitle => 'Word help (tap a word)';

  @override
  String examCorrectAnswerLabel(String answer) {
    return 'Correct answer: $answer';
  }

  @override
  String get examNextQuestion => 'Next question';

  @override
  String get examBackToChapters => 'Back to chapters';

  @override
  String examMistakesHeading(int count) {
    return 'Mistakes ($count)';
  }

  @override
  String get examNoMistakes => 'Zero mistakes — great job!';

  @override
  String get examHistoryHeading => 'Recent simulations';

  @override
  String homeChapterLabel(int number) {
    return 'Chapter $number';
  }

  @override
  String homeChapterProgress(int done, int total) {
    return '$done/$total done';
  }

  @override
  String get signsScreenTitle => 'Road signs';

  @override
  String get signsOpenFromDictionary => 'Italian road signs';

  @override
  String get signsOpenFromDictionarySubtitle =>
      'Browse real road signs grouped by type';

  @override
  String get signsOpenFromExam => 'Browse real road signs';

  @override
  String get signsEmptyTitle => 'No road signs bundled yet';

  @override
  String get signsEmptyBody =>
      'Real Italian road signs from Wikimedia Commons appear here once approved in the review queue.';

  @override
  String signsQuizCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exam questions',
      one: '1 exam question',
    );
    return '$_temp0';
  }

  @override
  String signsPractiseQuestions(int count) {
    return 'Practise questions with this sign ($count)';
  }

  @override
  String get signsNoLinkedQuestions =>
      'No official questions match this sign name yet.';

  @override
  String get signsAddToReview => 'Add to review';

  @override
  String get signsAddedToReview => 'Added to your review queue.';

  @override
  String get signsAlreadyInReview => 'In your review queue';

  @override
  String get signsAttributionHeading => 'Road sign images';

  @override
  String signsAttributionButton(int count) {
    return 'Road sign images ($count)';
  }

  @override
  String get signsAttributionEmpty =>
      'No Wikimedia Commons road sign images are bundled yet.';

  @override
  String get signsLicenseLabel => 'Licence';

  @override
  String get signsAuthorLabel => 'Author';

  @override
  String get signsSourceLabel => 'Source';

  @override
  String get signsOfficialRefLabel => 'Official reference (DPR 495/1992)';

  @override
  String get signsReviewPrompt => 'What does this road sign mean?';

  @override
  String get examEndAction => 'End exam';

  @override
  String get examEndDialogTitle => 'End the exam?';

  @override
  String examEndDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (count as wrong)',
      one: '1 (counts as wrong)',
      zero: '0',
    );
    return 'Your answers so far will be scored. Answered: $answered of $total · Unanswered: $_temp0.';
  }

  @override
  String get examContinueAction => 'Continue exam';

  @override
  String get examEndAndSeeResult => 'End and see result';

  @override
  String examResultCorrectCount(int correct, int total) {
    return 'Correct: $correct/$total';
  }

  @override
  String examResultWrongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wrong',
      one: '1 wrong',
      zero: '0 wrong',
    );
    return '$_temp0';
  }

  @override
  String examResultUnansweredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unanswered (counted as wrong)',
      one: '1 unanswered (counted as wrong)',
      zero: '0 unanswered',
    );
    return '$_temp0';
  }

  @override
  String examYourAnswerLabel(String answer) {
    return 'Your answer: $answer';
  }

  @override
  String get examUnansweredLabel => 'Unanswered';

  @override
  String get examHistoryCardTitle => 'History';

  @override
  String get examTrendChartTitle => 'Score trend (% correct)';

  @override
  String get examTrendPassLineLabel => '90% pass line';

  @override
  String examTrendFirstVsLast(
    int window,
    int firstAvg,
    int lastAvg,
    String delta,
  ) {
    return 'First $window avg: $firstAvg% · Last $window avg: $lastAvg% ($delta)';
  }

  @override
  String get examHistoryTapToReview => 'Tap to review mistakes';

  @override
  String get examHistoryReviewTitle => 'Simulation review';

  @override
  String examHistoryDurationLabel(String duration) {
    return 'Duration: $duration';
  }

  @override
  String examChapterSessionsTrend(int count, String trend) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessions',
      one: '1 session',
    );
    return '$_temp0: $trend';
  }

  @override
  String get examWhyHeading => 'Why?';

  @override
  String get examAboutThisSign => 'About this sign';

  @override
  String get audioListenAgainLabel => 'Listen again';

  @override
  String get settingsAutoPlayWords => 'Play words automatically';

  @override
  String get dictPracticeButton => 'Practice';

  @override
  String get dictVocabQuizButton => 'Vocabulary quiz';

  @override
  String get dictFilterWithPictures => 'With pictures';

  @override
  String get dictPracticeTitle => 'Dictionary practice';

  @override
  String get dictPracticeReveal => 'Show meaning';

  @override
  String get dictPracticeDidNotKnow => 'Didn\'t know';

  @override
  String dictPracticeCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count words',
      one: '1 word',
    );
    return 'Practised $_temp0';
  }

  @override
  String get dictPracticeEmptyFilter => 'No words match this filter.';

  @override
  String get dictPracticeAgain => 'Practise again';

  @override
  String get vocabQuizTitle => 'Vocabulary quiz';

  @override
  String get vocabQuizPickMeaning => 'Pick the meaning';

  @override
  String get vocabQuizPickWordAudio => 'Listen and pick the Italian word';

  @override
  String get vocabQuizPickPicture => 'Pick the matching picture';

  @override
  String vocabQuizScoreSummary(int correct, int total, int percent) {
    return 'Score: $correct/$total ($percent%)';
  }

  @override
  String get vocabQuizSavedToHistory => 'Saved to quiz history.';

  @override
  String get vocabQuizPlayAgain => 'New 20-question quiz';

  @override
  String get signLessonPickNamePrompt => 'Pick the Italian name for this sign';

  @override
  String get signLessonPickSignPrompt => 'Pick the matching road sign';

  @override
  String get signLessonListenPickPrompt => 'Listen and pick the road sign';

  @override
  String get signLessonOfficialTfPrompt => 'Official exam check (Vero / Falso)';

  @override
  String signLessonSignsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count signs',
      one: '1 sign',
    );
    return '$_temp0';
  }

  @override
  String get practiceHubTitle => 'Practice words';

  @override
  String get practiceHubDesc =>
      'Pick a list and word type. Words come in random order with the meaning shown.';

  @override
  String get practiceSourceNeedsReview => 'Needs review';

  @override
  String get practiceSourceMistakes => 'Mistakes';

  @override
  String get practiceSourceConfusing => 'Confusing words';

  @override
  String get practiceSourceLookedUp => 'Looked up in questions';

  @override
  String get practiceSourceSaved => 'Saved words';

  @override
  String get practiceSourceAll => 'All words (random)';

  @override
  String get wordTypeAll => 'All';

  @override
  String get wordTypeNouns => 'Nouns';

  @override
  String get wordTypeVerbs => 'Verbs';

  @override
  String get wordTypeAdjectives => 'Adjectives';

  @override
  String get wordTypeOther => 'Other';

  @override
  String get wordPracticeKnown => 'I knew it';

  @override
  String get wordPracticeMissed => 'Still learning';

  @override
  String get wordPracticeEmpty => 'No words in this list yet.';

  @override
  String wordPracticeDone(int count) {
    return 'Practised $count words';
  }

  @override
  String get wordPracticeMore => 'Practise more';

  @override
  String get wordPracticeFinish => 'Done';

  @override
  String wordPracticeProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String dictWordCount(int count) {
    return '$count words';
  }

  @override
  String get dictFilterMistakes => 'Mistakes';

  @override
  String get dictFilterConfusing => 'Confusing';

  @override
  String get dictFilterLookedUp => 'Looked up';

  @override
  String get dictClearAllFilters => 'Clear filters';

  @override
  String wordsCountShort(int count) {
    return '$count';
  }

  @override
  String get practiceSourcePhrases => 'Phrases';
}
