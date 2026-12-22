import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../ui/ui.dart';

/// Offline Settings screen (`docs/ui/DESIGN.md` S8, AG-005b): language, daily
/// goal, audio speed & offline voice check, accessibility, content status,
/// local file export/import, and two-step reset confirmation.
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  bool _transferBusy = false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _exportProgress() async {
    if (_transferBusy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _transferBusy = true);
    try {
      final exported = await ref
          .read(learnerProgressTransferProvider)
          .exportToUserFile();
      if (!mounted) return;
      if (exported) _showMessage(l10n.settingsExportSuccess);
    } on PlatformException {
      if (!mounted) return;
      _showMessage(l10n.settingsExportError);
    } catch (_) {
      if (!mounted) return;
      _showMessage(l10n.settingsExportError);
    } finally {
      if (mounted) setState(() => _transferBusy = false);
    }
  }

  Future<void> _confirmAndImport() async {
    if (_transferBusy) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.settingsImportTitle),
        content: Text(
          l10n.settingsImportBody,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('settings_confirm_import_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.settingsImportConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _transferBusy = true);
    try {
      final imported = await ref
          .read(learnerProgressTransferProvider)
          .importFromUserFile();
      if (!mounted) return;
      if (imported) {
        ref.read(progressRevisionProvider.notifier).bump();
        _showMessage(l10n.settingsImportSuccess);
      }
    } on FormatException {
      if (!mounted) return;
      _showMessage(l10n.settingsImportInvalidFile);
    } on ArgumentError {
      if (!mounted) return;
      _showMessage(l10n.settingsImportInvalidFile);
    } on TypeError {
      if (!mounted) return;
      _showMessage(l10n.settingsImportInvalidFile);
    } catch (_) {
      if (!mounted) return;
      _showMessage(l10n.settingsImportError);
    } finally {
      if (mounted) setState(() => _transferBusy = false);
    }
  }

  Future<void> _confirmReset() async {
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
      if (mounted) _showMessage(l10n.settingsResetDone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final content = ref.watch(contentRepositoryProvider).value;
    final signsCount =
        ref.watch(signsRepositoryProvider).value?.signs.length ?? 0;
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
                        const SizedBox(height: AppSpacing.space2),
                        SwitchListTile(
                          key: const Key('settings_auto_play_switch'),
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            l10n.settingsAutoPlayWords,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                          value: settings.autoPlayAudio,
                          onChanged: notifier.setAutoPlayAudio,
                        ),
                        const SizedBox(height: AppSpacing.space2),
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
                _SectionHeader(title: l10n.settingsAboutSection),
                Card(
                  key: const Key('settings_about_card'),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          OfficialQuizRepository.attribution,
                          style: context.appTypography.bodyMedium,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        OutlinedButton.icon(
                          key: const Key('settings_signs_attribution_button'),
                          onPressed: () =>
                              context.push(AppRoutes.signsAttribution),
                          icon: const Icon(Icons.signpost_outlined, size: 18),
                          label: Text(l10n.signsAttributionButton(signsCount)),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          l10n.onboardingScopeNotice,
                          style: context.appTypography.caption,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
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
                        Text(
                          l10n.settingsExportWarning,
                          style: context.appTypography.caption,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        OutlinedButton(
                          key: const Key('settings_export_button'),
                          onPressed: _transferBusy ? null : _exportProgress,
                          child: Text(l10n.settingsExportButton),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        OutlinedButton(
                          key: const Key('settings_import_button'),
                          onPressed: _transferBusy ? null : _confirmAndImport,
                          child: Text(l10n.settingsImportButton),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        OutlinedButton(
                          key: const Key('settings_reset_button'),
                          onPressed: _transferBusy ? null : _confirmReset,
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
