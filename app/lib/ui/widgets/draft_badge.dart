// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Visibly labels draft content as `"Draft – not reviewed"` (ADR 0001).
///
/// Always pairs colour with [Icons.edit_note_rounded], explicit text, and a
/// border. Tapping opens an explanation dialog unless [interactive] is false.
class DraftBadge extends StatelessWidget {
  const DraftBadge({super.key, this.interactive = true});

  final bool interactive;

  Future<void> _showInfoDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Row(
          children: [
            Icon(
              Icons.edit_note_rounded,
              color: dialogContext.semanticColors.draft.ink,
            ),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: Text(
                l10n.draftDialogTitle,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Text(
            l10n.draftDialogBody,
            style: dialogContext.appTypography.bodyLarge,
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.draftDialogClose),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = context.semanticColors.draft;
    final labelStyle = AppTypography.forText(
      context.appTypography.caption.copyWith(
        color: tone.ink,
        fontWeight: FontWeight.w600,
      ),
      l10n.draftBadgeLabel,
    );

    final pill = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space3,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(color: tone.border, width: 1.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.edit_note_rounded, size: 16, color: tone.ink),
          const SizedBox(width: AppSpacing.space1),
          Flexible(
            child: Text(
              l10n.draftBadgeLabel,
              style: labelStyle,
              softWrap: true,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
          ),
        ],
      ),
    );

    if (!interactive) {
      return Semantics(label: l10n.draftBadgeLabel, child: pill);
    }

    return Semantics(
      button: true,
      label: l10n.draftBadgeLabel,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppRadii.pillBorder,
          onTap: () => _showInfoDialog(context),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppTouchTargets.minSize,
              minWidth: AppTouchTargets.minSize,
            ),
            child: Align(
              alignment: Alignment.centerLeft,
              widthFactor: 1,
              child: pill,
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width calm notice banner for draft lessons or practice decks.
class DraftContentBanner extends StatelessWidget {
  const DraftContentBanner({super.key, this.trailing});

  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = context.semanticColors.draft;

    return Semantics(
      container: true,
      label: '${l10n.draftBadgeLabel}. ${l10n.draftDialogBody}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.space3),
        decoration: BoxDecoration(
          color: tone.fill,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(color: tone.border, width: 1.5),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.edit_note_rounded, color: tone.ink),
            const SizedBox(width: AppSpacing.space2),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    l10n.draftBadgeLabel,
                    style: AppTypography.forText(
                      context.appTypography.labelLarge.copyWith(
                        color: tone.ink,
                      ),
                      l10n.draftBadgeLabel,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                  const SizedBox(height: AppSpacing.space1),
                  Text(
                    l10n.draftDialogBody,
                    style: AppTypography.forText(
                      context.appTypography.caption.copyWith(color: tone.ink),
                      l10n.draftDialogBody,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: AppSpacing.space2),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
