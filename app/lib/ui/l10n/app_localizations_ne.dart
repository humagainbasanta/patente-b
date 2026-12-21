// ignore_for_file: deprecated_member_use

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
    return 'दोहोर्‍याउन बाँकी $count कार्डहरू';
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
}
