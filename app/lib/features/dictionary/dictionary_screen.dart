import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';
import 'dictionary_detail_screen.dart';
import 'dictionary_practice_screen.dart';
import 'vocabulary_quiz_screen.dart';

enum _DictFilter { all, needsReview, saved }

/// Visual Dictionary tab (`docs/ui/DESIGN.md` S5): accent-tolerant search,
/// filters (`All`, `Needs review`, `Saved`), list with bundled thumbnails,
/// audio, bookmarks, and two-pane detail on expanded tablets (`≥ 840dp`).
class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  final _searchController = TextEditingController();
  _DictFilter _filter = _DictFilter.all;
  String? _selectedConceptId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(learnerProgressProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    final windowClass = WindowClass.of(context);

    return contentAsync.when(
      loading: () => Center(child: Text(l10n.appTitle)),
      error: (err, _) => Center(child: Text('$err')),
      data: (content) {
        final rawMatches = content.search(
          _searchController.text,
          supportLocale: settings.supportLocaleCode,
        );
        final filtered = rawMatches.where((c) {
          final mastery =
              progress?.masteryByConcept[c.id] ?? MasteryLabel.newItem;
          return switch (_filter) {
            _DictFilter.all => true,
            _DictFilter.needsReview =>
              mastery == MasteryLabel.needsReview ||
                  mastery == MasteryLabel.learning,
            _DictFilter.saved => settings.bookmarkedConceptIds.contains(c.id),
          };
        }).toList();

        final listPane = Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space3,
                AppSpacing.space4,
                AppSpacing.space1,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  children: [
                    FilledButton.tonalIcon(
                      key: const Key('dict_practice_button'),
                      onPressed: () =>
                          Navigator.of(context, rootNavigator: true).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const DictionaryPracticeScreen(),
                            ),
                          ),
                      icon: const Icon(Icons.style_outlined, size: 18),
                      label: Text(
                        l10n.dictPracticeButton,
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('dict_vocab_quiz_button'),
                      onPressed: () =>
                          Navigator.of(context, rootNavigator: true).push<void>(
                            MaterialPageRoute<void>(
                              builder: (_) => const VocabularyQuizScreen(),
                            ),
                          ),
                      icon: const Icon(Icons.quiz_outlined, size: 18),
                      label: Text(
                        l10n.dictVocabQuizButton,
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                AppSpacing.space2,
                AppSpacing.space4,
                AppSpacing.space2,
              ),
              child: TextField(
                key: const Key('dictionary_search_input'),
                controller: _searchController,
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search_rounded),
                  hintText: l10n.dictSearchHint,
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l10n.dictClearFilters,
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear_rounded),
                        ),
                ),
                onChanged: (_) => setState(() {}),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.space4,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space1,
                  children: [
                    ChoiceChip(
                      key: const Key('dict_filter_all'),
                      label: Text(l10n.dictFilterAll),
                      selected: _filter == _DictFilter.all,
                      onSelected: (_) =>
                          setState(() => _filter = _DictFilter.all),
                    ),
                    ChoiceChip(
                      key: const Key('dict_filter_needs_review'),
                      label: Text(l10n.dictFilterNeedsReview),
                      selected: _filter == _DictFilter.needsReview,
                      onSelected: (_) =>
                          setState(() => _filter = _DictFilter.needsReview),
                    ),
                    ChoiceChip(
                      key: const Key('dict_filter_saved'),
                      label: Text(l10n.dictFilterSaved),
                      selected: _filter == _DictFilter.saved,
                      onSelected: (_) =>
                          setState(() => _filter = _DictFilter.saved),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            l10n.dictEmptyResult,
                            style: context.appTypography.bodyLarge,
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          OutlinedButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _filter = _DictFilter.all);
                            },
                            child: Text(l10n.dictClearFilters),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      itemCount:
                          filtered.length +
                          (_searchController.text.trim().isEmpty ? 1 : 0),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.space2),
                      itemBuilder: (context, index) {
                        final showSignsBanner = _searchController.text
                            .trim()
                            .isEmpty;
                        if (showSignsBanner && index == 0) {
                          return Card(
                            child: ListTile(
                              key: const Key('dictionary_open_signs_button'),
                              leading: Icon(
                                Icons.signpost_outlined,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              title: Text(
                                l10n.signsOpenFromDictionary,
                                style: context.appTypography.labelLarge,
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                              subtitle: Text(
                                l10n.signsOpenFromDictionarySubtitle,
                                style: context.appTypography.caption,
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () => context.push(AppRoutes.signs),
                            ),
                          );
                        }
                        final concept =
                            filtered[showSignsBanner ? index - 1 : index];
                        final image = concept.imageId == null
                            ? null
                            : content.getImage(concept.imageId!);
                        final mastery =
                            progress?.masteryByConcept[concept.id] ??
                            MasteryLabel.newItem;
                        final saved = settings.bookmarkedConceptIds.contains(
                          concept.id,
                        );
                        return _DictionaryListTile(
                          key: Key('dict_item_${concept.id}'),
                          concept: concept,
                          image: image,
                          mastery: mastery,
                          saved: saved,
                          selected:
                              windowClass == WindowClass.expanded &&
                              _selectedConceptId == concept.id,
                          onPlayAudio: () => speech.speak(
                            concept.displayIt,
                            rate: settings.defaultSpeechRate,
                          ),
                          onToggleSave: () => ref
                              .read(appSettingsProvider.notifier)
                              .toggleBookmark(concept.id),
                          onOpen: () {
                            if (windowClass == WindowClass.expanded) {
                              setState(() => _selectedConceptId = concept.id);
                            } else {
                              context.push(AppRoutes.conceptDetail(concept.id));
                            }
                          },
                        );
                      },
                    ),
            ),
          ],
        );

        if (windowClass != WindowClass.expanded) {
          return listPane;
        }

        final detailId =
            _selectedConceptId ??
            (filtered.isNotEmpty ? filtered.first.id : null);
        return Row(
          children: [
            Expanded(flex: 5, child: listPane),
            const VerticalDivider(width: 1),
            Expanded(
              flex: 6,
              child: detailId == null
                  ? Center(child: Text(l10n.dictEmptyResult))
                  : DictionaryDetailPane(
                      conceptId: detailId,
                      onSelectRelated: (id) =>
                          setState(() => _selectedConceptId = id),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _DictionaryListTile extends StatelessWidget {
  const _DictionaryListTile({
    super.key,
    required this.concept,
    required this.image,
    required this.mastery,
    required this.saved,
    required this.selected,
    required this.onPlayAudio,
    required this.onToggleSave,
    required this.onOpen,
  });

  final ContentConcept concept;
  final ContentImage? image;
  final MasteryLabel mastery;
  final bool saved;
  final bool selected;
  final VoidCallback onPlayAudio;
  final VoidCallback onToggleSave;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final meaningStr = LocalizedString(
      en: concept.meaning('en').text,
      ne: concept.meaning('ne').usedEnglishFallback
          ? null
          : concept.meaning('ne').text,
    );

    return Card(
      color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
      child: InkWell(
        borderRadius: AppRadii.cardBorder,
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space3),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ClipRRect(
                borderRadius: AppRadii.chipBorder,
                child: SizedBox(
                  width: 52,
                  height: 52,
                  child: image == null
                      ? ColoredBox(
                          color: colors.surfaceContainerHigh,
                          child: const Icon(Icons.menu_book_outlined),
                        )
                      : Image.asset(
                          image!.assetPath,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: colors.surfaceContainerHigh,
                            child: const Icon(Icons.image_outlined),
                          ),
                        ),
                ),
              ),
              const SizedBox(width: AppSpacing.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(concept.displayIt, style: context.appTypography.title),
                    const SizedBox(height: AppSpacing.space1),
                    LocalizedFallbackText(
                      content: meaningStr,
                      style: context.appTypography.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    MasteryChip(label: mastery),
                  ],
                ),
              ),
              IconButton(
                key: Key('dict_audio_${concept.id}'),
                tooltip: l10n.audioListenSemantics,
                onPressed: onPlayAudio,
                icon: const Icon(Icons.volume_up_rounded),
              ),
              IconButton(
                key: Key('dict_bookmark_${concept.id}'),
                tooltip: saved
                    ? l10n.dictUnbookmarkSemantics
                    : l10n.dictBookmarkSemantics,
                onPressed: onToggleSave,
                icon: Icon(
                  saved
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
