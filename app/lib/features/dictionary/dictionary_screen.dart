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
import '../review/word_practice_screen.dart';
import 'vocabulary_quiz_screen.dart';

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
  WordPracticeSource? _list;
  WordCategory? _category;

  bool get _hasFilters =>
      _list != null ||
      _category != null ||
      _searchController.text.trim().isNotEmpty;

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _list = null;
      _category = null;
    });
  }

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
        final allowed = _list == null
            ? null
            : wordPracticePool(
                content,
                settings,
                progress,
                _list!,
              ).map((c) => c.id).toSet();
        final filtered = rawMatches
            .where(
              (c) =>
                  (allowed == null || allowed.contains(c.id)) &&
                  (_category == null || c.category == _category),
            )
            .toList();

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
            _ChipRow(
              children: [
                for (final c in <WordCategory?>[null, ...WordCategory.values])
                  ChoiceChip(
                    key: Key('dict_type_${c?.name ?? 'all'}'),
                    label: Text(wordCategoryLabel(l10n, c)),
                    selected: _category == c,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _category = c),
                  ),
              ],
            ),
            _ChipRow(
              children: [
                for (final entry in <(Key, String, WordPracticeSource?)>[
                  (const Key('dict_filter_all'), l10n.dictFilterAll, null),
                  (
                    const Key('dict_filter_needs_review'),
                    l10n.dictFilterNeedsReview,
                    WordPracticeSource.needsReview,
                  ),
                  (
                    const Key('dict_filter_saved'),
                    l10n.dictFilterSaved,
                    WordPracticeSource.saved,
                  ),
                  (
                    const Key('dict_filter_mistakes'),
                    l10n.dictFilterMistakes,
                    WordPracticeSource.mistakes,
                  ),
                  (
                    const Key('dict_filter_confusing'),
                    l10n.dictFilterConfusing,
                    WordPracticeSource.confusing,
                  ),
                  (
                    const Key('dict_filter_looked_up'),
                    l10n.dictFilterLookedUp,
                    WordPracticeSource.lookedUp,
                  ),
                ])
                  FilterChip(
                    key: entry.$1,
                    label: Text(entry.$2),
                    selected: _list == entry.$3,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _list = entry.$3),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.space4,
                0,
                AppSpacing.space2,
                0,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.dictWordCount(filtered.length),
                      key: const Key('dict_word_count'),
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.tabular(
                        context.appTypography.caption,
                      ),
                    ),
                  ),
                  if (_hasFilters)
                    Flexible(
                      child: TextButton.icon(
                        key: const Key('dict_clear_filters'),
                        onPressed: _clearFilters,
                        icon: const Icon(
                          Icons.filter_alt_off_outlined,
                          size: 18,
                        ),
                        label: Text(
                          l10n.dictClearAllFilters,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                ],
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
                            onPressed: _clearFilters,
                            child: Text(l10n.dictClearAllFilters),
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      itemCount: filtered.length + (_hasFilters ? 0 : 1),
                      separatorBuilder: (_, _) =>
                          const SizedBox(height: AppSpacing.space2),
                      itemBuilder: (context, index) {
                        final showSignsBanner = !_hasFilters;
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

/// One horizontally scrolling row of filter chips (keeps the page uncluttered
/// on phones).
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.space4,
      0,
      AppSpacing.space4,
      AppSpacing.space1,
    ),
    child: Row(
      children: [
        for (final c in children)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space2),
            child: c,
          ),
      ],
    ),
  );
}
