import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../ui/ui.dart';

/// Review Hub tab (`docs/ui/DESIGN.md` S3, AG-006): live due queue across ALL
/// lessons in the pack, per-lesson due breakdown, start due review session CTA,
/// saved bookmarks, and voluntary extra practice.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(contentRepositoryProvider).value;
    final progressAsync = ref.watch(learnerProgressProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final progress = progressAsync.value;
    final dueCards = progress?.dueCards ?? const [];
    final dueCount = dueCards.length;
    final strugglingCards = progress?.strugglingCards ?? const [];
    final strugglingLabels = <(String, String)>[];
    if (strugglingCards.isNotEmpty) {
      final seen = <String>{};
      for (final cardId in strugglingCards) {
        final officialId = OfficialQuizRepository.questionIdFromCardId(cardId);
        if (officialId != null) {
          if (seen.add(cardId)) {
            strugglingLabels.add(('official_$officialId', 'Quiz #$officialId'));
          }
          continue;
        }
        final cid = cardId.split('|').first;
        if (!seen.add(cid)) continue;
        final concept = content?.getConcept(cid);
        if (concept != null) {
          strugglingLabels.add((concept.id, concept.displayIt));
        }
      }
    }

    // Group due cards by lesson so multi-lesson packs show clear coverage.
    final dueByLesson = <ContentLesson, int>{};
    if (content != null && dueCards.isNotEmpty) {
      final lessons = content.lessons.toList()
        ..sort((a, b) => a.order.compareTo(b.order));
      for (final lesson in lessons) {
        final conceptSet = lesson.conceptIds.toSet();
        final count = dueCards
            .where((c) => conceptSet.contains(c.cardId.split('|').first))
            .length;
        if (count > 0) dueByLesson[lesson] = count;
      }
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxFocusedContentWidth,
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
                      dueCount > 0
                          ? l10n.homeDueTitle(dueCount)
                          : l10n.reviewAllCaughtUp,
                      style: AppTypography.tabular(
                        context.appTypography.headline,
                      ),
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      dueCount > 0
                          ? l10n.reviewQueueBreakdown(dueCount)
                          : l10n.reviewAllCaughtUpBody,
                      style: context.appTypography.bodyLarge,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    if (dueByLesson.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space3),
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space2,
                        children: [
                          for (final entry in dueByLesson.entries)
                            Chip(
                              key: Key('review_due_lesson_${entry.key.id}'),
                              label: Text(
                                '${entry.key.title('it').text}: ${entry.value}',
                                style: AppTypography.tabular(
                                  context.appTypography.caption,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (dueCount > 0) ...[
                      const SizedBox(height: AppSpacing.space4),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          key: const Key('review_start_due_button'),
                          onPressed: () =>
                              context.push(AppRoutes.reviewSession),
                          child: Text(l10n.reviewStartSession),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            if (strugglingCards.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Card(
                key: const Key('review_needs_practice_card'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.priority_high_rounded,
                            color: context.semanticColors.incorrect.ink,
                          ),
                          const SizedBox(width: AppSpacing.space2),
                          Expanded(
                            child: Text(
                              l10n.reviewNeedsPracticeTitle,
                              style: context.appTypography.title,
                              textHeightBehavior:
                                  AppTypography.devanagariTextHeightBehavior,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        l10n.reviewNeedsPracticeCount(strugglingCards.length),
                        style: AppTypography.tabular(
                          context.appTypography.bodyLarge,
                        ),
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                      const SizedBox(height: AppSpacing.space1),
                      Text(
                        l10n.reviewNeedsPracticeDesc,
                        style: context.appTypography.bodyMedium,
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                      if (strugglingLabels.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.space3),
                        Wrap(
                          spacing: AppSpacing.space2,
                          runSpacing: AppSpacing.space2,
                          children: [
                            for (final item in strugglingLabels.take(12))
                              Chip(
                                key: Key(
                                  'review_struggling_concept_${item.$1}',
                                ),
                                label: Text(item.$2),
                              ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppSpacing.space3),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.tonal(
                          key: const Key('review_start_struggling_button'),
                          onPressed: () => context.push(
                            '${AppRoutes.reviewSession}?struggling=true',
                          ),
                          child: Text(l10n.reviewStartNeedsPractice),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.reviewExtraPracticeTitle,
                      style: context.appTypography.title,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Text(
                      l10n.reviewExtraPracticeDesc,
                      style: context.appTypography.bodyMedium,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    OutlinedButton(
                      key: const Key('review_extra_practice_button'),
                      onPressed: () =>
                          context.push('${AppRoutes.reviewSession}?extra=true'),
                      child: Text(l10n.reviewStartExtraPractice),
                    ),
                  ],
                ),
              ),
            ),
            if (settings.bookmarkedConceptIds.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.bookmark_rounded),
                  title: Text(
                    l10n.reviewBookmarkedTitle(
                      settings.bookmarkedConceptIds.length,
                    ),
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.go(AppRoutes.dictionary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
