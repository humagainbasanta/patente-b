import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/learner_progress_snapshot.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';

/// Offline Settings screen (`docs/ui/DESIGN.md` S8): language, daily goal,
/// audio speed & offline voice check, accessibility, content status, export,
/// and two-step reset confirmation.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  Future<void> _showExportDialog(
    BuildContext context,
    WidgetRef ref,
    AppSettings settings,
  ) async {
    final l10n = AppLocalizations.of(context);
    final cached = ref.read(learnerProgressProvider).value;
    final LearnerProgressSnapshot progress =
        cached ?? await ref.read(learnerProgressProvider.future);
    final json = LearnerProgressQueries.exportProgressJson(
      snapshot: progress,
      settingsJson: settings.toJson(),
    );
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsExportButton),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  l10n.settingsExportWarning,
                  style: dialogContext.appTypography.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.space3),
                SelectableText(
                  json,
                  style: dialogContext.appTypography.caption,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (dialogContext.mounted) Navigator.of(dialogContext).pop();
            },
            child: const Text('Copy JSON'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.draftDialogClose),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmReset(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsResetTitle),
        content: Text(l10n.settingsResetBody),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('settings_confirm_reset_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.settingsResetConfirm),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(appSettingsProvider.notifier).resetAllProgressAndReports();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.settingsResetDone)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final content = ref.watch(contentRepositoryProvider).value;
    final speech = ref.watch(uiSpeechControllerProvider);
    final notifier = ref.read(appSettingsProvider.notifier);
    final scalePercent = (MediaQuery.textScalerOf(context).scale(100)).round();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxFocusedContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                _SectionHeader(title: l10n.settingsLanguageSection),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsSupportLanguage,
                          style: context.appTypography.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: [
                            ChoiceChip(
                              key: const Key('settings_lang_en'),
                              label: Text(l10n.onboardingLangEnglish),
                              selected: settings.supportLocaleCode == 'en',
                              onSelected: (_) =>
                                  notifier.setSupportLocale('en'),
                            ),
                            ChoiceChip(
                              key: const Key('settings_lang_ne'),
                              label: Text(l10n.onboardingLangNepali),
                              selected: settings.supportLocaleCode == 'ne',
                              onSelected: (_) =>
                                  notifier.setSupportLocale('ne'),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space4),
                        Text(
                          l10n.settingsDailyGoal,
                          style: context.appTypography.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: [
                            for (final minutes in const [5, 10, 15, 20])
                              ChoiceChip(
                                label: Text(
                                  l10n.onboardingGoalMinutes(minutes),
                                ),
                                selected: settings.dailyGoalMinutes == minutes,
                                onSelected: (_) =>
                                    notifier.setDailyGoalMinutes(minutes),
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsAllowNewBacklog),
                          value: settings.allowNewDespiteBacklog,
                          onChanged: notifier.setAllowNewDespiteBacklog,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                _SectionHeader(title: l10n.settingsAudioSection),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.settingsDefaultSpeed,
                          style: context.appTypography.labelLarge,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: [
                            ChoiceChip(
                              label: Text(l10n.settingsSpeedNormal),
                              selected: settings.defaultSpeechRate == 1.0,
                              onSelected: (_) =>
                                  notifier.setDefaultSpeechRate(1.0),
                            ),
                            ChoiceChip(
                              label: Text(l10n.settingsSpeedSlow),
                              selected: settings.defaultSpeechRate == 0.75,
                              onSelected: (_) =>
                                  notifier.setDefaultSpeechRate(0.75),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        AudioControlBar(
                          controller: speech,
                          italianText: 'La strada è lunga.',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                _SectionHeader(title: l10n.settingsAccessibilitySection),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SwitchListTile(
                          key: const Key('settings_high_contrast_switch'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsHighContrast),
                          value: settings.highContrast,
                          onChanged: notifier.setHighContrast,
                        ),
                        SwitchListTile(
                          key: const Key('settings_reduce_motion_switch'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(l10n.settingsReduceMotion),
                          value: settings.reduceMotion,
                          onChanged: notifier.setReduceMotion,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          l10n.settingsFontScaleInfo(scalePercent),
                          style: context.appTypography.caption,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                _SectionHeader(title: l10n.settingsContentSection),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (content != null)
                          Text(
                            'Pack: ${content.packId} · ${content.version} (${content.contentStatus})',
                            style: context.appTypography.bodyMedium,
                          ),
                        const SizedBox(height: AppSpacing.space2),
                        const DraftBadge(),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          l10n.settingsOfflinePromise,
                          style: context.appTypography.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                _SectionHeader(title: l10n.settingsDataSection),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        OutlinedButton(
                          key: const Key('settings_export_button'),
                          onPressed: () =>
                              _showExportDialog(context, ref, settings),
                          child: Text(l10n.settingsExportButton),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        OutlinedButton(
                          key: const Key('settings_reset_button'),
                          onPressed: () => _confirmReset(context, ref),
                          child: Text(l10n.settingsResetButton),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.space2),
      child: Text(
        title,
        style: context.appTypography.title,
        textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
      ),
    );
  }
}
