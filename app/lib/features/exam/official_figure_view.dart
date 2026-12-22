import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';

/// Displays an official Ministry exam figure (`assets/official/figures/*.jpg`)
/// with a tap-to-zoom interactive dialog (`AG-010`).
class OfficialFigureView extends StatelessWidget {
  const OfficialFigureView({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    this.maxHeight = 190,
  });

  final String assetPath;
  final String semanticLabel;
  final double maxHeight;

  void _openZoomDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        key: const Key('exam_figure_zoom_dialog'),
        insetPadding: const EdgeInsets.all(AppSpacing.space4),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      semanticLabel,
                      style: dialogContext.appTypography.labelLarge,
                    ),
                  ),
                  IconButton(
                    tooltip: l10n.draftDialogClose,
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 420),
                child: InteractiveViewer(
                  minScale: 1.0,
                  maxScale: 4.0,
                  child: Image.asset(
                    assetPath,
                    fit: BoxFit.contain,
                    semanticLabel: semanticLabel,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: '$semanticLabel — ${l10n.examTapToZoom}',
      child: Material(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadii.cardBorder,
        child: InkWell(
          key: const Key('exam_figure_tap_target'),
          borderRadius: AppRadii.cardBorder,
          onTap: () => _openZoomDialog(context),
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.space2),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: maxHeight),
                  child: Image.asset(
                    assetPath,
                    fit: BoxFit.contain,
                    semanticLabel: semanticLabel,
                    errorBuilder: (_, _, _) => const SizedBox(
                      height: 80,
                      child: Center(child: Icon(Icons.broken_image_outlined)),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space1),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.zoom_in_rounded,
                      size: 16,
                      color: colors.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppSpacing.space1),
                    Flexible(
                      child: Text(
                        l10n.examTapToZoom,
                        style: context.appTypography.caption,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
