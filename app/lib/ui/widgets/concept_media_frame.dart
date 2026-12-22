import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../l10n/localized_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Displays a concept image/diagram with localized alt text or a calm
/// structured placeholder when media is pending (`docs/ui/DESIGN.md` §3.2).
class ConceptMediaFrame extends StatelessWidget {
  const ConceptMediaFrame({
    super.key,
    required this.italianTerm,
    this.imageAssetPath,
    this.altText,
    this.aspectRatio = 16 / 9,
    this.fit = BoxFit.cover,
  });

  final String italianTerm;
  final String? imageAssetPath;
  final LocalizedString? altText;
  final double aspectRatio;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final activeLocale = Localizations.localeOf(context);
    final semanticAlt =
        altText?.resolveForSupportLocale(activeLocale).text ??
        '$italianTerm — ${l10n.mediaPendingLabel}';

    Widget content;
    if (imageAssetPath == null || imageAssetPath!.trim().isEmpty) {
      content = _MediaPlaceholder(
        italianTerm: italianTerm,
        caption: l10n.mediaPendingLabel,
        icon: Icons.landscape_outlined,
      );
    } else {
      content = Image.asset(
        imageAssetPath!,
        fit: fit,
        semanticLabel: semanticAlt,
        errorBuilder: (context, error, stackTrace) => _MediaPlaceholder(
          italianTerm: italianTerm,
          caption: l10n.mediaErrorLabel,
          icon: Icons.broken_image_outlined,
        ),
      );
    }

    return Semantics(
      image: true,
      label: semanticAlt,
      excludeSemantics: true,
      child: ClipRRect(
        borderRadius: AppRadii.cardBorder,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            borderRadius: AppRadii.cardBorder,
            border: Border.all(color: colors.outlineVariant),
          ),
          child: AspectRatio(aspectRatio: aspectRatio, child: content),
        ),
      ),
    );
  }
}

class _MediaPlaceholder extends StatelessWidget {
  const _MediaPlaceholder({
    required this.italianTerm,
    required this.caption,
    required this.icon,
  });

  final String italianTerm;
  final String caption;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 32, color: colors.onSurfaceVariant),
            const SizedBox(height: AppSpacing.space2),
            Text(
              italianTerm,
              textAlign: TextAlign.center,
              style: context.appTypography.title.copyWith(
                color: colors.onSurface,
              ),
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              caption,
              textAlign: TextAlign.center,
              style: AppTypography.forText(
                context.appTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                caption,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
          ],
        ),
      ),
    );
  }
}
