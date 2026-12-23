import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';
import '../lesson/lesson_step_helpers.dart';
import 'exam_history_card.dart';

/// Evidence-based Progress & Readiness dashboard (`docs/ui/DESIGN.md` S7).
class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progressAsync = ref.watch(learnerProgressProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();

    return progressAsync.when(
      loading: () => Center(child: Text(l10n.appTitle)),
      error: (err, _) => Center(child: Text('$err')),
      data: (progress) {
        final counts = progress.conceptMasteryCounts;
        final delayedRate = progress.delayedRecallRate;
        final mockScores = [
          for (final raw in settings.examHistory)
            ExamScore(
              policyId: (raw['policy_id'] as String?) ?? 'draft',
              correct: (raw['correct'] as int?) ?? 0,
              wrong: (raw['wrong'] as int?) ?? 0,
              unanswered: (raw['unanswered'] as int?) ?? 0,
              errors: (raw['errors'] as int?) ?? 0,
              passed: raw['passed'] == true,
            ),
        ];
        final fullMocks = settings.examHistory
            .where((e) => e['is_full_mock'] == true)
            .length;
        final ready = fullMocks >= 5 && examReadiness(mockScores, window: 5);

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxExamContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                Wrap(
                  spacing: AppSpacing.space3,
                  runSpacing: AppSpacing.space3,
                  children: [
                    _MetricCard(
                      label: l10n.progressDueNow,
                      value: '${progress.dueCount}',
                      icon: Icons.style_rounded,
                    ),
                    _MetricCard(
                      label: l10n.progressActiveWeek,
                      value: '${progress.activeDaysLast7.length} / 7',
                      icon: Icons.calendar_today_rounded,
                    ),
                    _MetricCard(
                      label: l10n.progressDelayedRecall,
                      value: delayedRate == null
                          ? '—'
                          : '${(delayedRate * 100).round()}%',
                      subtitle: delayedRate == null
                          ? l10n.progressNotEnoughData
                          : '${progress.delayedRecallCorrect} / ${progress.delayedRecallAttempts}',
                      icon: Icons.psychology_outlined,
                    ),
                  ],
                ),
                const ExamHistoryCard(),
                const SizedBox(height: AppSpacing.space4),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.progressMasteryHeading,
                          style: context.appTypography.title,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        for (final label in MasteryLabel.values) ...[
                          Row(
                            children: [
                              MasteryChip(label: label),
                              const Spacer(),
                              Text(
                                '${counts[label] ?? 0}',
                                style: AppTypography.tabular(
                                  context.appTypography.title,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.space2),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.progressErrorsHeading,
                          style: context.appTypography.title,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        if (progress.errorCounts.isEmpty)
                          Text(
                            l10n.progressNoErrorsYet,
                            style: context.appTypography.bodyMedium,
                          )
                        else
                          Wrap(
                            spacing: AppSpacing.space2,
                            runSpacing: AppSpacing.space2,
                            children: [
                              for (final entry in progress.errorCounts.entries)
                                Chip(
                                  label: Text(
                                    '${LessonStepHelpers.errorCategoryLabel(entry.key)}: ${entry.value}',
                                  ),
                                ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.progressReadinessHeading,
                          style: context.appTypography.title,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          ready
                              ? '5 / 5 recent full mocks passed'
                              : l10n.progressMocksCompleted(fullMocks),
                          style: AppTypography.tabular(
                            context.appTypography.bodyLarge,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.space2),
                        Text(
                          l10n.progressReadinessDisclaimer,
                          style: context.appTypography.caption,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.label,
    required this.value,
    required this.icon,
    this.subtitle,
  });

  final String label;
  final String value;
  final IconData icon;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 150, maxWidth: 280),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: colors.primary),
              const SizedBox(height: AppSpacing.space2),
              Text(
                value,
                style: AppTypography.tabular(context.appTypography.headline),
              ),
              const SizedBox(height: AppSpacing.space1),
              Text(
                label,
                style: context.appTypography.bodyMedium,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  subtitle!,
                  style: context.appTypography.caption,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
