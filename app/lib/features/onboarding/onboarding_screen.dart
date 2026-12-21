import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';

/// 3-step offline onboarding: support language (EN/NE), offline Italian voice
/// check, and daily study goal (`docs/ui/DESIGN.md` S1).
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  int _step = 0;
  String _selectedLocale = 'en';
  int _dailyGoalMinutes = 10;
  bool _voiceChecked = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final settings = ref.read(appSettingsProvider).value;
      if (settings != null) {
        _selectedLocale = settings.supportLocaleCode;
        _dailyGoalMinutes = settings.dailyGoalMinutes;
      }
      _initialized = true;
    }
  }

  Future<void> _selectLocale(String code) async {
    setState(() => _selectedLocale = code);
    await ref.read(appSettingsProvider.notifier).setSupportLocale(code);
  }

  Future<void> _goToStep(int next) async {
    setState(() => _step = next);
    if (next == 1 && !_voiceChecked) {
      _voiceChecked = true;
      await ref.read(uiSpeechControllerProvider).refreshStatus();
    }
  }

  Future<void> _finish() async {
    await ref
        .read(appSettingsProvider.notifier)
        .completeOnboarding(
          supportLocaleCode: _selectedLocale,
          dailyGoalMinutes: _dailyGoalMinutes,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final speech = ref.watch(uiSpeechControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.onboardingStepOf(_step + 1, 3),
          style: AppTypography.tabular(context.appTypography.labelLarge),
        ),
        actions: [
          TextButton(
            key: const Key('onboarding_skip_button'),
            onPressed: _finish,
            child: Text(l10n.onboardingSkip),
          ),
        ],
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxFocusedContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: (_step + 1) / 3,
                  minHeight: 4,
                  backgroundColor: colors.surfaceContainerHigh,
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: switch (_step) {
                      0 => _buildLanguageStep(context, l10n),
                      1 => _buildVoiceStep(context, l10n, speech),
                      _ => _buildGoalStep(context, l10n),
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      if (_step > 0)
                        OutlinedButton(
                          key: const Key('onboarding_back_button'),
                          onPressed: () => _goToStep(_step - 1),
                          child: Text(l10n.actionBack),
                        ),
                      FilledButton(
                        key: Key(
                          _step < 2
                              ? 'onboarding_next_button'
                              : 'onboarding_finish_button',
                        ),
                        onPressed: _step < 2
                            ? () => _goToStep(_step + 1)
                            : _finish,
                        child: Text(
                          _step < 2
                              ? l10n.actionContinue
                              : l10n.onboardingStartLearning,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLanguageStep(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.directions_car_outlined, size: 40, color: colors.primary),
        const SizedBox(height: AppSpacing.space3),
        Text(
          l10n.onboardingWelcomeTitle,
          style: context.appTypography.headline,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          l10n.onboardingScopeNotice,
          style: context.appTypography.bodyMedium,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space5),
        Text(
          l10n.onboardingLanguagePrompt,
          style: context.appTypography.title,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space3),
        _SelectableOptionCard(
          key: const Key('onboarding_lang_en'),
          title: l10n.onboardingLangEnglish,
          subtitle: l10n.onboardingLangEnglishDesc,
          selected: _selectedLocale == 'en',
          onTap: () => _selectLocale('en'),
        ),
        const SizedBox(height: AppSpacing.space3),
        _SelectableOptionCard(
          key: const Key('onboarding_lang_ne'),
          title: l10n.onboardingLangNepali,
          subtitle: l10n.onboardingLangNepaliDesc,
          selected: _selectedLocale == 'ne',
          onTap: () => _selectLocale('ne'),
        ),
      ],
    );
  }

  Widget _buildVoiceStep(
    BuildContext context,
    AppLocalizations l10n,
    UiSpeechController speech,
  ) {
    return ListenableBuilder(
      listenable: speech,
      builder: (context, _) {
        final ready =
            speech.status == UiSpeechStatus.ready ||
            speech.status == UiSpeechStatus.speaking;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.onboardingVoiceTitle,
              style: context.appTypography.headline,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.onboardingVoiceDesc,
              style: context.appTypography.bodyLarge,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space4),
            if (ready) ...[
              SemanticFeedbackBanner(
                verdict: FeedbackVerdict.correct,
                titleOverride: l10n.onboardingVoiceReady,
                detail: 'La strada è lunga.',
                liveRegion: false,
              ),
              const SizedBox(height: AppSpacing.space3),
            ],
            AudioControlBar(
              controller: speech,
              italianText: 'La strada è lunga.',
              ipaHint: 'la ˈstraːda ɛ ˈluŋɡa',
            ),
          ],
        );
      },
    );
  }

  Widget _buildGoalStep(BuildContext context, AppLocalizations l10n) {
    const goals = [5, 10, 15, 20];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.onboardingGoalTitle,
          style: context.appTypography.headline,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space2),
        Text(
          l10n.onboardingGoalDesc,
          style: context.appTypography.bodyLarge,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space4),
        for (final minutes in goals) ...[
          _SelectableOptionCard(
            key: Key('onboarding_goal_$minutes'),
            title: l10n.onboardingGoalMinutes(minutes),
            selected: _dailyGoalMinutes == minutes,
            onTap: () => setState(() => _dailyGoalMinutes = minutes),
          ),
          const SizedBox(height: AppSpacing.space2),
        ],
      ],
    );
  }
}

class _SelectableOptionCard extends StatelessWidget {
  const _SelectableOptionCard({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = selected ? colors.primaryContainer : colors.surfaceContainerLow;
    final fg = selected ? colors.onPrimaryContainer : colors.onSurface;
    final border = selected ? colors.primary : colors.outline;

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle == null ? title : '$title. $subtitle',
      child: Material(
        color: bg,
        borderRadius: AppRadii.cardBorder,
        child: InkWell(
          borderRadius: AppRadii.cardBorder,
          onTap: onTap,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: AppTouchTargets.minOptionHeight,
            ),
            padding: const EdgeInsets.all(AppSpacing.space4),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: border, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: fg,
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        title,
                        style: AppTypography.forText(
                          context.appTypography.labelLarge.copyWith(color: fg),
                          title,
                        ),
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          subtitle!,
                          style: AppTypography.forText(
                            context.appTypography.caption.copyWith(color: fg),
                            subtitle!,
                          ),
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ],
                    ],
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

/// Extension used by Settings to keep locale names consistent.
extension AppSettingsDisplay on AppSettings {
  bool get isNepali => supportLocaleCode == 'ne';
}
