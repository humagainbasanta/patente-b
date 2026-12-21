// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Verdict states paired with icon, text, and border cues (`docs/ui/DESIGN.md` §2.1).
enum FeedbackVerdict { correct, correctWithWarning, incorrect, skipped }

/// Non-colour-only verdict banner used in lesson feedback sheets and reports.
class SemanticFeedbackBanner extends StatelessWidget {
  const SemanticFeedbackBanner({
    super.key,
    required this.verdict,
    this.titleOverride,
    this.detail,
    this.wrongInput,
    this.acceptedAnswer,
    this.liveRegion = true,
  });

  final FeedbackVerdict verdict;
  final String? titleOverride;
  final String? detail;
  final String? wrongInput;
  final String? acceptedAnswer;
  final bool liveRegion;

  SemanticTone _toneFor(AppSemanticColors s) => switch (verdict) {
    FeedbackVerdict.correct => s.correct,
    FeedbackVerdict.correctWithWarning => s.warning,
    FeedbackVerdict.incorrect => s.incorrect,
    FeedbackVerdict.skipped => s.skipped,
  };

  IconData _iconFor() => switch (verdict) {
    FeedbackVerdict.correct => Icons.check_circle_rounded,
    FeedbackVerdict.correctWithWarning => Icons.info_rounded,
    FeedbackVerdict.incorrect => Icons.cancel_rounded,
    FeedbackVerdict.skipped => Icons.visibility_rounded,
  };

  String _defaultTitle(AppLocalizations l10n) => switch (verdict) {
    FeedbackVerdict.correct => l10n.feedbackCorrect,
    FeedbackVerdict.correctWithWarning => l10n.feedbackCorrectWithWarning,
    FeedbackVerdict.incorrect => l10n.feedbackIncorrect,
    FeedbackVerdict.skipped => l10n.feedbackSkipped,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = _toneFor(context.semanticColors);
    final title = titleOverride ?? _defaultTitle(l10n);

    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.space4),
        decoration: BoxDecoration(
          color: tone.fill,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(color: tone.border, width: 2),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(_iconFor(), color: tone.ink, size: 24),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    title,
                    style: AppTypography.forText(
                      context.appTypography.title.copyWith(color: tone.ink),
                      title,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                ),
              ],
            ),
            if (wrongInput != null && wrongInput!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                wrongInput!,
                style: AppTypography.forText(
                  context.appTypography.bodyLarge.copyWith(
                    color: tone.ink,
                    decoration: TextDecoration.lineThrough,
                  ),
                  wrongInput!,
                ),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ],
            if (acceptedAnswer != null &&
                acceptedAnswer!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space1),
              Text(
                acceptedAnswer!,
                style: AppTypography.forText(
                  context.appTypography.bodyLarge.copyWith(
                    color: tone.ink,
                    fontWeight: FontWeight.w700,
                  ),
                  acceptedAnswer!,
                ),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ],
            if (detail != null && detail!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                detail!,
                style: AppTypography.forText(
                  context.appTypography.bodyMedium.copyWith(color: tone.ink),
                  detail!,
                ),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
