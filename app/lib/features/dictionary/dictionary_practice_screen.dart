import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_settings.dart';
import '../../app/learner_progress_snapshot.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';

enum DictionaryPracticeFilter { all, saved, needsReview, withPictures }

/// Flashcard practice screen launched from Dictionary -> **Practice** (`AG-011E`):
/// - Filters: All / Saved / Needs review / With pictures.
/// - Front: picture when available, Italian word with one-shot auto-play
///   (`AG-011D`), then Reveal meaning (EN/NE) & example.
/// - Rating feeds the FSRS scheduler via [LearningService.recordAttempt] just
///   like Review.
class DictionaryPracticeScreen extends ConsumerStatefulWidget {
  const DictionaryPracticeScreen({
    super.key,
    this.initialFilter = DictionaryPracticeFilter.all,
  });

  final DictionaryPracticeFilter initialFilter;

  @override
  ConsumerState<DictionaryPracticeScreen> createState() =>
      _DictionaryPracticeScreenState();
}

class _DictionaryPracticeScreenState
    extends ConsumerState<DictionaryPracticeScreen> {
  static const _uuid = Uuid();

  late DictionaryPracticeFilter _filter;
  late String _sessionId;
  int _index = 0;
  bool _revealed = false;
  int _practisedCount = 0;
  bool _completed = false;
  final Set<String> _autoPlayedKeys = {};

  @override
  void initState() {
    super.initState();
    _filter = widget.initialFilter;
    _sessionId = 'dict_practice:${_uuid.v4()}';
  }

  List<ContentConcept> _filteredConcepts(
    ContentRepository content,
    AppSettings settings,
    LearnerProgressSnapshot? progress,
  ) {
    final all = content.concepts.toList();
    return all.where((c) {
      final mastery = progress?.masteryByConcept[c.id] ?? MasteryLabel.newItem;
      return switch (_filter) {
        DictionaryPracticeFilter.all => true,
        DictionaryPracticeFilter.saved =>
          settings.bookmarkedConceptIds.contains(c.id),
        DictionaryPracticeFilter.needsReview =>
          mastery == MasteryLabel.needsReview ||
              mastery == MasteryLabel.learning,
        DictionaryPracticeFilter.withPictures =>
          c.imageId != null && content.getImage(c.imageId!) != null,
      };
    }).toList();
  }

  void _selectFilter(DictionaryPracticeFilter next) {
    if (_filter == next) return;
    setState(() {
      _filter = next;
      _index = 0;
      _revealed = false;
      _completed = false;
      _practisedCount = 0;
      _sessionId = 'dict_practice:${_uuid.v4()}';
    });
  }

  Future<void> _recordRating(
    ContentConcept concept, {
    required bool known,
    Confidence? confidence,
    required int deckLength,
  }) async {
    final cardId = CardKey(
      conceptId: concept.id,
      skill: Skill.meaningRecall,
      direction: Direction.itToSupport,
    ).id;
    await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _uuid.v4(),
            sessionId: _sessionId,
            cardId: cardId,
            mode: AttemptMode.retrieval,
            response: ChoiceResponse(
              ChoiceKey(
                optionIds: const {'known', 'missed'},
                correctOptionId: 'known',
              ),
              known ? 'known' : 'missed',
            ),
            confidence: known ? confidence : null,
            contentVersion: 'dict-practice-1',
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    setState(() {
      _practisedCount++;
      _revealed = false;
      if (_index + 1 >= deckLength) {
        _completed = true;
      } else {
        _index++;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final progress = ref.watch(learnerProgressProvider).value;
    final speech = ref.watch(uiSpeechControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.dictPracticeTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.appTypography.title,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
      ),
      body: SafeArea(
        top: false,
        child: contentAsync.when(
          loading: () => Center(child: Text(l10n.dictPracticeTitle)),
          error: (err, _) => Center(child: Text('$err')),
          data: (content) {
            final deck = _filteredConcepts(content, settings, progress);
            final currentIndex = deck.isEmpty
                ? 0
                : _index.clamp(0, deck.length - 1);

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxFocusedContentWidth,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.space4,
                        AppSpacing.space3,
                        AppSpacing.space4,
                        AppSpacing.space2,
                      ),
                      child: Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        children: [
                          ChoiceChip(
                            key: const Key('dict_practice_filter_all'),
                            label: Text(l10n.dictFilterAll),
                            selected: _filter == DictionaryPracticeFilter.all,
                            onSelected: (_) =>
                                _selectFilter(DictionaryPracticeFilter.all),
                          ),
                          ChoiceChip(
                            key: const Key('dict_practice_filter_saved'),
                            label: Text(l10n.dictFilterSaved),
                            selected: _filter == DictionaryPracticeFilter.saved,
                            onSelected: (_) =>
                                _selectFilter(DictionaryPracticeFilter.saved),
                          ),
                          ChoiceChip(
                            key: const Key('dict_practice_filter_needs_review'),
                            label: Text(l10n.dictFilterNeedsReview),
                            selected:
                                _filter == DictionaryPracticeFilter.needsReview,
                            onSelected: (_) => _selectFilter(
                              DictionaryPracticeFilter.needsReview,
                            ),
                          ),
                          ChoiceChip(
                            key: const Key('dict_practice_filter_pictures'),
                            label: Text(l10n.dictFilterWithPictures),
                            selected:
                                _filter ==
                                DictionaryPracticeFilter.withPictures,
                            onSelected: (_) => _selectFilter(
                              DictionaryPracticeFilter.withPictures,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: deck.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(
                                  AppSpacing.space4,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      l10n.dictPracticeEmptyFilter,
                                      style: context.appTypography.bodyLarge,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: AppSpacing.space3),
                                    OutlinedButton(
                                      onPressed: () => _selectFilter(
                                        DictionaryPracticeFilter.all,
                                      ),
                                      child: Text(l10n.dictClearFilters),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : _completed
                          ? _buildCompleted(context, l10n)
                          : _buildFlashcard(
                              context,
                              l10n,
                              content,
                              settings,
                              speech,
                              deck,
                              currentIndex,
                            ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompleted(BuildContext context, AppLocalizations l10n) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 48,
              color: context.semanticColors.correct.ink,
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              l10n.dictPracticeCompleted(_practisedCount),
              key: const Key('dict_practice_done_text'),
              style: context.appTypography.headline,
              textAlign: TextAlign.center,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space4),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              alignment: WrapAlignment.center,
              children: [
                FilledButton(
                  onPressed: () => setState(() {
                    _index = 0;
                    _revealed = false;
                    _completed = false;
                    _practisedCount = 0;
                    _sessionId = 'dict_practice:${_uuid.v4()}';
                  }),
                  child: Text(l10n.dictPracticeAgain),
                ),
                OutlinedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.draftDialogClose),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFlashcard(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
    UiSpeechController speech,
    List<ContentConcept> deck,
    int currentIndex,
  ) {
    final colors = Theme.of(context).colorScheme;
    final concept = deck[currentIndex];
    final image = concept.imageId == null
        ? null
        : content.getImage(concept.imageId!);
    final meaningEn = concept.meaning('en').text;
    final meaningNe = concept.meaning('ne');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.space4),
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: (currentIndex + 1) / deck.length,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHigh,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                '${currentIndex + 1} / ${deck.length}',
                style: AppTypography.tabular(context.appTypography.caption),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (image != null) ...[
                  ConceptMediaFrame(
                    italianTerm: concept.displayIt,
                    imageAssetPath: image.assetPath,
                    altText: LocalizedString(
                      en: image.altText('en').text,
                      ne: image.altText('ne').usedEnglishFallback
                          ? null
                          : image.altText('ne').text,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space3),
                ],
                Text(
                  concept.displayIt,
                  key: Key('dict_practice_word_${concept.id}'),
                  style: context.appTypography.italianPrompt,
                ),
                const SizedBox(height: AppSpacing.space2),
                AudioControlBar(
                  controller: speech,
                  italianText: concept.displayIt,
                  normalRate: settings.defaultSpeechRate,
                  autoPlay: settings.autoPlayAudio,
                  autoPlayKey: 'dict_practice:${concept.id}',
                  playedKeys: _autoPlayedKeys,
                ),
                if (_revealed) ...[
                  const SizedBox(height: AppSpacing.space4),
                  Card(
                    key: const Key('dict_practice_answer_card'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            meaningEn,
                            style: context.appTypography.headline,
                          ),
                          if (!meaningNe.usedEnglishFallback) ...[
                            const SizedBox(height: AppSpacing.space1),
                            Text(
                              meaningNe.text,
                              style: AppTypography.forText(
                                context.appTypography.title,
                                meaningNe.text,
                              ),
                              textHeightBehavior:
                                  AppTypography.devanagariTextHeightBehavior,
                            ),
                          ],
                          const SizedBox(height: AppSpacing.space3),
                          Text(
                            concept.definitionIt,
                            style: context.appTypography.bodyLarge,
                          ),
                          if (concept.exampleIt.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.space2),
                            Text(
                              concept.exampleIt,
                              style: context.appTypography.italianSentence,
                            ),
                            if (concept.exampleEn != null)
                              Text(
                                concept.exampleEn!,
                                style: context.appTypography.bodyMedium,
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border(top: BorderSide(color: colors.outlineVariant)),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.space3),
            child: !_revealed
                ? FilledButton(
                    key: const Key('dict_practice_reveal_button'),
                    onPressed: () => setState(() => _revealed = true),
                    child: Text(l10n.dictPracticeReveal),
                  )
                : Wrap(
                    spacing: AppSpacing.space2,
                    runSpacing: AppSpacing.space2,
                    alignment: WrapAlignment.spaceEvenly,
                    children: [
                      OutlinedButton(
                        key: const Key('dict_practice_rate_again'),
                        onPressed: () => _recordRating(
                          concept,
                          known: false,
                          deckLength: deck.length,
                        ),
                        child: Text(l10n.dictPracticeDidNotKnow),
                      ),
                      OutlinedButton(
                        key: const Key('dict_practice_rate_hard'),
                        onPressed: () => _recordRating(
                          concept,
                          known: true,
                          confidence: Confidence.needToLearn,
                          deckLength: deck.length,
                        ),
                        child: Text(l10n.confidenceNeedToLearn),
                      ),
                      FilledButton.tonal(
                        key: const Key('dict_practice_rate_good'),
                        onPressed: () => _recordRating(
                          concept,
                          known: true,
                          confidence: Confidence.understand,
                          deckLength: deck.length,
                        ),
                        child: Text(l10n.confidenceUnderstand),
                      ),
                      FilledButton(
                        key: const Key('dict_practice_rate_easy'),
                        onPressed: () => _recordRating(
                          concept,
                          known: true,
                          confidence: Confidence.knowWell,
                          deckLength: deck.length,
                        ),
                        child: Text(l10n.confidenceKnowWell),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
