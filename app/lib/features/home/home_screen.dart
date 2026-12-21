import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';

/// Home & Learn Path screen showing today's goal, due review CTA, Lesson 1
/// start/resume card, and concept mastery preview (`docs/ui/DESIGN.md` S2).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progressAsync = ref.watch(learnerProgressProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();

    return contentAsync.when(
      loading: () => Center(
        child: Text(l10n.appTitle, style: context.appTypography.title),
      ),
      error: (err, _) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Text('$err'),
        ),
      ),
      data: (content) {
        final progress = progressAsync.value;
        final dueCount = progress?.dueCount ?? 0;
        final todayScored = progress?.todayScoredCount ?? 0;
        final lessons = content.lessons.toList()
          ..sort((a, b) => a.order.compareTo(b.order));
        final firstLesson = lessons.first;
        final session = progress?.lessonSessions[firstLesson.id];
        final cursor = (session?.cursor ?? 0).clamp(
          0,
          firstLesson.steps.length,
        );
        final isCompleted = cursor >= firstLesson.steps.length;
        final isInProgress = cursor > 0 && !isCompleted;

        final practicedConcepts = firstLesson.conceptIds.where((id) {
          final label = progress?.masteryByConcept[id] ?? MasteryLabel.newItem;
          return label != MasteryLabel.newItem;
        }).length;

        final supportCode = settings.supportLocaleCode;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxExamContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.homeTodayTitle,
                          style: context.appTypography.title,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          l10n.homeGoalSummary(
                            settings.dailyGoalMinutes,
                            todayScored,
                          ),
                          style: AppTypography.tabular(
                            context.appTypography.bodyMedium,
                          ),
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                        const SizedBox(height: AppSpacing.space3),
                        _WeeklyConsistencyRow(
                          activeDays: progress?.activeDaysLast7 ?? const {},
                          nowUtc:
                              progress?.generatedAtUtc ??
                              DateTime.now().toUtc(),
                        ),
                      ],
                    ),
                  ),
                ),
                if (dueCount > 0) ...[
                  const SizedBox(height: AppSpacing.space3),
                  _DueReviewBannerCard(
                    dueCount: dueCount,
                    onReviewNow: () => context.push(AppRoutes.reviewSession),
                  ),
                ],
                const SizedBox(height: AppSpacing.space4),
                Text(
                  l10n.homePathHeading,
                  style: context.appTypography.title,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
                const SizedBox(height: AppSpacing.space3),
                _LessonCard(
                  lesson: firstLesson,
                  content: content,
                  supportLocaleCode: supportCode,
                  cursor: cursor,
                  isInProgress: isInProgress,
                  isCompleted: isCompleted,
                  practicedConcepts: practicedConcepts,
                  masteryByConcept: progress?.masteryByConcept ?? const {},
                  onStartOrResume: () =>
                      context.push(AppRoutes.lesson(firstLesson.id)),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DueReviewBannerCard extends StatelessWidget {
  const _DueReviewBannerCard({
    required this.dueCount,
    required this.onReviewNow,
  });

  final int dueCount;
  final VoidCallback onReviewNow;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.space4),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: AppRadii.cardBorder,
        border: Border.all(color: colors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.style_rounded, color: colors.onPrimaryContainer),
              const SizedBox(width: AppSpacing.space2),
              Expanded(
                child: Text(
                  l10n.homeDueTitle(dueCount),
                  style: AppTypography.tabular(
                    context.appTypography.title.copyWith(
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.space3),
          FilledButton(
            key: const Key('home_review_now_button'),
            onPressed: onReviewNow,
            child: Text(l10n.homeReviewNow),
          ),
        ],
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.content,
    required this.supportLocaleCode,
    required this.cursor,
    required this.isInProgress,
    required this.isCompleted,
    required this.practicedConcepts,
    required this.masteryByConcept,
    required this.onStartOrResume,
  });

  final ContentLesson lesson;
  final ContentRepository content;
  final String supportLocaleCode;
  final int cursor;
  final bool isInProgress;
  final bool isCompleted;
  final int practicedConcepts;
  final Map<String, MasteryLabel> masteryByConcept;
  final VoidCallback onStartOrResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final itTitle = lesson.title('it').text;
    final supportTitle = lesson.title(supportLocaleCode);
    final ctaLabel = isInProgress
        ? l10n.homeResumeLesson
        : isCompleted
        ? l10n.homePractiseAgain
        : l10n.homeStartLesson;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(itTitle, style: context.appTypography.headline),
            const SizedBox(height: AppSpacing.space1),
            Text(
              supportTitle.text,
              style: AppTypography.forText(
                context.appTypography.bodyLarge.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                supportTitle.text,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space3),
            LinearProgressIndicator(
              value: lesson.steps.isEmpty ? 0 : cursor / lesson.steps.length,
              minHeight: 6,
              backgroundColor: colors.surfaceContainerHigh,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              '${l10n.homeLessonProgress(cursor, lesson.steps.length)} · '
              '${l10n.homeConceptsPractised(practicedConcepts, lesson.conceptIds.length)}',
              style: AppTypography.tabular(context.appTypography.caption),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space3),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (final conceptId in lesson.conceptIds)
                  _ConceptPreviewPill(
                    concept: content.getConcept(conceptId)!,
                    mastery:
                        masteryByConcept[conceptId] ?? MasteryLabel.newItem,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.space4),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: Key('home_lesson_cta_${lesson.id}'),
                onPressed: onStartOrResume,
                child: Text(ctaLabel),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ConceptPreviewPill extends StatelessWidget {
  const _ConceptPreviewPill({required this.concept, required this.mastery});

  final ContentConcept concept;
  final MasteryLabel mastery;

  @override
  Widget build(BuildContext context) {
    final tone = context.semanticColors.toneForMastery(mastery);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: AppSpacing.space1,
      ),
      decoration: BoxDecoration(
        color: tone.fill,
        borderRadius: AppRadii.chipBorder,
        border: Border.all(color: tone.border),
      ),
      child: Text(
        concept.displayIt,
        style: context.appTypography.caption.copyWith(color: tone.ink),
      ),
    );
  }
}

class _WeeklyConsistencyRow extends StatelessWidget {
  const _WeeklyConsistencyRow({required this.activeDays, required this.nowUtc});

  final Set<DateTime> activeDays;
  final DateTime nowUtc;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final today = DateTime.utc(nowUtc.year, nowUtc.month, nowUtc.day);
    final days = List.generate(7, (i) => today.subtract(Duration(days: 6 - i)));

    return Semantics(
      label: l10n.homeWeeklyDaysSemantics(activeDays.length),
      excludeSemantics: true,
      child: Wrap(
        spacing: AppSpacing.space2,
        runSpacing: AppSpacing.space2,
        children: [
          for (final day in days)
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: activeDays.contains(day)
                    ? colors.primary
                    : colors.surfaceContainerHigh,
                borderRadius: AppRadii.chipBorder,
                border: Border.all(
                  color: activeDays.contains(day)
                      ? colors.primary
                      : colors.outlineVariant,
                ),
              ),
              child: Icon(
                activeDays.contains(day)
                    ? Icons.check_rounded
                    : Icons.remove_rounded,
                size: 16,
                color: activeDays.contains(day)
                    ? colors.onPrimary
                    : colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
