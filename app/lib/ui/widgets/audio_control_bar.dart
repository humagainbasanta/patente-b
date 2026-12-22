import 'package:material_ui/material_ui.dart';

import '../contracts/ui_speech_controller.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Offline Italian pronunciation controls (`1.0x` normal and `0.75x` slow)
/// with optional one-shot auto-play (`AG-011D`) and an honest fallback and
/// install guide when no offline Italian voice is installed
/// (`docs/adr/0001-shared-contracts.md`, `docs/ui/DESIGN.md` §3.2).
class AudioControlBar extends StatefulWidget {
  const AudioControlBar({
    super.key,
    required this.controller,
    required this.italianText,
    this.ipaHint,
    this.normalRate = 1.0,
    this.slowRate = 0.75,
    this.autoPlay = false,
    this.autoPlayKey,
    this.playedKeys,
  });

  final UiSpeechController controller;
  final String italianText;
  final String? ipaHint;
  final double normalRate;
  final double slowRate;

  /// When true, automatically plays [italianText] once when this card appears
  /// for the first time (per [autoPlayKey], or [italianText] if omitted), then
  /// labels the primary button "Listen again". Never replays on rebuilds or
  /// when returning to an already-played key in [playedKeys].
  final bool autoPlay;
  final String? autoPlayKey;
  final Set<String>? playedKeys;

  @override
  State<AudioControlBar> createState() => _AudioControlBarState();
}

class _AudioControlBarState extends State<AudioControlBar> {
  final Set<String> _localPlayedKeys = {};

  String get _effectiveKey => widget.autoPlayKey ?? widget.italianText;

  bool get _hasAutoPlayed =>
      _localPlayedKeys.contains(_effectiveKey) ||
      (widget.playedKeys?.contains(_effectiveKey) ?? false);

  @override
  void initState() {
    super.initState();
    _maybeScheduleAutoPlay();
  }

  @override
  void didUpdateWidget(covariant AudioControlBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.autoPlayKey != widget.autoPlayKey ||
        oldWidget.italianText != widget.italianText ||
        (!oldWidget.autoPlay && widget.autoPlay)) {
      _maybeScheduleAutoPlay();
    }
  }

  void _maybeScheduleAutoPlay() {
    if (!widget.autoPlay) return;
    final status = widget.controller.status;
    if (status == UiSpeechStatus.noOfflineItalianVoice ||
        status == UiSpeechStatus.unavailable) {
      return;
    }
    final key = _effectiveKey;
    if (_localPlayedKeys.contains(key) ||
        (widget.playedKeys?.contains(key) ?? false)) {
      return;
    }
    _localPlayedKeys.add(key);
    widget.playedKeys?.add(key);
    final text = widget.italianText;
    final rate = widget.normalRate;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.controller.speak(text, rate: rate);
    });
  }

  Future<void> _showInstallGuide(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space2,
            AppSpacing.space4,
            AppSpacing.space5,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.audioInstallGuideTitle,
                style: sheetContext.appTypography.title,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.audioInstallGuideSteps,
                style: sheetContext.appTypography.bodyLarge,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              const SizedBox(height: AppSpacing.space4),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  FilledButton(
                    onPressed: () async {
                      await widget.controller.refreshStatus();
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop();
                      }
                    },
                    child: Text(l10n.audioRecheckButton),
                  ),
                  OutlinedButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    child: Text(l10n.draftDialogClose),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final l10n = AppLocalizations.of(context);
        final status = widget.controller.status;
        final isUnavailable =
            status == UiSpeechStatus.noOfflineItalianVoice ||
            status == UiSpeechStatus.unavailable;

        if (isUnavailable) {
          return _UnavailableVoiceCard(
            italianText: widget.italianText,
            ipaHint: widget.ipaHint,
            onOpenGuide: () => _showInstallGuide(context),
            onRecheck: widget.controller.refreshStatus,
          );
        }

        final isSpeakingThis =
            status == UiSpeechStatus.speaking &&
            widget.controller.activeText == widget.italianText;
        final speakingNormal =
            isSpeakingThis && widget.controller.activeRate == widget.normalRate;
        final speakingSlow =
            isSpeakingThis && widget.controller.activeRate == widget.slowRate;
        final primaryLabel = speakingNormal
            ? l10n.audioStopLabel
            : (_hasAutoPlayed
                  ? l10n.audioListenAgainLabel
                  : l10n.audioListenLabel);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Semantics(
                  button: true,
                  label: speakingNormal
                      ? l10n.audioStopSemantics
                      : l10n.audioListenSemantics,
                  child: FilledButton.tonal(
                    onPressed: () {
                      if (speakingNormal) {
                        widget.controller.stop();
                      } else {
                        widget.controller.speak(
                          widget.italianText,
                          rate: widget.normalRate,
                        );
                      }
                    },
                    child: _AdaptiveButtonContent(
                      icon: speakingNormal
                          ? Icons.stop_rounded
                          : Icons.volume_up_rounded,
                      label: primaryLabel,
                    ),
                  ),
                ),
                Semantics(
                  button: true,
                  label: speakingSlow
                      ? l10n.audioStopSemantics
                      : l10n.audioSlowSemantics,
                  child: OutlinedButton(
                    onPressed: () {
                      if (speakingSlow) {
                        widget.controller.stop();
                      } else {
                        widget.controller.speak(
                          widget.italianText,
                          rate: widget.slowRate,
                        );
                      }
                    },
                    child: _AdaptiveButtonContent(
                      icon: speakingSlow
                          ? Icons.stop_rounded
                          : Icons.slow_motion_video_rounded,
                      label: speakingSlow
                          ? l10n.audioStopLabel
                          : l10n.audioSlowLabel,
                    ),
                  ),
                ),
              ],
            ),
            if (isSpeakingThis) ...[
              const SizedBox(height: AppSpacing.space1),
              Semantics(
                liveRegion: true,
                child: Text(
                  l10n.audioSpeakingAnnouncement,
                  style: context.appTypography.caption,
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

class _AdaptiveButtonContent extends StatelessWidget {
  const _AdaptiveButtonContent({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.space2),
        Flexible(
          child: Text(
            label,
            softWrap: true,
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ),
      ],
    );
  }
}

class _UnavailableVoiceCard extends StatelessWidget {
  const _UnavailableVoiceCard({
    required this.italianText,
    required this.ipaHint,
    required this.onOpenGuide,
    required this.onRecheck,
  });

  final String italianText;
  final String? ipaHint;
  final VoidCallback onOpenGuide;
  final Future<UiSpeechStatus> Function() onRecheck;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tone = context.semanticColors.warning;

    return Semantics(
      container: true,
      label: '${l10n.audioUnavailableTitle}. ${l10n.audioUnavailableSubtitle}',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.space3),
        decoration: BoxDecoration(
          color: tone.fill,
          borderRadius: AppRadii.cardBorder,
          border: Border.all(color: tone.border, width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.volume_off_rounded, color: tone.ink),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    l10n.audioUnavailableTitle,
                    style: AppTypography.forText(
                      context.appTypography.labelLarge.copyWith(
                        color: tone.ink,
                      ),
                      l10n.audioUnavailableTitle,
                    ),
                    textHeightBehavior:
                        AppTypography.devanagariTextHeightBehavior,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              l10n.audioUnavailableSubtitle,
              style: AppTypography.forText(
                context.appTypography.caption.copyWith(color: tone.ink),
                l10n.audioUnavailableSubtitle,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            if (ipaHint != null && ipaHint!.trim().isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                '$italianText · /$ipaHint/',
                style: context.appTypography.bodyMedium.copyWith(
                  color: tone.ink,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                OutlinedButton(
                  onPressed: onOpenGuide,
                  child: _AdaptiveButtonContent(
                    icon: Icons.help_outline_rounded,
                    label: l10n.audioInstallGuideButton,
                  ),
                ),
                TextButton(
                  onPressed: onRecheck,
                  child: _AdaptiveButtonContent(
                    icon: Icons.refresh_rounded,
                    label: l10n.audioRecheckButton,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
