// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Nepali (`ne`).
class AppLocalizationsNe extends AppLocalizations {
  AppLocalizationsNe([String locale = 'ne']) : super(locale);

  @override
  String get appTitle => 'Patente Italiano';

  @override
  String get navLearn => 'सिक्नुहोस्';

  @override
  String get navReview => 'दोहोर्‍याउनुहोस्';

  @override
  String get navDictionary => 'शब्दकोश';

  @override
  String get navExam => 'परीक्षा';

  @override
  String get navProgress => 'प्रगति';

  @override
  String get navSettingsTooltip => 'सेटिङहरू';

  @override
  String navDueBadgeSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दोहोर्‍याउन बाँकी $count कार्डहरू',
      one: 'दोहोर्‍याउन बाँकी 1 कार्ड',
    );
    return '$_temp0';
  }

  @override
  String get draftBadgeLabel => 'ड्राफ्ट – समीक्षा बाँकी';

  @override
  String get draftDialogTitle => 'ड्राफ्ट अध्ययन सामग्री';

  @override
  String get draftDialogBody =>
      'यो सामग्री अध्ययन ड्राफ्ट हो र भाषा तथा सवारी नियम समीक्षकद्वारा अझै प्रमाणित गरिएको छैन। सडक नियमहरू सधैँ आधिकारिक स्रोतबाट पुष्टि गर्नुहोस्।';

  @override
  String get draftDialogClose => 'बन्द गर्नुहोस्';

  @override
  String get fallbackEnglishChip => 'अङ्ग्रेजी (नेपाली अनुवाद बाँकी)';

  @override
  String get fallbackEnglishSemantics =>
      'नेपाली अनुवाद बाँकी भएकाले अङ्ग्रेजीमा देखाइएको छ';

  @override
  String get audioListenLabel => 'सुन्नुहोस्';

  @override
  String get audioSlowLabel => 'बिस्तारै 0.75×';

  @override
  String get audioStopLabel => 'रोक्नुहोस्';

  @override
  String get audioListenSemantics => 'सामान्य गतिमा इटालियन उच्चारण सुन्नुहोस्';

  @override
  String get audioSlowSemantics =>
      '0.75× बिस्तारै गतिमा इटालियन उच्चारण सुन्नुहोस्';

  @override
  String get audioStopSemantics => 'अडियो रोक्नुहोस्';

  @override
  String get audioSpeakingAnnouncement => 'इटालियन उच्चारण बजिरहेको छ';

  @override
  String get audioUnavailableTitle => 'अफलाइन इटालियन आवाज उपलब्ध छैन';

  @override
  String get audioUnavailableSubtitle =>
      'तपाईँ पाठबाट अध्ययन जारी राख्न सक्नुहुन्छ वा Android सेटिङबाट अफलाइन इटालियन आवाज स्थापना गर्न सक्नुहुन्छ।';

  @override
  String get audioInstallGuideButton => 'कसरी स्थापना गर्ने';

  @override
  String get audioInstallGuideTitle => 'अफलाइन इटालियन आवाज स्थापना गर्नुहोस्';

  @override
  String get audioInstallGuideSteps =>
      '१. Android सेटिङ खोल्नुहोस्।\n२. System → Languages → Text-to-speech output मा जानुहोस्।\n३. Speech Recognition & Synthesis छेउको सेटिङ आइकन थिच्नुहोस्।\n४. Install voice data → Italian (Italy) छान्नुहोस् र अफलाइन आवाज डाउनलोड गर्नुहोस्।\n५. Patente Italiano मा फर्कनुहोस् र पुनः जाँच गर्नुहोस् थिच्नुहोस्।';

  @override
  String get audioRecheckButton => 'पुनः जाँच गर्नुहोस्';

  @override
  String get mediaPendingLabel => 'दृश्य चित्र तयार हुँदैछ';

  @override
  String get mediaErrorLabel => 'चित्र उपलब्ध छैन';

  @override
  String get masteryNew => 'नयाँ';

  @override
  String get masteryLearning => 'सिक्दै';

  @override
  String get masteryPractising => 'अभ्यासमा';

  @override
  String get masteryStrong => 'बलियो';

  @override
  String get masteryNeedsReview => 'पुनरावलोकन आवश्यक';

  @override
  String masterySemantics(String label) {
    return 'दक्षता स्तर: $label';
  }

  @override
  String get feedbackCorrect => 'सही';

  @override
  String get feedbackCorrectWithWarning => 'सही — विवरण जाँच्नुहोस्';

  @override
  String get feedbackIncorrect => 'मिलेन';

  @override
  String get feedbackSkipped => 'उत्तर देखाइयो';

  @override
  String get confidencePrompt => 'तपाईँलाई यो कति राम्रोसँग थाहा छ?';

  @override
  String get confidenceNeedToLearn => 'राम्ररी सिक्नुपर्छ';

  @override
  String get confidenceUnderstand => 'म बुझ्छु';

  @override
  String get confidenceKnowWell => 'मलाई राम्ररी थाहा छ';

  @override
  String get confidenceOverrideNotice =>
      'स्वतन्त्र अभ्यासका लागि यसलाई फेरि दोहोर्‍याउने तालिकामा राखिएको छ।';

  @override
  String get actionContinue => 'अगाडि बढ्नुहोस्';

  @override
  String get actionUndo => 'पूर्ववत गर्नुहोस्';

  @override
  String get examTrueLabel => 'Vero';

  @override
  String get examFalseLabel => 'Falso';

  @override
  String get offlineIndicatorLabel => 'अफलाइन तयार';

  @override
  String get placeholderTabComingSoon => 'यो भाग अर्को चरणमा जोडिनेछ।';

  @override
  String get onboardingSkip => 'सेटअप छोड्नुहोस्';

  @override
  String onboardingStepOf(int current, int total) {
    return 'चरण $current / $total';
  }

  @override
  String get onboardingWelcomeTitle => 'Patente B को लागि इटालियन सिक्नुहोस्';

  @override
  String get onboardingScopeNotice =>
      'स्वतन्त्र अफलाइन अध्ययन एप — सरकारी निकायसँग आबद्ध छैन। आधिकारिक Patente B परीक्षा इटालियन भाषामा हुन्छ।';

  @override
  String get onboardingLanguagePrompt => 'सहयोगी भाषा छान्नुहोस्';

  @override
  String get onboardingLangEnglish => 'English';

  @override
  String get onboardingLangEnglishDesc => 'अङ्ग्रेजीमा व्याख्या र मार्गदर्शन';

  @override
  String get onboardingLangNepali => 'नेपाली (Nepali)';

  @override
  String get onboardingLangNepaliDesc => 'नेपालीमा व्याख्या र सहयोग';

  @override
  String get onboardingVoiceTitle => 'अफलाइन इटालियन आवाज जाँच गर्नुहोस्';

  @override
  String get onboardingVoiceDesc =>
      'उच्चारणका लागि उपकरणको अफलाइन इटालियन आवाज प्रयोग हुन्छ। आवाज नभए पनि पाठबाट अध्ययन गर्न सकिन्छ।';

  @override
  String get onboardingVoiceReady => 'अफलाइन इटालियन आवाज तयार छ';

  @override
  String get onboardingGoalTitle => 'दैनिक अध्ययन लक्ष्य तय गर्नुहोस्';

  @override
  String get onboardingGoalDesc =>
      'दैनिक छोटो अभ्यासले दीर्घकालीन सम्झना बढाउँछ। कुनै दिन विश्राम लिँदा प्रगति हराउँदैन।';

  @override
  String onboardingGoalMinutes(int minutes) {
    return '$minutes मिनेट / दिन';
  }

  @override
  String get onboardingStartLearning => 'अध्ययन सुरु गर्नुहोस्';

  @override
  String get actionBack => 'पछाडि';

  @override
  String get homeTodayTitle => 'आजको अध्ययन';

  @override
  String homeGoalSummary(int minutes, int scored) {
    String _temp0 = intl.Intl.pluralLogic(
      scored,
      locale: localeName,
      other: '$scored अभ्यासहरू',
      one: '1 अभ्यास',
    );
    return 'दैनिक लक्ष्य: $minutes मिनेट · आज $_temp0';
  }

  @override
  String homeDueTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'दोहोर्‍याउन बाँकी $count कार्डहरू',
      one: 'दोहोर्‍याउन बाँकी 1 कार्ड',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewNow => 'अहिले दोहोर्‍याउनुहोस्';

  @override
  String get homeStartLesson => 'पाठ सुरु गर्नुहोस्';

  @override
  String get homeResumeLesson => 'पाठ निरन्तर गर्नुहोस्';

  @override
  String get homePractiseAgain => 'फेरि अभ्यास गर्नुहोस्';

  @override
  String homeLessonProgress(int done, int total) {
    return 'चरण $done / $total';
  }

  @override
  String get homePathHeading => 'मोड्युल ०१ · सडक शब्दावली';

  @override
  String homePathCountHeading(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'अध्ययन मार्ग · $count पाठहरू',
      one: 'अध्ययन मार्ग · 1 पाठ',
    );
    return '$_temp0';
  }

  @override
  String homeLessonNumber(int number) {
    return 'पाठ $number';
  }

  @override
  String get homeLessonLocked => 'बन्द';

  @override
  String get homeLessonCompletedBadge => 'पूरा भयो';

  @override
  String homeLessonPrerequisiteHint(String lessonTitle) {
    return 'खोल्नका लागि “$lessonTitle” पूरा गर्नुहोस्';
  }

  @override
  String homeConceptsPractised(int count, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शब्दहरू',
      one: '1 शब्द',
    );
    return '$total मध्ये $_temp0 अभ्यास गरियो';
  }

  @override
  String homeWeeklyDaysSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'यो हप्ता 7 मध्ये $count दिन अध्ययन गरियो',
      one: 'यो हप्ता 7 मध्ये 1 दिन अध्ययन गरियो',
    );
    return '$_temp0';
  }

  @override
  String get settingsTitle => 'सेटिङहरू';

  @override
  String get settingsLanguageSection => 'भाषा र अध्ययन';

  @override
  String get settingsSupportLanguage => 'सहयोगी भाषा';

  @override
  String get settingsDailyGoal => 'दैनिक लक्ष्य';

  @override
  String get settingsAllowNewBacklog =>
      'धेरै बाँकी हुँदा पनि नयाँ कार्ड समावेश गर्नुहोस्';

  @override
  String get settingsAudioSection => 'उच्चारण र अडियो';

  @override
  String get settingsDefaultSpeed => 'पूर्वनिर्धारित अडियो गति';

  @override
  String get settingsSpeedNormal => 'सामान्य 1.0×';

  @override
  String get settingsSpeedSlow => 'बिस्तारै 0.75×';

  @override
  String get settingsAccessibilitySection => 'पहुँचयोग्यता';

  @override
  String get settingsHighContrast => 'उच्च कन्ट्रास्ट थिम';

  @override
  String get settingsReduceMotion => 'एनिमेसन कम गर्नुहोस्';

  @override
  String settingsFontScaleInfo(int percent) {
    return 'हालको अक्षर आकार: $percent% (Android डिस्प्ले सेटिङबाट बदल्न सकिन्छ)';
  }

  @override
  String get settingsContentSection => 'सामग्री र अफलाइन स्थिति';

  @override
  String get settingsAboutSection => 'जानकारी';

  @override
  String get settingsOfflinePromise =>
      '१००% अफलाइन — खाता आवश्यक छैन, क्लाउड अपलोड छैन, विज्ञापन वा ट्र्याकिङ छैन।';

  @override
  String get settingsDataSection => 'डेटा र गोपनीयता';

  @override
  String get settingsExportButton => 'प्रगति निर्यात गर्नुहोस्';

  @override
  String get settingsExportWarning =>
      'यो स्थानीय निर्यातमा तपाईँको अध्ययन इतिहास र टाइप गरिएका इटालियन उत्तरहरू हुन सक्छन्।';

  @override
  String get settingsExportSuccess => 'प्रगति निर्यात गरियो।';

  @override
  String get settingsExportError =>
      'प्रगति निर्यात गर्न सकिएन। कृपया फेरि प्रयास गर्नुहोस्।';

  @override
  String get settingsImportButton => 'प्रगति आयात गर्नुहोस्';

  @override
  String get settingsImportTitle => 'प्रगति आयात गर्ने?';

  @override
  String get settingsImportBody =>
      'यसले यस उपकरणमा भएको तपाईँको हालको प्रगतिलाई छानिएको ब्याकअप फाइलले प्रतिस्थापन गर्नेछ।';

  @override
  String get settingsImportConfirm => 'प्रगति आयात गर्नुहोस्';

  @override
  String get settingsImportSuccess => 'प्रगति आयात गरियो।';

  @override
  String get settingsImportInvalidFile =>
      'आयात गर्न सकिएन: यो फाइल मान्य Patente Italiano प्रगति ब्याकअप होइन।';

  @override
  String get settingsImportError =>
      'प्रगति आयात गर्न सकिएन। कृपया अर्को फाइल प्रयास गर्नुहोस्।';

  @override
  String get settingsResetButton => 'प्रगति रिसेट गर्नुहोस्';

  @override
  String get settingsResetTitle => 'प्रगति रिसेट गर्ने?';

  @override
  String get settingsResetBody =>
      'यसले यस उपकरणका सबै कार्ड, अभ्यास इतिहास, बुकमार्क र परीक्षा नतिजाहरू स्थायी रूपमा मेटाउनेछ। यसलाई पूर्ववत गर्न सकिँदैन।';

  @override
  String get settingsResetConfirm => 'प्रगति रिसेट गर्नुहोस्';

  @override
  String get settingsResetDone => 'अध्ययन प्रगति रिसेट गरियो।';

  @override
  String get actionCancel => 'रद्द गर्नुहोस्';

  @override
  String get lessonCheckAnswer => 'जाँच्नुहोस्';

  @override
  String get lessonShowAnswer => 'उत्तर हेर्नुहोस्';

  @override
  String get lessonSkipListening => 'सुन्ने चरण छोड्नुहोस्';

  @override
  String get lessonRepairBadge => 'फेरि प्रयास गरौँ';

  @override
  String get lessonLeaveTitle => 'सत्र छोड्ने?';

  @override
  String get lessonLeaveBody =>
      'तपाईँको प्रगति यस उपकरणमा सुरक्षित छ। पछि यहीँबाट निरन्तर गर्न सक्नुहुन्छ।';

  @override
  String get lessonKeepStudying => 'अध्ययन जारी राख्नुहोस्';

  @override
  String get lessonSaveAndExit => 'सुरक्षित गरी बाहिरिनुहोस्';

  @override
  String get lessonUndoneNotice => 'अन्तिम उत्तर पूर्ववत गरियो।';

  @override
  String get lessonTypeHint => 'इटालियनमा लेख्नुहोस्';

  @override
  String get lessonArticleOptionalHint =>
      'आर्टिकल वैकल्पिक छ, तर लेख्ने प्रयास गर्नुहोस् (जस्तै la strada)।';

  @override
  String get lessonOrderClear => 'सफा गर्नुहोस्';

  @override
  String get lessonReportIssue => 'समस्या रिपोर्ट गर्नुहोस्';

  @override
  String get lessonReportSaved => 'रिपोर्ट स्थानीय रूपमा सुरक्षित गरियो।';

  @override
  String get lessonCompleteTitle => 'सत्र पूरा भयो';

  @override
  String lessonCompleteSummary(int steps, int correct) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps चरणहरू पूरा',
      one: '1 चरण पूरा',
    );
    String _temp1 = intl.Intl.pluralLogic(
      correct,
      locale: localeName,
      other: '$correct स्वतन्त्र सम्झनाहरू',
      one: '1 स्वतन्त्र सम्झना',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get lessonBackToHome => 'गृहपृष्ठमा फर्कनुहोस्';

  @override
  String get reviewStartSession => 'दोहोर्‍याउने सत्र सुरु गर्नुहोस्';

  @override
  String get reviewAllCaughtUp => 'अहिलेका लागि सबै पूरा भयो';

  @override
  String get reviewAllCaughtUpBody =>
      'अर्को तालिका नआएसम्म कुनै पाठ पूरा गर्नुहोस् वा तल अतिरिक्त अभ्यास गर्नुहोस्।';

  @override
  String get reviewExtraPracticeTitle => 'स्वैच्छिक अतिरिक्त अभ्यास';

  @override
  String get reviewExtraPracticeDesc =>
      'तपाईँको दोहोर्‍याउने तालिका नबदली पाठका शब्दहरू अभ्यास गर्नुहोस्।';

  @override
  String get reviewStartExtraPractice => 'शब्दावली अभ्यास गर्नुहोस्';

  @override
  String reviewQueueBreakdown(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'तपाईँका पाठहरूबाट $count कार्डहरू तयार छन्',
      one: 'तपाईँका पाठहरूबाट 1 कार्ड तयार छ',
    );
    return '$_temp0';
  }

  @override
  String get reviewReasonLearning => 'सिक्ने चरण';

  @override
  String get reviewReasonMisconception => 'प्राथमिकता पुनरावलोकन';

  @override
  String get reviewReasonScheduled => 'निर्धारित पुनरावलोकन';

  @override
  String get reviewNeedsPracticeTitle => 'अभ्यास आवश्यक';

  @override
  String reviewNeedsPracticeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कार्डहरूमा थप अभ्यास आवश्यक छ',
      one: '1 कार्डमा थप अभ्यास आवश्यक छ',
    );
    return '$_temp0';
  }

  @override
  String get reviewNeedsPracticeDesc =>
      'हालसालै दुई पटक गलत भएका वा “मलाई राम्रोसँग थाहा छ” भन्दा गलत भएका शब्दहरू। लगातार दुई पटक सही उत्तर दिएपछि यहाँबाट हट्नेछन्।';

  @override
  String get reviewStartNeedsPractice => 'कठिन कार्ड अभ्यास गर्नुहोस्';

  @override
  String reviewBookmarkedTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count बचत गरिएका शब्दहरू',
      one: '1 बचत गरिएको शब्द',
    );
    return '$_temp0';
  }

  @override
  String get dictSearchHint => 'इटालियन, अङ्ग्रेजी वा नेपालीमा खोज्नुहोस्...';

  @override
  String get dictFilterAll => 'सबै';

  @override
  String get dictFilterNeedsReview => 'पुनरावलोकन आवश्यक';

  @override
  String get dictFilterSaved => 'बचत गरिएका';

  @override
  String get dictEmptyResult => 'मिल्ने शब्द भेटिएन।';

  @override
  String get dictClearFilters => 'फिल्टर हटाउनुहोस्';

  @override
  String get dictBookmarkSemantics => 'शब्द बचत गर्नुहोस्';

  @override
  String get dictUnbookmarkSemantics => 'बचत हटाउनुहोस्';

  @override
  String dictPluralLabel(String plural) {
    return 'बहुवचन: $plural';
  }

  @override
  String get dictRelatedHeading => 'सम्बन्धित र झुक्किने शब्दहरू';

  @override
  String get dictPractiseWord => 'यो शब्द अभ्यास गर्नुहोस्';

  @override
  String get progressDueNow => 'अहिले दोहोर्‍याउनुपर्ने';

  @override
  String get progressActiveWeek => 'यो हप्ता सक्रिय';

  @override
  String get progressDelayedRecall => 'दीर्घकालीन सम्झना (≥24h)';

  @override
  String get progressNotEnoughData =>
      'दीर्घकालीन सम्झना हेर्न अर्को दिन दोहोर्‍याउनुहोस्';

  @override
  String get progressMasteryHeading => 'शब्द दक्षता विवरण';

  @override
  String get progressErrorsHeading => 'दोहोरिएका गल्तीहरू';

  @override
  String get progressNoErrorsYet => 'अहिलेसम्म दोहोरिएको गल्ती छैन।';

  @override
  String get progressReadinessHeading => 'परीक्षा तयारी अनुमान';

  @override
  String get progressReadinessDisclaimer =>
      'यो हालका समयबद्ध नमुना परीक्षा (≤३ गल्ती) मा आधारित अनुमान मात्र हो, आधिकारिक परीक्षा उत्तीर्ण हुने ग्यारेन्टी होइन।';

  @override
  String get examDraftPracticeBanner =>
      'ड्राफ्ट अभ्यास पूर्वावलोकन — आधार प्याकमा अझै ३० प्रश्नको आधिकारिक Patente B प्रश्न बैंक समावेश छैन।';

  @override
  String get examRulesSummary =>
      'आधिकारिक Patente B नियम: ३० Vero/Falso प्रश्न · २० मिनेट (रोक्न नमिल्ने) · ≤३ गल्तीमा उत्तीर्ण · परीक्षा अवधिभर इटालियन भाषा मात्र।';

  @override
  String get examStartPreview => 'ड्राफ्ट अभ्यास सुरु गर्नुहोस्';

  @override
  String examQuestionOf(int current, int total) {
    return 'प्रश्न $current / $total';
  }

  @override
  String get examOverviewButton => 'सूची';

  @override
  String get examFlagQuestion => 'चिह्न';

  @override
  String get examPrevious => 'अघिल्लो';

  @override
  String get examNext => 'अर्को';

  @override
  String get examFinish => 'समाप्त';

  @override
  String get examFinishDialogTitle => 'अभ्यास परीक्षा बुझाउने?';

  @override
  String examFinishDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (गल्ती मानिन्छन्)',
      one: '1 (गल्ती मानिन्छ)',
    );
    return 'उत्तर दिइएको: $answered / $total · उत्तर नदिइएको: $_temp0।';
  }

  @override
  String examErrorCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count गल्तीहरू',
      one: '1 गल्ती',
    );
    return '$_temp0';
  }

  @override
  String progressMocksCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '5 मध्ये $count पूर्ण समयबद्ध परीक्षाहरू पूरा',
      one: '5 मध्ये 1 पूर्ण समयबद्ध परीक्षा पूरा',
    );
    return '$_temp0';
  }

  @override
  String get examSubmitConfirm => 'परीक्षा बुझाउनुहोस्';

  @override
  String get examPassed => 'उत्तीर्ण';

  @override
  String get examNotPassed => 'अनुत्तीर्ण';

  @override
  String get examReviewHeading => 'बुझाएपछि समीक्षा';

  @override
  String get examShowStudyExplanation => 'अनौपचारिक अध्ययन व्याख्या';

  @override
  String get examSimulationTitle => 'आधिकारिक परीक्षा नमुना';

  @override
  String get examSimulationStart => '३० प्रश्नको परीक्षा सुरु गर्नुहोस्';

  @override
  String examSignsGroupHeading(int count) {
    return 'ट्राफिक सङ्केत र बत्तीहरू · $count अध्याय';
  }

  @override
  String examRulesGroupHeading(int count) {
    return 'नियम, सवारी र सुरक्षा · $count अध्याय';
  }

  @override
  String examChapterMeta(int count, int percent) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count प्रश्नहरू',
      one: '1 प्रश्न',
    );
    return '$_temp0 · $percent% सही';
  }

  @override
  String get examTapToZoom => 'ठूलो हेर्न चित्रमा ट्याप गर्नुहोस्';

  @override
  String get examWordHelpTitle => 'शब्द सहायता (शब्दमा ट्याप गर्नुहोस्)';

  @override
  String examCorrectAnswerLabel(String answer) {
    return 'सही उत्तर: $answer';
  }

  @override
  String get examNextQuestion => 'अर्को प्रश्न';

  @override
  String get examBackToChapters => 'अध्यायहरूमा फर्कनुहोस्';

  @override
  String examMistakesHeading(int count) {
    return 'गल्तीहरू ($count)';
  }

  @override
  String get examNoMistakes => 'कुनै गल्ती छैन — उत्कृष्ट!';

  @override
  String get examHistoryHeading => 'हालका परीक्षा नतिजाहरू';

  @override
  String homeChapterLabel(int number) {
    return 'अध्याय $number';
  }

  @override
  String homeChapterProgress(int done, int total) {
    return '$done/$total पूरा';
  }

  @override
  String get signsScreenTitle => 'ट्राफिक सङ्केतहरू';

  @override
  String get signsOpenFromDictionary => 'इटालियन ट्राफिक सङ्केतहरू';

  @override
  String get signsOpenFromDictionarySubtitle =>
      'प्रकारअनुसार वास्तविक सडक सङ्केतहरू हेर्नुहोस्';

  @override
  String get signsOpenFromExam => 'वास्तविक सडक सङ्केतहरू हेर्नुहोस्';

  @override
  String get signsEmptyTitle => 'अहिले कुनै सडक सङ्केत समावेश गरिएको छैन';

  @override
  String get signsEmptyBody =>
      'Wikimedia Commons का वास्तविक इटालियन सडक सङ्केतहरू स्वीकृत भएपछि यहाँ देखिनेछन्।';

  @override
  String signsQuizCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count परीक्षा प्रश्नहरू',
      one: '1 परीक्षा प्रश्न',
    );
    return '$_temp0';
  }

  @override
  String signsPractiseQuestions(int count) {
    return 'यस सङ्केतका प्रश्न अभ्यास गर्नुहोस् ($count)';
  }

  @override
  String get signsNoLinkedQuestions =>
      'यस सङ्केतको नामसँग मिल्ने आधिकारिक प्रश्न फेला परेन।';

  @override
  String get signsAddToReview => 'दोहोराइमा थप्नुहोस्';

  @override
  String get signsAddedToReview => 'तपाईँको दोहोराइ सूचीमा थपियो।';

  @override
  String get signsAlreadyInReview => 'दोहोराइ सूचीमा छ';

  @override
  String get signsAttributionHeading => 'सडक सङ्केत चित्रहरू';

  @override
  String signsAttributionButton(int count) {
    return 'सडक सङ्केत चित्रहरू ($count)';
  }

  @override
  String get signsAttributionEmpty =>
      'Wikimedia Commons का कुनै पनि सडक सङ्केत चित्र अझै समावेश गरिएको छैन।';

  @override
  String get signsLicenseLabel => 'इजाजतपत्र';

  @override
  String get signsAuthorLabel => 'लेखक';

  @override
  String get signsSourceLabel => 'स्रोत';

  @override
  String get signsOfficialRefLabel => 'आधिकारिक सन्दर्भ (DPR 495/1992)';

  @override
  String get signsReviewPrompt => 'यो सडक सङ्केतको अर्थ के हो?';

  @override
  String get examEndAction => 'परीक्षा समाप्त';

  @override
  String get examEndDialogTitle => 'परीक्षा समाप्त गर्ने?';

  @override
  String examEndDialogBody(int answered, int total, int unanswered) {
    String _temp0 = intl.Intl.pluralLogic(
      unanswered,
      locale: localeName,
      other: '$unanswered (गल्ती मानिन्छन्)',
      one: '1 (गल्ती मानिन्छ)',
      zero: '0',
    );
    return 'अहिलेसम्मका तपाईँका उत्तरहरूको मूल्याङ्कन गरिनेछ। उत्तर दिइएको: $answered / $total · उत्तर नदिइएको: $_temp0।';
  }

  @override
  String get examContinueAction => 'परीक्षा जारी राख्नुहोस्';

  @override
  String get examEndAndSeeResult => 'समाप्त गरी नतिजा हेर्नुहोस्';

  @override
  String examResultCorrectCount(int correct, int total) {
    return 'सही: $correct/$total';
  }

  @override
  String examResultWrongCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count गलत',
      one: '1 गलत',
      zero: '0 गलत',
    );
    return '$_temp0';
  }

  @override
  String examResultUnansweredCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count उत्तर नदिइएको (गल्ती मानिन्छन्)',
      one: '1 उत्तर नदिइएको (गल्ती मानिन्छ)',
      zero: '0 उत्तर नदिइएको',
    );
    return '$_temp0';
  }

  @override
  String examYourAnswerLabel(String answer) {
    return 'तपाईँको उत्तर: $answer';
  }

  @override
  String get examUnansweredLabel => 'उत्तर नदिइएको';

  @override
  String get examHistoryCardTitle => 'इतिहास';

  @override
  String get examTrendChartTitle => 'अङ्क प्रवृत्ति (% सही)';

  @override
  String get examTrendPassLineLabel => '९०% उत्तीर्ण रेखा';

  @override
  String examTrendFirstVsLast(
    int window,
    int firstAvg,
    int lastAvg,
    String delta,
  ) {
    return 'पहिला $window औसत: $firstAvg% · पछिल्ला $window औसत: $lastAvg% ($delta)';
  }

  @override
  String get examHistoryTapToReview => 'गल्तीहरू समीक्षा गर्न ट्याप गर्नुहोस्';

  @override
  String get examHistoryReviewTitle => 'परीक्षा समीक्षा';

  @override
  String examHistoryDurationLabel(String duration) {
    return 'अवधि: $duration';
  }

  @override
  String examChapterSessionsTrend(int count, String trend) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सत्रहरू',
      one: '1 सत्र',
    );
    return '$_temp0: $trend';
  }

  @override
  String get examWhyHeading => 'किन?';

  @override
  String get examAboutThisSign => 'यस सङ्केतको बारेमा';

  @override
  String get audioListenAgainLabel => 'फेरि सुन्नुहोस्';

  @override
  String get settingsAutoPlayWords => 'शब्दहरू स्वतः सुनाउनुहोस्';

  @override
  String get dictPracticeButton => 'अभ्यास';

  @override
  String get dictVocabQuizButton => 'शब्दावली क्विज';

  @override
  String get dictFilterWithPictures => 'चित्रसहित';

  @override
  String get dictPracticeTitle => 'शब्दकोश अभ्यास';

  @override
  String get dictPracticeReveal => 'अर्थ हेर्नुहोस्';

  @override
  String get dictPracticeDidNotKnow => 'थाहा थिएन';

  @override
  String dictPracticeCompleted(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count शब्दहरू',
      one: '1 शब्द',
    );
    return '$_temp0 अभ्यास गरियो';
  }

  @override
  String get dictPracticeEmptyFilter => 'यो फिल्टरमा कुनै शब्द छैन।';

  @override
  String get dictPracticeAgain => 'फेरि अभ्यास गर्नुहोस्';

  @override
  String get vocabQuizTitle => 'शब्दावली क्विज';

  @override
  String get vocabQuizPickMeaning => 'सही अर्थ छान्नुहोस्';

  @override
  String get vocabQuizPickWordAudio => 'सुन्नुहोस् र इटालियन शब्द छान्नुहोस्';

  @override
  String get vocabQuizPickPicture => 'मिल्ने चित्र छान्नुहोस्';

  @override
  String vocabQuizScoreSummary(int correct, int total, int percent) {
    return 'अङ्क: $correct/$total ($percent%)';
  }

  @override
  String get vocabQuizSavedToHistory => 'क्विज इतिहासमा बचत गरियो।';

  @override
  String get vocabQuizPlayAgain => 'नयाँ २० प्रश्नको क्विज';

  @override
  String get signLessonPickNamePrompt => 'यो सङ्केतको इटालियन नाम छान्नुहोस्';

  @override
  String get signLessonPickSignPrompt => 'मिल्ने सडक सङ्केत छान्नुहोस्';

  @override
  String get signLessonListenPickPrompt => 'सुन्नुहोस् र सडक सङ्केत छान्नुहोस्';

  @override
  String get signLessonOfficialTfPrompt =>
      'आधिकारिक परीक्षा प्रश्न (Vero / Falso)';

  @override
  String signLessonSignsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सङ्केतहरू',
      one: '1 सङ्केत',
    );
    return '$_temp0';
  }

  @override
  String get practiceHubTitle => 'शब्द अभ्यास';

  @override
  String get practiceHubDesc =>
      'सूची र शब्दको प्रकार छान्नुहोस्। शब्दहरू अर्थसहित अनियमित क्रममा आउँछन्।';

  @override
  String get practiceSourceNeedsReview => 'दोहोर्याउनुपर्ने';

  @override
  String get practiceSourceMistakes => 'गल्तीहरू';

  @override
  String get practiceSourceConfusing => 'अलमल्याउने शब्द';

  @override
  String get practiceSourceLookedUp => 'प्रश्नमा हेरिएका';

  @override
  String get practiceSourceSaved => 'सुरक्षित शब्द';

  @override
  String get practiceSourceAll => 'सबै शब्द (अनियमित)';

  @override
  String get wordTypeAll => 'सबै';

  @override
  String get wordTypeNouns => 'नाम';

  @override
  String get wordTypeVerbs => 'क्रिया';

  @override
  String get wordTypeAdjectives => 'विशेषण';

  @override
  String get wordTypeOther => 'अन्य';

  @override
  String get wordPracticeKnown => 'मलाई थाहा थियो';

  @override
  String get wordPracticeMissed => 'सिक्दैछु';

  @override
  String get wordPracticeEmpty => 'यो सूचीमा अहिले कुनै शब्द छैन।';

  @override
  String wordPracticeDone(int count) {
    return '$count शब्द अभ्यास गरियो';
  }

  @override
  String get wordPracticeMore => 'थप अभ्यास';

  @override
  String get wordPracticeFinish => 'सकियो';

  @override
  String wordPracticeProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String dictWordCount(int count) {
    return '$count शब्द';
  }

  @override
  String get dictFilterMistakes => 'गल्ती';

  @override
  String get dictFilterConfusing => 'अलमल';

  @override
  String get dictFilterLookedUp => 'हेरिएका';

  @override
  String get dictClearAllFilters => 'फिल्टर हटाउनुहोस्';

  @override
  String wordsCountShort(int count) {
    return '$count';
  }

  @override
  String get practiceSourcePhrases => 'वाक्यांश';
}
