import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../core/content/official_explanations_repository.dart';
import '../../core/content/signs_repository.dart';
import '../../ui/ui.dart';
import '../signs/sign_detail_screen.dart';

/// Displays the optional "Why?" explanation for an official Patente B question
/// (`AG-011C`), and — when the question has a figure linked to a bundled road
/// sign — an "About this sign" button linking to [SignDetailScreen].
class OfficialExplanationSection extends StatelessWidget {
  const OfficialExplanationSection({
    super.key,
    this.explanation,
    this.matchedSign,
    required this.supportLocaleCode,
  });

  final OfficialQuestionExplanation? explanation;
  final RoadSign? matchedSign;
  final String supportLocaleCode;

  void _openSignDetail(BuildContext context, RoadSign sign) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(AppRoutes.signDetail(sign.id));
    } else {
      Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => SignDetailScreen(signId: sign.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (explanation == null && matchedSign == null) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final support = explanation?.supportText(supportLocaleCode).trim() ?? '';
    final whyIt = explanation?.whyIt.trim() ?? '';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (explanation != null && (support.isNotEmpty || whyIt.isNotEmpty))
          Card(
            key: const Key('exam_explanation_card'),
            color: colors.surfaceContainerLow,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                      const SizedBox(width: AppSpacing.space1),
                      Expanded(
                        child: Text(
                          l10n.examWhyHeading,
                          style: context.appTypography.labelLarge.copyWith(
                            color: colors.primary,
                          ),
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ),
                    ],
                  ),
                  if (support.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      support,
                      key: const Key('exam_explanation_support_text'),
                      style: AppTypography.forText(
                        context.appTypography.bodyMedium,
                        support,
                      ),
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                  ],
                  if (whyIt.isNotEmpty && whyIt != support) ...[
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      whyIt,
                      key: const Key('exam_explanation_it_text'),
                      style: context.appTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        if (matchedSign != null) ...[
          if (explanation != null) const SizedBox(height: AppSpacing.space2),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton.icon(
              key: const Key('exam_about_sign_button'),
              onPressed: () => _openSignDetail(context, matchedSign!),
              icon: const Icon(Icons.signpost_outlined, size: 18),
              label: Text(
                '${l10n.examAboutThisSign}: ${matchedSign!.nameIt}',
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ),
        ],
      ],
    );
  }
}
