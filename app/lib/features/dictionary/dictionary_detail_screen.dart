import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../ui/ui.dart';

/// Full-screen Dictionary detail route for compact/medium layouts.
class DictionaryDetailScreen extends ConsumerWidget {
  const DictionaryDetailScreen({super.key, required this.conceptId});

  final String conceptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final content = ref.watch(contentRepositoryProvider).value;
    final concept = content?.getConcept(conceptId);
    return Scaffold(
      appBar: AppBar(title: Text(concept?.displayIt ?? conceptId)),
      body: SafeArea(
        child: DictionaryDetailPane(
          conceptId: conceptId,
          onSelectRelated: (id) =>
              context.pushReplacement(AppRoutes.conceptDetail(id)),
        ),
      ),
    );
  }
}

/// Reusable detail body shared by [DictionaryDetailScreen] and two-pane tablet
/// Dictionary (`docs/ui/DESIGN.md` S5).
class DictionaryDetailPane extends ConsumerWidget {
  const DictionaryDetailPane({
    super.key,
    required this.conceptId,
    required this.onSelectRelated,
  });

  final String conceptId;
  final ValueChanged<String> onSelectRelated;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(learnerProgressProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    return contentAsync.when(
      loading: () => Center(child: Text(l10n.appTitle)),
      error: (err, _) => Center(child: Text('$err')),
      data: (content) {
        final concept = content.getConcept(conceptId);
        if (concept == null) {
          return Center(child: Text(l10n.dictEmptyResult));
        }
        final image = concept.imageId == null
            ? null
            : content.getImage(concept.imageId!);
        final mastery =
            progress?.masteryByConcept[concept.id] ?? MasteryLabel.newItem;
        final saved = settings.bookmarkedConceptIds.contains(concept.id);
        final related = content.concepts
            .where((c) => c.id != concept.id)
            .take(3)
            .toList();

        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxFocusedContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.space4),
              children: [
                ConceptMediaFrame(
                  italianTerm: concept.displayIt,
                  imageAssetPath: image?.assetPath,
                  altText: image == null
                      ? null
                      : LocalizedString(
                          en: image.altText('en').text,
                          ne: image.altText('ne').usedEnglishFallback
                              ? null
                              : image.altText('ne').text,
                        ),
                ),
                const SizedBox(height: AppSpacing.space4),
                Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      concept.displayIt,
                      style: context.appTypography.italianPrompt,
                    ),
                    MasteryChip(label: mastery),
                    if (concept.isDraft) const DraftBadge(),
                    IconButton(
                      tooltip: saved
                          ? l10n.dictUnbookmarkSemantics
                          : l10n.dictBookmarkSemantics,
                      onPressed: () => ref
                          .read(appSettingsProvider.notifier)
                          .toggleBookmark(concept.id),
                      icon: Icon(
                        saved
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space1),
                Text(
                  concept.pluralIt != null
                      ? '${concept.pos} · ${l10n.dictPluralLabel(concept.pluralIt!)}'
                      : concept.pos,
                  style: context.appTypography.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.space3),
                AudioControlBar(
                  controller: speech,
                  italianText: concept.displayIt,
                  normalRate: settings.defaultSpeechRate,
                ),
                const SizedBox(height: AppSpacing.space4),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'English: ${concept.meaning('en').text}',
                          style: context.appTypography.bodyLarge,
                        ),
                        if (!concept.meaning('ne').usedEnglishFallback) ...[
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            'नेपाली: ${concept.meaning('ne').text}',
                            style: AppTypography.forText(
                              context.appTypography.bodyLarge,
                              concept.meaning('ne').text,
                            ),
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ],
                        if (concept.definitionIt.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.space3),
                          Text(
                            concept.definitionIt,
                            style: context.appTypography.bodyLarge,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space3),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.space4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          concept.exampleIt,
                          style: context.appTypography.italianSentence,
                        ),
                        if (concept.exampleEn != null) ...[
                          const SizedBox(height: AppSpacing.space1),
                          Text(
                            concept.exampleEn!,
                            style: context.appTypography.bodyMedium,
                          ),
                        ],
                        const SizedBox(height: AppSpacing.space3),
                        AudioControlBar(
                          controller: speech,
                          italianText: concept.exampleIt,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space4),
                FilledButton(
                  key: Key('dict_practise_${concept.id}'),
                  onPressed: () => context.push(
                    '${AppRoutes.reviewSession}?extra=true&concept=${concept.id}',
                  ),
                  child: Text(l10n.dictPractiseWord),
                ),
                if (related.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.space4),
                  Text(
                    l10n.dictRelatedHeading,
                    style: context.appTypography.title,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    children: [
                      for (final rel in related)
                        ActionChip(
                          label: Text(rel.displayIt),
                          onPressed: () => onSelectRelated(rel.id),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.space3),
                Text(
                  'Sources: ${concept.sourceIds.join(', ')}',
                  style: context.appTypography.caption,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
