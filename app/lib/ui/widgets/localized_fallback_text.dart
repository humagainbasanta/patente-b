// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../l10n/localized_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Renders explanatory content in the active support locale (`en` or `ne`).
///
/// When Nepali is selected and a Nepali string is missing or blank, renders the
/// English text together with a visible, bordered `"English (Nepali pending)"`
/// chip (`docs/CONTENT.md`, `docs/ui/DESIGN.md` §3.2).
class LocalizedFallbackText extends StatelessWidget {
  const LocalizedFallbackText({
    super.key,
    required this.content,
    this.localeOverride,
    this.style,
    this.textAlign,
  });

  final LocalizedString content;
  final Locale? localeOverride;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final activeLocale = localeOverride ?? Localizations.localeOf(context);
    final resolved = content.resolveForSupportLocale(activeLocale);
    final baseStyle = style ?? context.appTypography.bodyLarge;
    final adjustedStyle = AppTypography.forText(baseStyle, resolved.text);

    if (!resolved.isEnglishFallback) {
      return Text(
        resolved.text,
        style: adjustedStyle,
        textAlign: textAlign,
        textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
      );
    }

    final tone = context.semanticColors.fallback;
    final chipStyle = AppTypography.forText(
      context.appTypography.caption.copyWith(
        color: tone.ink,
        fontWeight: FontWeight.w600,
      ),
      l10n.fallbackEnglishChip,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          label: l10n.fallbackEnglishSemantics,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.space2,
              vertical: AppSpacing.space1,
            ),
            decoration: BoxDecoration(
              color: tone.fill,
              borderRadius: AppRadii.chipBorder,
              border: Border.all(color: tone.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.translate_rounded, size: 15, color: tone.ink),
                const SizedBox(width: AppSpacing.space1),
                Flexible(
                  child: Text(
                    l10n.fallbackEnglishChip,
                    style: chipStyle,
                    softWrap: true,
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          resolved.text,
          style: adjustedStyle,
          textAlign: textAlign,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
      ],
    );
  }
}
