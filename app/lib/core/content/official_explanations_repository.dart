import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Optional explanation for an official Patente B true/false question
/// (`AG-011C`), sourced from `assets/official/explanations.json` when present.
@immutable
class OfficialQuestionExplanation {
  const OfficialQuestionExplanation({
    required this.questionId,
    required this.whyIt,
    required this.whyEn,
    required this.whyNe,
    this.review = 'draft',
  });

  final int questionId;
  final String whyIt;
  final String whyEn;
  final String whyNe;
  final String review;

  bool get isDraft => review != 'approved' && review != 'published';

  /// Returns the explanation in the learner's selected support locale, falling
  /// back to English if Nepali is empty.
  String supportText(String supportLocaleCode) => switch (supportLocaleCode) {
    'it' => whyIt,
    'ne' => whyNe.trim().isNotEmpty ? whyNe : whyEn,
    _ => whyEn,
  };
}

/// Immutable in-memory lookup for optional official question explanations.
/// Gracefully loads as empty when `assets/official/explanations.json` is not
/// bundled yet.
class OfficialExplanationsRepository {
  const OfficialExplanationsRepository._(this._byQuestionId);

  const OfficialExplanationsRepository.empty() : _byQuestionId = const {};

  static const assetKey = 'assets/official/explanations.json';

  final Map<int, OfficialQuestionExplanation> _byQuestionId;

  bool get isEmpty => _byQuestionId.isEmpty;
  int get length => _byQuestionId.length;

  OfficialQuestionExplanation? forQuestion(int questionId) =>
      _byQuestionId[questionId];

  /// Loads `assets/official/explanations.json` if present; returns an empty
  /// repository without throwing if the optional asset is absent.
  static Future<OfficialExplanationsRepository> load({
    AssetBundle? bundle,
  }) async {
    try {
      final raw = await (bundle ?? rootBundle).loadString(assetKey);
      return fromJsonString(raw);
    } catch (_) {
      return const OfficialExplanationsRepository.empty();
    }
  }

  static OfficialExplanationsRepository fromJsonString(String source) {
    final decoded = jsonDecode(source);
    if (decoded is! Map) {
      throw const FormatException('explanations.json must be a JSON object');
    }
    final byId = <int, OfficialQuestionExplanation>{};
    for (final entry in decoded.entries) {
      final qid = int.tryParse(entry.key.toString());
      final val = entry.value;
      if (qid == null || val is! Map) continue;
      final whyIt = (val['why_it'] as String?)?.trim() ?? '';
      final whyEn = (val['why_en'] as String?)?.trim() ?? '';
      final whyNe = (val['why_ne'] as String?)?.trim() ?? '';
      if (whyIt.isEmpty && whyEn.isEmpty && whyNe.isEmpty) continue;
      byId[qid] = OfficialQuestionExplanation(
        questionId: qid,
        whyIt: whyIt,
        whyEn: whyEn,
        whyNe: whyNe,
        review: (val['review'] as String?)?.trim() ?? 'draft',
      );
    }
    return OfficialExplanationsRepository._(Map.unmodifiable(byId));
  }
}
