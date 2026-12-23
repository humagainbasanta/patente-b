import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_settings.dart';
import '../../app/learner_progress_snapshot.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';
import '../exam/tappable_question_text.dart';

/// Learner lists that word practice (and the Dictionary filters) draw from.
enum WordPracticeSource {
  needsReview,
  mistakes,
  confusing,
  lookedUp,
  saved,
  all,
}

/// Words matching a learner list and an optional word type.
List<ContentConcept> wordPracticePool(
  ContentRepository content,
  AppSettings settings,
  LearnerProgressSnapshot? progress,
  WordPracticeSource source, {
  WordCategory? category,
}) {
  final ids = switch (source) {
    WordPracticeSource.mistakes => settings.mistakeIds,
    WordPracticeSource.confusing => settings.confusingIds,
    WordPracticeSource.lookedUp => settings.lookedUpIds,
    WordPracticeSource.saved => settings.bookmarkedConceptIds,
    _ => null,
  };
  Iterable<ContentConcept> pool = ids == null
      ? content.concepts
      : ids.map(content.getConcept).whereType<ContentConcept>();
  if (source == WordPracticeSource.needsReview) {
    pool = pool.where((c) {
      final m = progress?.masteryByConcept[c.id];
      return m == MasteryLabel.needsReview ||
          m == MasteryLabel.learning ||
          settings.mistakeIds.contains(c.id);
    });
  }
  if (category != null) pool = pool.where((c) => c.category == category);
  return pool.toList();
}

String wordPracticeSourceLabel(AppLocalizations l10n, WordPracticeSource s) =>
    switch (s) {
      WordPracticeSource.needsReview => l10n.practiceSourceNeedsReview,
      WordPracticeSource.mistakes => l10n.practiceSourceMistakes,
      WordPracticeSource.confusing => l10n.practiceSourceConfusing,
      WordPracticeSource.lookedUp => l10n.practiceSourceLookedUp,
      WordPracticeSource.saved => l10n.practiceSourceSaved,
      WordPracticeSource.all => l10n.practiceSourceAll,
    };

String wordCategoryLabel(AppLocalizations l10n, WordCategory? c) => switch (c) {
  null => l10n.wordTypeAll,
  WordCategory.noun => l10n.wordTypeNouns,
  WordCategory.verb => l10n.wordTypeVerbs,
  WordCategory.adjective => l10n.wordTypeAdjectives,
  WordCategory.other => l10n.wordTypeOther,
};

/// One practice screen for every word list (Review → Practice words): random
/// order, picture when available, the Italian word read aloud automatically,
/// and the meaning shown straight away like the Dictionary page. "I knew it" /
/// "Still learning" feed the FSRS scheduler and the mistakes lists.
class WordPracticeScreen extends ConsumerStatefulWidget {
  const WordPracticeScreen({
    super.key,
    required this.source,
    this.category,
    this.deckSize = 20,
    this.random,
  });

  final WordPracticeSource source;
  final WordCategory? category;
  final int deckSize;
  final Random? random;

  @override
  ConsumerState<WordPracticeScreen> createState() => _WordPracticeScreenState();
}

class _WordPracticeScreenState extends ConsumerState<WordPracticeScreen> {
  static const _uuid = Uuid();

  late final Random _rng = widget.random ?? Random();
  String _sessionId = 'word_practice:${_uuid.v4()}';
  List<ContentConcept>? _deck;
  int _index = 0;
  int _practised = 0;
  final Set<String> _autoPlayed = {};
  final Set<String> _done = {};

  void _buildDeck(ContentRepository content) {
    final settings = ref.read(appSettingsProvider).value ?? const AppSettings();
    final progress = ref.read(learnerProgressProvider).value;
    final pool = wordPracticePool(
      content,
      settings,
      progress,
      widget.source,
      category: widget.category,
    ).where((c) => !_done.contains(c.id)).toList()..shuffle(_rng);
    _deck = pool.take(widget.deckSize).toList();
    _index = 0;
  }

  Future<void> _answer(ContentConcept concept, {required bool known}) async {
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
            contentVersion: 'word-practice-1',
          ),
        );
    await ref
        .read(appSettingsProvider.notifier)
        .recordWordResult(concept.id, correct: known);
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    setState(() {
      _practised++;
      _done.add(concept.id);
      _index++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final content = ref.watch(contentRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    if (content != null && _deck == null) _buildDeck(content);
    final deck = _deck ?? const <ContentConcept>[];
    final title = [
      wordPracticeSourceLabel(l10n, widget.source),
      if (widget.category != null) wordCategoryLabel(l10n, widget.category),
    ].join(' · ');

    Widget body;
    if (content == null) {
      body = const Center(child: CircularProgressIndicator());
    } else if (deck.isEmpty) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: Text(
            l10n.wordPracticeEmpty,
            key: const Key('word_practice_empty'),
            style: context.appTypography.bodyLarge,
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else if (_index >= deck.length) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space6),
          child: Column(
            key: const Key('word_practice_done'),
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.check_circle_rounded,
                size: 56,
                color: context.semanticColors.correct.ink,
              ),
              const SizedBox(height: AppSpacing.space3),
              Text(
                l10n.wordPracticeDone(_practised),
                style: context.appTypography.headline,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.space4),
              FilledButton(
                key: const Key('word_practice_more'),
                onPressed: () => setState(() {
                  _sessionId = 'word_practice:${_uuid.v4()}';
                  _buildDeck(content);
                }),
                child: Text(l10n.wordPracticeMore),
              ),
              const SizedBox(height: AppSpacing.space2),
              TextButton(
                key: const Key('word_practice_finish'),
                onPressed: () => Navigator.of(context).maybePop(),
                child: Text(l10n.wordPracticeFinish),
              ),
            ],
          ),
        ),
      );
    } else {
      final concept = deck[_index];
      final image = concept.imageId == null
          ? null
          : content.getImage(concept.imageId!);
      final ne = concept.meaning('ne');
      body = Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxFocusedContentWidth,
          ),
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  key: Key('word_practice_card_${concept.id}'),
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  children: [
                    LinearProgressIndicator(value: _index / deck.length),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      l10n.wordPracticeProgress(_index + 1, deck.length),
                      style: AppTypography.tabular(
                        context.appTypography.caption,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    if (image != null) ...[
                      ClipRRect(
                        borderRadius: AppRadii.cardBorder,
                        child: Image.asset(
                          image.assetPath,
                          height: 200,
                          fit: BoxFit.contain,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.space3),
                    ],
                    Text(
                      concept.displayIt,
                      style: context.appTypography.italianPrompt,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    AudioControlBar(
                      controller: speech,
                      italianText: concept.displayIt,
                      normalRate: settings.defaultSpeechRate,
                      autoPlay: settings.autoPlayAudio,
                      autoPlayKey: 'word_practice:$_index:${concept.id}',
                      playedKeys: _autoPlayed,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Chip(label: Text(wordTypeLabel(concept.pos))),
                            const SizedBox(height: AppSpacing.space2),
                            Text(
                              concept.meaning('en').text,
                              key: const Key('word_practice_meaning'),
                              style: context.appTypography.headline,
                            ),
                            if (!ne.usedEnglishFallback) ...[
                              const SizedBox(height: AppSpacing.space1),
                              Text(
                                ne.text,
                                style: AppTypography.forText(
                                  context.appTypography.title,
                                  ne.text,
                                ),
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                            ],
                            if (concept.definitionIt.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.space2),
                              Text(
                                concept.definitionIt,
                                style: context.appTypography.bodyMedium,
                              ),
                            ],
                            if (concept.exampleIt.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.space3),
                              TappableQuestionText(text: concept.exampleIt),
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
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space2,
                  AppSpacing.space4,
                  AppSpacing.space4,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('word_practice_missed'),
                        onPressed: () => _answer(concept, known: false),
                        child: Text(l10n.wordPracticeMissed),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space3),
                    Expanded(
                      child: FilledButton(
                        key: const Key('word_practice_known'),
                        onPressed: () => _answer(concept, known: true),
                        child: Text(l10n.wordPracticeKnown),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(child: body),
    );
  }
}
