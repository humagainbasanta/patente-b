import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/sign_lessons_repository.dart';
import '../../ui/ui.dart';
import '../signs/sign_lesson_player_screen.dart';
import 'learning_units.dart';

/// Home & Multi-Lesson Learn Path screen (`docs/ui/DESIGN.md` S2, AG-006):
/// renders every lesson in the pack sorted by `order`, tracks prerequisites
/// (locked/unlocked), supports independent resume per lesson, and shows the
/// live due review banner.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progressAsync = ref.watch(learnerProgressProvider);
    final signLessons =
        ref.watch(signLessonsRepositoryProvider).value?.lessons ??
        const <SignLesson>[];
    final signSessions =
        ref.watch(signLessonSessionsProvider).value ??
        const <String, SessionState>{};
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
          ..sort((a, b) {
            final byOrder = a.order.compareTo(b.order);
            return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
          });
        final unitGroups = LearningUnitsCatalog.groupLessons(lessons);
        final supportCode = settings.supportLocaleCode;

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxExamContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space3,
              ),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space3),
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
                        const SizedBox(height: AppSpacing.space2),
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
                const SizedBox(height: AppSpacing.space2),
                Text(
                  l10n.homePathCountHeading(lessons.length),
                  style: context.appTypography.title,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
                const SizedBox(height: AppSpacing.space1),
                for (var g = 0; g < unitGroups.length; g++) ...[
                  Builder(
                    builder: (context) {
                      final group = unitGroups[g];
                      final doneInUnit = group.lessons.where((item) {
                        final cur =
                            (progress?.lessonSessions[item.lesson.id]?.cursor ??
                                    0)
                                .clamp(0, item.lesson.steps.length);
                        return item.lesson.steps.isNotEmpty &&
                            cur >= item.lesson.steps.length;
                      }).length;

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _UnitSectionHeader(
                            unit: group.unit,
                            chapterNumber: group.chapterNumber,
                            supportLocaleCode: supportCode,
                            completedLessons: doneInUnit,
                            totalLessons: group.lessons.length,
                          ),
                          const SizedBox(height: AppSpacing.space1),
                          for (var i = 0; i < group.lessons.length; i++) ...[
                            Builder(
                              builder: (context) {
                                final item = group.lessons[i];
                                final lesson = item.lesson;
                                final session =
                                    progress?.lessonSessions[lesson.id];
                                final cursor = (session?.cursor ?? 0).clamp(
                                  0,
                                  lesson.steps.length,
                                );
                                final isCompleted =
                                    lesson.steps.isNotEmpty &&
                                    cursor >= lesson.steps.length;
                                final isInProgress = cursor > 0 && !isCompleted;

                                final prerequisite = item.prerequisite;
                                var isUnlocked = true;
                                if (prerequisite != null) {
                                  final prevCursor =
                                      (progress
                                                  ?.lessonSessions[prerequisite
                                                      .id]
                                                  ?.cursor ??
                                              0)
                                          .clamp(0, prerequisite.steps.length);
                                  final prevDone =
                                      prerequisite.steps.isNotEmpty &&
                                      prevCursor >= prerequisite.steps.length;
                                  isUnlocked = prevDone || cursor > 0;
                                }

                                final practicedConcepts = lesson.conceptIds
                                    .where((id) {
                                      final label =
                                          progress?.masteryByConcept[id] ??
                                          MasteryLabel.newItem;
                                      return label != MasteryLabel.newItem;
                                    })
                                    .length;

                                return _LessonCard(
                                  lessonNumber: item.lessonNumber,
                                  lesson: lesson,
                                  content: content,
                                  supportLocaleCode: supportCode,
                                  cursor: cursor,
                                  isUnlocked: isUnlocked,
                                  prerequisiteTitle: prerequisite
                                      ?.title('it')
                                      .text,
                                  isInProgress: isInProgress,
                                  isCompleted: isCompleted,
                                  practicedConcepts: practicedConcepts,
                                  masteryByConcept:
                                      progress?.masteryByConcept ?? const {},
                                  onStartOrResume: isUnlocked
                                      ? () => context.push(
                                          AppRoutes.lesson(lesson.id),
                                        )
                                      : null,
                                );
                              },
                            ),
                            if (i + 1 < group.lessons.length)
                              const SizedBox(height: AppSpacing.space3),
                          ],
                        ],
                      );
                    },
                  ),
                  if (g + 1 < unitGroups.length)
                    const SizedBox(height: AppSpacing.space4),
                ],
                if (signLessons.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space4),
                  _RoadSignsChapterSection(
                    chapterNumber: unitGroups.length + 1,
                    lessons: signLessons,
                    sessions: signSessions,
                    supportLocaleCode: supportCode,
                  ),
                ],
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
    required this.lessonNumber,
    required this.lesson,
    required this.content,
    required this.supportLocaleCode,
    required this.cursor,
    required this.isUnlocked,
    required this.prerequisiteTitle,
    required this.isInProgress,
    required this.isCompleted,
    required this.practicedConcepts,
    required this.masteryByConcept,
    required this.onStartOrResume,
  });

  final int lessonNumber;
  final ContentLesson lesson;
  final ContentRepository content;
  final String supportLocaleCode;
  final int cursor;
  final bool isUnlocked;
  final String? prerequisiteTitle;
  final bool isInProgress;
  final bool isCompleted;
  final int practicedConcepts;
  final Map<String, MasteryLabel> masteryByConcept;
  final VoidCallback? onStartOrResume;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final itTitle = lesson.title('it').text;
    final supportTitle = lesson.title(supportLocaleCode);
    final ctaLabel = !isUnlocked
        ? l10n.homeLessonLocked
        : isInProgress
        ? l10n.homeResumeLesson
        : isCompleted
        ? l10n.homePractiseAgain
        : l10n.homeStartLesson;

    return Card(
      key: Key('home_lesson_card_${lesson.id}'),
      color: isUnlocked ? colors.surfaceContainerLow : colors.surfaceContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space1,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  l10n.homeLessonNumber(lessonNumber),
                  style: context.appTypography.caption.copyWith(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (!isUnlocked)
                  _StatusBadge(
                    icon: Icons.lock_outline_rounded,
                    label: l10n.homeLessonLocked,
                    fill: semantic.skipped.fill,
                    ink: semantic.skipped.ink,
                    border: semantic.skipped.border,
                  )
                else if (isCompleted)
                  _StatusBadge(
                    icon: Icons.check_circle_rounded,
                    label: l10n.homeLessonCompletedBadge,
                    fill: semantic.correct.fill,
                    ink: semantic.correct.ink,
                    border: semantic.correct.border,
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.space1),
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
            if (!isUnlocked && prerequisiteTitle != null) ...[
              const SizedBox(height: AppSpacing.space2),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: colors.onSurfaceVariant,
                  ),
                  const SizedBox(width: AppSpacing.space1),
                  Expanded(
                    child: Text(
                      l10n.homeLessonPrerequisiteHint(prerequisiteTitle!),
                      style: AppTypography.forText(
                        context.appTypography.caption,
                        l10n.homeLessonPrerequisiteHint(prerequisiteTitle!),
                      ),
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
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
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (final conceptId in lesson.conceptIds)
                  if (content.getConcept(conceptId) != null)
                    _ConceptPreviewPill(
                      concept: content.getConcept(conceptId)!,
                      mastery:
                          masteryByConcept[conceptId] ?? MasteryLabel.newItem,
                    ),
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                key: Key('home_lesson_cta_${lesson.id}'),
                onPressed: onStartOrResume,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!isUnlocked) ...[
                      const Icon(Icons.lock_outline_rounded, size: 18),
                      const SizedBox(width: AppSpacing.space2),
                    ],
                    Flexible(
                      child: Text(
                        ctaLabel,
                        softWrap: true,
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.icon,
    required this.label,
    required this.fill,
    required this.ink,
    required this.border,
  });

  final IconData icon;
  final String label;
  final Color fill;
  final Color ink;
  final Color border;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.space2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: AppRadii.pillBorder,
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: ink),
          const SizedBox(width: AppSpacing.space1),
          Text(
            label,
            style: AppTypography.forText(
              context.appTypography.caption.copyWith(
                color: ink,
                fontWeight: FontWeight.w600,
              ),
              label,
            ),
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ],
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

class _UnitSectionHeader extends StatelessWidget {
  const _UnitSectionHeader({
    required this.unit,
    required this.chapterNumber,
    required this.supportLocaleCode,
    required this.completedLessons,
    required this.totalLessons,
  });

  final LearningUnit unit;
  final int chapterNumber;
  final String supportLocaleCode;
  final int completedLessons;
  final int totalLessons;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final subtitle = unit.subtitle(supportLocaleCode);

    return Padding(
      key: Key('home_unit_${unit.id}'),
      padding: EdgeInsets.zero,
      child: Wrap(
        spacing: AppSpacing.space2,
        runSpacing: 2,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Icon(unit.icon, size: 18, color: colors.primary),
          Text(
            '${l10n.homeChapterLabel(chapterNumber)} · ${unit.titleIt}',
            style: context.appTypography.labelLarge.copyWith(
              color: colors.primary,
            ),
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
          if (subtitle != unit.titleIt)
            Text(
              subtitle,
              style: AppTypography.forText(
                context.appTypography.caption.copyWith(
                  color: colors.onSurfaceVariant,
                ),
                subtitle,
              ),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
          Text(
            '(${l10n.homeChapterProgress(completedLessons, totalLessons)})',
            style: AppTypography.tabular(context.appTypography.caption),
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ],
      ),
    );
  }
}

class _RoadSignsChapterSection extends StatelessWidget {
  const _RoadSignsChapterSection({
    required this.chapterNumber,
    required this.lessons,
    required this.sessions,
    required this.supportLocaleCode,
  });

  static const _roadSignsUnit = LearningUnit(
    id: 'unit_road_signs',
    order: 9,
    titleIt: 'Segnali stradali',
    titleEn: 'Road signs',
    titleNe: 'सडक सङ्केतहरू',
    icon: Icons.signpost_outlined,
    topicIds: {},
  );

  final int chapterNumber;
  final List<SignLesson> lessons;
  final Map<String, SessionState> sessions;
  final String supportLocaleCode;

  void _openSignLesson(BuildContext context, SignLesson lesson) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      router.push(AppRoutes.signLesson(lesson.id));
    } else {
      Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => SignLessonPlayerScreen(lessonId: lesson.id),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final semantic = context.semanticColors;
    final completedCount = lessons.where((l) {
      final cur = (sessions[l.id]?.cursor ?? 0).clamp(0, l.steps.length);
      return l.steps.isNotEmpty && cur >= l.steps.length;
    }).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _UnitSectionHeader(
          unit: _roadSignsUnit,
          chapterNumber: chapterNumber,
          supportLocaleCode: supportLocaleCode,
          completedLessons: completedCount,
          totalLessons: lessons.length,
        ),
        const SizedBox(height: AppSpacing.space1),
        for (var i = 0; i < lessons.length; i++) ...[
          Builder(
            builder: (context) {
              final lesson = lessons[i];
              final cursor = (sessions[lesson.id]?.cursor ?? 0).clamp(
                0,
                lesson.steps.length,
              );
              final isCompleted =
                  lesson.steps.isNotEmpty && cursor >= lesson.steps.length;
              final isInProgress = cursor > 0 && !isCompleted;
              final ctaLabel = isInProgress
                  ? l10n.homeResumeLesson
                  : isCompleted
                  ? l10n.homePractiseAgain
                  : l10n.homeStartLesson;
              final subtitle = lesson.subtitle(supportLocaleCode);

              return Card(
                key: Key('home_sign_lesson_card_${lesson.id}'),
                color: colors.surfaceContainerLow,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.space4,
                    vertical: AppSpacing.space3,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            l10n.signLessonSignsCount(lesson.signIds.length),
                            style: context.appTypography.caption.copyWith(
                              color: colors.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (isCompleted)
                            _StatusBadge(
                              icon: Icons.check_circle_rounded,
                              label: l10n.homeLessonCompletedBadge,
                              fill: semantic.correct.fill,
                              ink: semantic.correct.ink,
                              border: semantic.correct.border,
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        lesson.titleIt,
                        style: context.appTypography.headline,
                      ),
                      if (subtitle != lesson.titleIt) ...[
                        const SizedBox(height: AppSpacing.space1),
                        Text(
                          subtitle,
                          style: AppTypography.forText(
                            context.appTypography.bodyLarge.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            subtitle,
                          ),
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space2),
                      LinearProgressIndicator(
                        value: lesson.steps.isEmpty
                            ? 0
                            : cursor / lesson.steps.length,
                        minHeight: 6,
                        backgroundColor: colors.surfaceContainerHigh,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      Text(
                        l10n.homeLessonProgress(cursor, lesson.steps.length),
                        style: AppTypography.tabular(
                          context.appTypography.caption,
                        ),
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: Key('home_sign_lesson_cta_${lesson.id}'),
                          onPressed: () => _openSignLesson(context, lesson),
                          child: Text(
                            ctaLabel,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          if (i + 1 < lessons.length) const SizedBox(height: AppSpacing.space3),
        ],
      ],
    );
  }
}
