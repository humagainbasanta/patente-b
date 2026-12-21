import 'package:learning/learning.dart';

import '../../core/content/content_repository.dart';
import '../../ui/l10n/localized_text.dart';

/// Bridges [ContentExercise] JSON fields to `packages/learning`'s typed
/// [AttemptResponse] models and localized UI strings.
abstract final class LessonStepHelpers {
  static LocalizedString? promptInstruction(ContentExercise step) {
    final en = step.prompt['en'] as String?;
    final ne = step.prompt['ne'] as String?;
    final it = step.prompt['it'] as String?;
    if (en == null || en.trim().isEmpty) return null;
    return LocalizedString(en: en, ne: ne, it: it);
  }

  static LocalizedString? feedbackString(ContentExercise step) {
    if (step.type == 'discover') return null;
    final en = step.feedback('en').text;
    final neFb = step.feedback('ne');
    return LocalizedString(
      en: en,
      ne: neFb.usedEnglishFallback ? null : neFb.text,
    );
  }

  static LocalizedString optionText(Map<String, Object?> option) {
    final textMap = option['text'];
    if (textMap is Map) {
      final map = Map<String, Object?>.from(textMap);
      final en = map['en'] as String?;
      final it = map['it'] as String?;
      final ne = map['ne'] as String?;
      return LocalizedString(en: en ?? it ?? '', it: it, ne: ne);
    }
    return const LocalizedString(en: '');
  }

  static ChoiceKey choiceKey(ContentExercise step) => ChoiceKey(
    optionIds: step.options.map((o) => o['id'] as String).toSet(),
    correctOptionId: step.answer['correct_option_id'] as String,
  );

  static TypedAnswerKey typedKey(ContentExercise step) {
    final accepted = (step.answer['accepted'] as List).cast<String>();
    return TypedAnswerKey(
      accepted: accepted,
      policy: TypedPolicy(
        forgiveAccents: step.policy['forgive_accents'] == true,
        forgiveArticles: step.policy['forgive_articles'] == true,
      ),
    );
  }

  static OrderKey orderKey(ContentExercise step) {
    final accepted = (step.answer['accepted'] as List)
        .map((seq) => (seq as List).cast<String>())
        .toList();
    return OrderKey(accepted: accepted);
  }

  static bool trueFalseExpected(ContentExercise step) =>
      step.answer['value'] as bool;

  static AttemptResponse buildResponse(
    ContentExercise step, {
    String? selectedOptionId,
    String? typedText,
    bool? trueFalseChoice,
    List<String>? orderedTokens,
  }) => switch (step.type) {
    'discover' => const NoResponse(),
    'choice' ||
    'image_choice' ||
    'listen_choice' => ChoiceResponse(choiceKey(step), selectedOptionId),
    'typed' => TypedResponse(typedKey(step), typedText ?? ''),
    'true_false' => TrueFalseResponse(
      expected: trueFalseExpected(step),
      answer: trueFalseChoice,
    ),
    'order' => OrderResponse(orderKey(step), orderedTokens ?? const []),
    _ => const NoResponse(),
  };

  static String acceptedAnswerDisplay(
    ContentExercise step,
    ContentRepository content,
    String supportLocaleCode,
  ) {
    switch (step.type) {
      case 'choice' || 'listen_choice':
        final correctId = step.answer['correct_option_id'] as String;
        final opt = step.options.firstWhere(
          (o) => o['id'] == correctId,
          orElse: () => const {},
        );
        final text = optionText(opt);
        if (step.type == 'listen_choice') return text.it ?? text.en;
        return supportLocaleCode == 'ne' && (text.ne?.isNotEmpty ?? false)
            ? text.ne!
            : text.en;
      case 'image_choice':
        final concept = content.getConcept(step.conceptId);
        return concept?.displayIt ?? step.conceptId;
      case 'typed':
        return ((step.answer['accepted'] as List).first as String);
      case 'true_false':
        return (step.answer['value'] as bool) ? 'Vero' : 'Falso';
      case 'order':
        return ((step.answer['accepted'] as List).first as List)
            .cast<String>()
            .join(' ');
      default:
        return content.getConcept(step.conceptId)?.displayIt ?? '';
    }
  }

  /// Deterministically shuffles order tokens so the initial bank does not start
  /// in exact answer order while keeping widget tests reproducible.
  static List<String> shuffledTokens(ContentExercise step) {
    final tokens = List<String>.from(step.tokens);
    if (tokens.length <= 1) return tokens;
    final rotated = [...tokens.skip(1), tokens.first];
    if (rotated.length >= 3) {
      final tmp = rotated[0];
      rotated[0] = rotated[rotated.length - 2];
      rotated[rotated.length - 2] = tmp;
    }
    return rotated;
  }

  static String errorCategoryLabel(ErrorCategory cat) => switch (cat) {
    ErrorCategory.article => 'Article',
    ErrorCategory.accent => 'Accent',
    ErrorCategory.spelling => 'Spelling',
    ErrorCategory.negation => 'Negation',
    ErrorCategory.wordOrder => 'Word order',
    ErrorCategory.other => 'Meaning',
  };
}
