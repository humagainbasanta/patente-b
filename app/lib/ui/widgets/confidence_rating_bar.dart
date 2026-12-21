// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:learning/learning.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Three explicit confidence rating buttons mapped to [Confidence] from
/// `packages/learning` (`docs/ui/DESIGN.md` §4.3).
///
/// Automatically stacks vertically on compact screens or elevated text scales
/// (`≥ 1.25x`) so all labels wrap cleanly with `≥ 48dp` touch targets and
/// `≥ 8dp` separation.
class ConfidenceRatingBar extends StatelessWidget {
  const ConfidenceRatingBar({
    super.key,
    required this.onSelect,
    this.selected,
    this.showSchedulerOverrideNotice = false,
    this.onContinueWithoutRating,
  });

  final ValueChanged<Confidence> onSelect;
  final Confidence? selected;
  final bool showSchedulerOverrideNotice;
  final VoidCallback? onContinueWithoutRating;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = constraints.maxWidth < 520 || textScale >= 1.25;

        final buttons = [
          _ConfidenceOptionButton(
            label: l10n.confidenceNeedToLearn,
            icon: Icons.refresh_rounded,
            selected: selected == Confidence.needToLearn,
            accentFill: semantic.draft.fill,
            accentInk: semantic.draft.ink,
            accentBorder: semantic.draft.border,
            onPressed: () => onSelect(Confidence.needToLearn),
          ),
          _ConfidenceOptionButton(
            label: l10n.confidenceUnderstand,
            icon: Icons.thumb_up_alt_outlined,
            selected: selected == Confidence.understand,
            accentFill: colors.primaryContainer,
            accentInk: colors.onPrimaryContainer,
            accentBorder: colors.primary,
            onPressed: () => onSelect(Confidence.understand),
          ),
          _ConfidenceOptionButton(
            label: l10n.confidenceKnowWell,
            icon: Icons.verified_outlined,
            selected: selected == Confidence.knowWell,
            accentFill: semantic.correct.fill,
            accentInk: semantic.correct.ink,
            accentBorder: semantic.correct.border,
            onPressed: () => onSelect(Confidence.knowWell),
          ),
        ];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.confidencePrompt,
              style: AppTypography.forText(
                context.appTypography.labelLarge,
                l10n.confidencePrompt,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space2),
            if (stackVertically)
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  buttons[0],
                  const SizedBox(height: AppTouchTargets.minAdjacentGap),
                  buttons[1],
                  const SizedBox(height: AppTouchTargets.minAdjacentGap),
                  buttons[2],
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: buttons[0]),
                  const SizedBox(width: AppTouchTargets.minAdjacentGap),
                  Expanded(child: buttons[1]),
                  const SizedBox(width: AppTouchTargets.minAdjacentGap),
                  Expanded(child: buttons[2]),
                ],
              ),
            if (showSchedulerOverrideNotice) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                l10n.confidenceOverrideNotice,
                style: AppTypography.forText(
                  context.appTypography.caption,
                  l10n.confidenceOverrideNotice,
                ),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ],
            if (onContinueWithoutRating != null) ...[
              const SizedBox(height: AppSpacing.space3),
              FilledButton(
                onPressed: onContinueWithoutRating,
                child: Text(
                  l10n.actionContinue,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ConfidenceOptionButton extends StatelessWidget {
  const _ConfidenceOptionButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.accentFill,
    required this.accentInk,
    required this.accentBorder,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color accentFill;
  final Color accentInk;
  final Color accentBorder;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = selected ? accentFill : colors.surfaceContainerLow;
    final fg = selected ? accentInk : colors.onSurface;
    final borderColor = selected ? accentBorder : colors.outline;
    final borderWidth = selected ? 2.0 : 1.0;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: bg,
          foregroundColor: fg,
          minimumSize: const Size(
            AppTouchTargets.minSize,
            AppTouchTargets.minSize,
          ),
          side: BorderSide(color: borderColor, width: borderWidth),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.space3,
            vertical: AppSpacing.space3,
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20, color: fg),
            const SizedBox(width: AppSpacing.space2),
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                softWrap: true,
                style: AppTypography.forText(
                  context.appTypography.labelLarge.copyWith(color: fg),
                  label,
                ),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
