import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';
import 'phrase_practice_screen.dart';
import 'word_practice_screen.dart';

/// Review → **Practice words**: one place for every word practice. Pick a
/// word type (grammar) and a learner list (needs review, mistakes, confusing,
/// looked up, saved, all); each list opens the same [WordPracticeScreen].
class PracticeHubCard extends ConsumerStatefulWidget {
  const PracticeHubCard({super.key});

  @override
  ConsumerState<PracticeHubCard> createState() => _PracticeHubCardState();
}

class _PracticeHubCardState extends ConsumerState<PracticeHubCard> {
  WordCategory? _category;

  static const _icons = {
    WordPracticeSource.needsReview: Icons.history_rounded,
    WordPracticeSource.mistakes: Icons.error_outline_rounded,
    WordPracticeSource.confusing: Icons.help_outline_rounded,
    WordPracticeSource.lookedUp: Icons.touch_app_outlined,
    WordPracticeSource.saved: Icons.bookmark_rounded,
    WordPracticeSource.all: Icons.shuffle_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(contentRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final progress = ref.watch(learnerProgressProvider).value;

    return Card(
      key: const Key('practice_hub_card'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.practiceHubTitle,
              style: context.appTypography.title,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              l10n.practiceHubDesc,
              style: context.appTypography.bodyMedium,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space3),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final c in <WordCategory?>[null, ...WordCategory.values])
                    Padding(
                      padding: const EdgeInsets.only(right: AppSpacing.space2),
                      child: ChoiceChip(
                        key: Key('practice_type_${c?.name ?? 'all'}'),
                        label: Text(wordCategoryLabel(l10n, c)),
                        selected: _category == c,
                        showCheckmark: false,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            for (final source in WordPracticeSource.values)
              Builder(
                builder: (context) {
                  final count = content == null
                      ? 0
                      : wordPracticePool(
                          content,
                          settings,
                          progress,
                          source,
                          category: _category,
                        ).length;
                  return ListTile(
                    key: Key('practice_source_${source.name}'),
                    contentPadding: EdgeInsets.zero,
                    enabled: count > 0,
                    leading: Icon(_icons[source]),
                    title: Text(
                      wordPracticeSourceLabel(l10n, source),
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$count',
                          style: AppTypography.tabular(
                            context.appTypography.labelLarge,
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded),
                      ],
                    ),
                    onTap: count == 0
                        ? null
                        : () => Navigator.of(context, rootNavigator: true)
                              .push<void>(
                                MaterialPageRoute<void>(
                                  builder: (_) => WordPracticeScreen(
                                    source: source,
                                    category: _category,
                                  ),
                                ),
                              ),
                  );
                },
              ),
            ListTile(
              key: const Key('practice_source_phrases'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.format_quote_rounded),
              title: Text(l10n.practiceSourcePhrases),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${ref.watch(glossaryRepositoryProvider).value?.phrases.length ?? 0}',
                    style: AppTypography.tabular(
                      context.appTypography.labelLarge,
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              onTap: () =>
                  Navigator.of(context, rootNavigator: true).push<void>(
                    MaterialPageRoute<void>(
                      builder: (_) => const PhrasePracticeScreen(),
                    ),
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
