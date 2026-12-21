// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:learning/learning.dart';

import '../contracts/ui_speech_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/localized_text.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import '../widgets/audio_control_bar.dart';
import '../widgets/concept_media_frame.dart';
import '../widgets/confidence_rating_bar.dart';
import '../widgets/localized_fallback_text.dart';
import '../widgets/mastery_chip.dart';
import '../widgets/semantic_feedback_banner.dart';
import 'app_destination.dart';
import 'app_shell.dart';

/// Fake-backed showcase of [AppShell] and the AG-001 shared widgets.
///
/// Used by golden tests, 200% text-scale tests, semantics tests, and previews
/// until AG-002..AG-004 and Codex's COD-002..COD-004 land.
class AppShellShowcase extends StatefulWidget {
  const AppShellShowcase({
    super.key,
    required this.speechController,
    this.initialDestination = AppDestination.learn,
    this.dueCount = 4,
    this.onOpenSettings,
  });

  final UiSpeechController speechController;
  final AppDestination initialDestination;
  final int dueCount;
  final VoidCallback? onOpenSettings;

  @override
  State<AppShellShowcase> createState() => _AppShellShowcaseState();
}

class _AppShellShowcaseState extends State<AppShellShowcase> {
  late AppDestination _selected = widget.initialDestination;
  Confidence? _selectedConfidence;
  int _settingsTapCount = 0;

  static const _roadMeaning = LocalizedString(
    it: 'Via destinata alla circolazione.',
    en: 'The whole road, including the pavement — not just where cars drive.',
  );

  static const _roadTitle = LocalizedString(
    it: 'La strada e le sue parti',
    en: 'The road and its parts',
    ne: 'सडक र यसका भागहरू',
  );

  void _handleOpenSettings() {
    setState(() => _settingsTapCount++);
    widget.onOpenSettings?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final windowClass = WindowClass.of(context);
    final horizontalPad = windowClass == WindowClass.compact
        ? AppSpacing.space4
        : AppSpacing.space5;

    return AppShell(
      selectedDestination: _selected,
      onDestinationSelected: (d) => setState(() => _selected = d),
      onOpenSettings: _handleOpenSettings,
      dueCount: widget.dueCount,
      showDraftBadge: true,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxFocusedContentWidth,
          ),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(horizontalPad),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              'la strada',
                              style: context.appTypography.italianPrompt,
                            ),
                            const MasteryChip(label: MasteryLabel.practising),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        LocalizedFallbackText(
                          content: _roadTitle,
                          style: context.appTypography.title,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        const ConceptMediaFrame(
                          italianTerm: 'la strada',
                          altText: LocalizedString(
                            en: 'Entire road including adjacent pavement',
                            ne: 'फुटपाथसहितको सम्पूर्ण सडक',
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        AudioControlBar(
                          controller: widget.speechController,
                          italianText: 'la strada',
                          ipaHint: 'la ˈstraːda',
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        LocalizedFallbackText(
                          content: _roadMeaning,
                          style: context.appTypography.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                SemanticFeedbackBanner(
                  verdict: FeedbackVerdict.incorrect,
                  wrongInput: 'la corsia',
                  acceptedAnswer: 'la strada',
                  detail: _roadMeaning.en,
                  liveRegion: false,
                ),
                const SizedBox(height: AppSpacing.space4),
                ConfidenceRatingBar(
                  selected: _selectedConfidence,
                  showSchedulerOverrideNotice: true,
                  onSelect: (c) => setState(() => _selectedConfidence = c),
                  onContinueWithoutRating: () {},
                ),
                const SizedBox(height: AppSpacing.space4),
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: const [
                    MasteryChip(label: MasteryLabel.newItem),
                    MasteryChip(label: MasteryLabel.learning),
                    MasteryChip(label: MasteryLabel.practising),
                    MasteryChip(label: MasteryLabel.strong),
                    MasteryChip(label: MasteryLabel.needsReview),
                  ],
                ),
                if (_settingsTapCount > 0) ...[
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    '${l10n.navSettingsTooltip} (#$_settingsTapCount)',
                    style: AppTypography.tabular(
                      context.appTypography.caption.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
