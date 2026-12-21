import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';

/// Review Hub tab (`docs/ui/DESIGN.md` S3): live due queue count, start due
/// review session CTA, saved bookmarks, and voluntary extra practice.
class ReviewScreen extends ConsumerWidget {
  const ReviewScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final progressAsync = ref.watch(learnerProgressProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final dueCount = progressAsync.value?.dueCount ?? 0;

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
                          ? l10n.homeGoalSummary(
                              settings.dailyGoalMinutes,
                              progressAsync.value?.todayScoredCount ?? 0,
                            )
                          : l10n.reviewAllCaughtUpBody,
                      style: context.appTypography.bodyLarge,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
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
