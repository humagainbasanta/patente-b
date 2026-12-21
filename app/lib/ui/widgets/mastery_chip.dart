// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:learning/learning.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Displays a [MasteryLabel] with paired colour, icon, localized text, and
/// border — never relying on colour alone (`docs/ui/DESIGN.md` §2.1, §3.2).
class MasteryChip extends StatelessWidget {
  const MasteryChip({super.key, required this.label});

  final MasteryLabel label;

  IconData _iconFor(MasteryLabel label) => switch (label) {
    MasteryLabel.newItem => Icons.fiber_new_rounded,
    MasteryLabel.learning => Icons.school_rounded,
    MasteryLabel.practising => Icons.autorenew_rounded,
    MasteryLabel.strong => Icons.verified_rounded,
    MasteryLabel.needsReview => Icons.priority_high_rounded,
  };

  String _textFor(AppLocalizations l10n, MasteryLabel label) => switch (label) {
    MasteryLabel.newItem => l10n.masteryNew,
    MasteryLabel.learning => l10n.masteryLearning,
    MasteryLabel.practising => l10n.masteryPractising,
    MasteryLabel.strong => l10n.masteryStrong,
    MasteryLabel.needsReview => l10n.masteryNeedsReview,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = context.semanticColors.toneForMastery(label);
    final text = _textFor(l10n, label);
    final borderWidth = label == MasteryLabel.needsReview ? 1.5 : 1.0;

    return Semantics(
      label: l10n.masterySemantics(text),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space2,
          vertical: AppSpacing.space1,
        ),
        decoration: BoxDecoration(
          color: tone.fill,
          borderRadius: AppRadii.pillBorder,
          border: Border.all(color: tone.border, width: borderWidth),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(_iconFor(label), size: 15, color: tone.ink),
            const SizedBox(width: AppSpacing.space1),
            Flexible(
              child: Text(
                text,
                style: AppTypography.forText(
                  context.appTypography.caption.copyWith(
                    color: tone.ink,
                    fontWeight: FontWeight.w600,
                  ),
                  text,
                ),
                softWrap: true,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
