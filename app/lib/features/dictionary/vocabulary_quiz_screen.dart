import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';

enum VocabQuizQuestionKind { pickMeaning, pickWordFromAudio, pickPicture }

@immutable
class VocabQuizQuestion {
  const VocabQuizQuestion({
    required this.kind,
    required this.target,
    required this.options,
  });

  final VocabQuizQuestionKind kind;
  final ContentConcept target;
  final List<ContentConcept> options;
}

/// Builds a deterministic mixed vocabulary quiz of up to [count] (default 20)
/// questions combining "pick the meaning", "pick the word from audio", and
/// "pick the picture" (whenever at least 4 concepts with bundled images exist).
List<VocabQuizQuestion> buildVocabularyQuizQuestions(
  ContentRepository content, {
  int count = 20,
  Random? random,
}) {
  final rng = random ?? Random();
  final allConcepts = content.concepts.toList()..shuffle(rng);
  if (allConcepts.length < 4) return const [];

  final picturedConcepts =
      allConcepts
          .where(
            (c) => c.imageId != null && content.getImage(c.imageId!) != null,
          )
          .toList()
        ..shuffle(rng);
  final canPickPicture = picturedConcepts.length >= 4;

  final total = min(count, allConcepts.length);
  final usedTargetIds = <String>{};
  final questions = <VocabQuizQuestion>[];

  List<ContentConcept> pickOptions(
    ContentConcept target,
    List<ContentConcept> pool,
  ) {
    final distractors = pool.where((c) => c.id != target.id).toList()
      ..shuffle(rng);
    final opts = [target, ...distractors.take(3)]..shuffle(rng);
    return List.unmodifiable(opts);
  }

  for (var i = 0; i < total; i++) {
    final desiredKind = switch (i % (canPickPicture ? 3 : 2)) {
      0 => VocabQuizQuestionKind.pickMeaning,
      1 => VocabQuizQuestionKind.pickWordFromAudio,
      _ => VocabQuizQuestionKind.pickPicture,
    };

    if (desiredKind == VocabQuizQuestionKind.pickPicture) {
      final candidate = picturedConcepts.firstWhere(
        (c) => !usedTargetIds.contains(c.id),
        orElse: () => picturedConcepts[i % picturedConcepts.length],
      );
      usedTargetIds.add(candidate.id);
      questions.add(
        VocabQuizQuestion(
          kind: VocabQuizQuestionKind.pickPicture,
          target: candidate,
          options: pickOptions(candidate, picturedConcepts),
        ),
      );
    } else {
      final candidate = allConcepts.firstWhere(
        (c) => !usedTargetIds.contains(c.id),
        orElse: () => allConcepts[i % allConcepts.length],
      );
      usedTargetIds.add(candidate.id);
      questions.add(
        VocabQuizQuestion(
          kind: desiredKind,
          target: candidate,
          options: pickOptions(candidate, allConcepts),
        ),
      );
    }
  }
  return List.unmodifiable(questions);
}

/// 20-question Vocabulary quiz mixing "pick the meaning", "pick the word from
/// audio", and "pick the picture" (`AG-011E`), saving the finished score to
/// [ExamHistoryStore] (`kindVocabQuiz`).
class VocabularyQuizScreen extends ConsumerStatefulWidget {
  const VocabularyQuizScreen({super.key, this.questionCount = 20, this.random});

  final int questionCount;
  final Random? random;

  @override
  ConsumerState<VocabularyQuizScreen> createState() =>
      _VocabularyQuizScreenState();
}

class _VocabularyQuizScreenState extends ConsumerState<VocabularyQuizScreen> {
  List<VocabQuizQuestion> _questions = const [];
  bool _initialized = false;
  late DateTime _startedAtUtc;
  int _index = 0;
  String? _selectedConceptId;
  int _correct = 0;
  final List<ContentConcept> _missed = [];
  bool _finished = false;
  final Set<String> _autoPlayedKeys = {};

  void _startQuiz(ContentRepository content) {
    _questions = buildVocabularyQuizQuestions(
      content,
      count: widget.questionCount,
      random: widget.random,
    );
    _startedAtUtc = ref.read(clockProvider).nowUtc();
    _index = 0;
    _selectedConceptId = null;
    _correct = 0;
    _missed.clear();
    _finished = false;
    _autoPlayedKeys.clear();
    _initialized = true;
  }

  void _selectOption(ContentConcept option) {
    if (_selectedConceptId != null) return;
    final target = _questions[_index].target;
    setState(() {
      _selectedConceptId = option.id;
      if (option.id == target.id) {
        _correct++;
      } else {
        _missed.add(target);
      }
    });
    ref
        .read(appSettingsProvider.notifier)
        .recordWordResult(target.id, correct: option.id == target.id);
  }

  Future<void> _nextOrFinish() async {
    if (_index + 1 < _questions.length) {
      setState(() {
        _index++;
        _selectedConceptId = null;
      });
      return;
    }
    final now = ref.read(clockProvider).nowUtc();
    final elapsed = now.difference(_startedAtUtc);
    final total = _questions.length;
    final wrong = total - _correct;
    await ref
        .read(examHistoryStoreProvider)
        .saveSimulation(
          ExamSimulationRecord(
            kind: ExamSimulationRecord.kindVocabQuiz,
            completedAtUtc: now,
            duration: elapsed.isNegative ? Duration.zero : elapsed,
            totalQuestions: total,
            correct: _correct,
            wrong: wrong,
            unanswered: 0,
            errors: wrong,
            passed: total > 0 && (_correct * 100 >= total * 80),
            wrongQuestionIds: const [],
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    setState(() => _finished = true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          l10n.vocabQuizTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.appTypography.title,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
      ),
      body: SafeArea(
        top: false,
        child: contentAsync.when(
          loading: () => Center(child: Text(l10n.vocabQuizTitle)),
          error: (err, _) => Center(child: Text('$err')),
          data: (content) {
            if (!_initialized) {
              _startQuiz(content);
            }
            if (_questions.isEmpty) {
              return Center(child: Text(l10n.dictEmptyResult));
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxFocusedContentWidth,
                ),
                child: _finished
                    ? _buildSummary(context, l10n, content, settings)
                    : _buildQuestion(context, l10n, content, settings, speech),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuestion(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final colors = Theme.of(context).colorScheme;
    final q = _questions[_index];
    final answered = _selectedConceptId != null;
    final isCorrect = answered && _selectedConceptId == q.target.id;
    final promptTitle = switch (q.kind) {
      VocabQuizQuestionKind.pickMeaning => l10n.vocabQuizPickMeaning,
      VocabQuizQuestionKind.pickWordFromAudio => l10n.vocabQuizPickWordAudio,
      VocabQuizQuestionKind.pickPicture => l10n.vocabQuizPickPicture,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.space4,
            AppSpacing.space3,
            AppSpacing.space4,
            AppSpacing.space2,
          ),
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: (_index + 1) / _questions.length,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHigh,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                '${_index + 1} / ${_questions.length}',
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
                Text(
                  promptTitle,
                  key: Key('vocab_quiz_kind_${q.kind.name}'),
                  style: context.appTypography.labelLarge.copyWith(
                    color: colors.primary,
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
                const SizedBox(height: AppSpacing.space2),
                if (q.kind != VocabQuizQuestionKind.pickWordFromAudio) ...[
                  Text(
                    q.target.displayIt,
                    style: context.appTypography.italianPrompt,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                ],
                AudioControlBar(
                  controller: speech,
                  italianText: q.target.displayIt,
                  normalRate: settings.defaultSpeechRate,
                  autoPlay: settings.autoPlayAudio,
                  autoPlayKey: 'vocab_quiz:$_index:${q.target.id}',
                  playedKeys: _autoPlayedKeys,
                ),
                const SizedBox(height: AppSpacing.space4),
                if (q.kind == VocabQuizQuestionKind.pickPicture)
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.space2,
                    crossAxisSpacing: AppSpacing.space2,
                    children: [
                      for (final opt in q.options)
                        _PictureOptionTile(
                          key: Key('vocab_quiz_opt_${opt.id}'),
                          image: opt.imageId == null
                              ? null
                              : content.getImage(opt.imageId!),
                          label: opt.displayIt,
                          selected: _selectedConceptId == opt.id,
                          isCorrectChoice: answered && opt.id == q.target.id,
                          isWrongChoice:
                              answered &&
                              _selectedConceptId == opt.id &&
                              opt.id != q.target.id,
                          onTap: answered ? null : () => _selectOption(opt),
                        ),
                    ],
                  )
                else
                  for (final opt in q.options) ...[
                    _TextOptionTile(
                      key: Key('vocab_quiz_opt_${opt.id}'),
                      label: q.kind == VocabQuizQuestionKind.pickMeaning
                          ? opt.meaning(settings.supportLocaleCode).text
                          : opt.displayIt,
                      selected: _selectedConceptId == opt.id,
                      isCorrectChoice: answered && opt.id == q.target.id,
                      isWrongChoice:
                          answered &&
                          _selectedConceptId == opt.id &&
                          opt.id != q.target.id,
                      onTap: answered ? null : () => _selectOption(opt),
                    ),
                    const SizedBox(height: AppSpacing.space2),
                  ],
                if (answered) ...[
                  const SizedBox(height: AppSpacing.space3),
                  SemanticFeedbackBanner(
                    verdict: isCorrect
                        ? FeedbackVerdict.correct
                        : FeedbackVerdict.incorrect,
                    acceptedAnswer:
                        '${q.target.displayIt} — ${q.target.meaning(settings.supportLocaleCode).text}',
                  ),
                ],
              ],
            ),
          ),
        ),
        if (answered)
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surface,
              border: Border(top: BorderSide(color: colors.outlineVariant)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space3),
              child: FilledButton(
                key: const Key('vocab_quiz_next_button'),
                onPressed: _nextOrFinish,
                child: Text(
                  _index + 1 < _questions.length
                      ? l10n.examNextQuestion
                      : l10n.examFinish,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSummary(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
  ) {
    final total = _questions.length;
    final pct = total == 0 ? 0 : ((_correct * 100.0) / total).round();
    final passed = pct >= 80;

    return ListView(
      key: const Key('vocab_quiz_summary'),
      padding: const EdgeInsets.all(AppSpacing.space4),
      children: [
        SemanticFeedbackBanner(
          verdict: passed ? FeedbackVerdict.correct : FeedbackVerdict.incorrect,
          titleOverride: l10n.vocabQuizScoreSummary(_correct, total, pct),
          detail: l10n.vocabQuizSavedToHistory,
        ),
        const SizedBox(height: AppSpacing.space4),
        if (_missed.isNotEmpty) ...[
          Text(
            l10n.examMistakesHeading(_missed.length),
            style: context.appTypography.title,
          ),
          const SizedBox(height: AppSpacing.space2),
          for (final concept in _missed) ...[
            Card(
              child: ListTile(
                title: Text(
                  concept.displayIt,
                  style: context.appTypography.labelLarge,
                ),
                subtitle: Text(
                  concept.meaning(settings.supportLocaleCode).text,
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space1),
          ],
          const SizedBox(height: AppSpacing.space3),
        ],
        Wrap(
          spacing: AppSpacing.space2,
          runSpacing: AppSpacing.space2,
          children: [
            FilledButton(
              key: const Key('vocab_quiz_play_again_button'),
              onPressed: () => setState(() => _startQuiz(content)),
              child: Text(l10n.vocabQuizPlayAgain),
            ),
            OutlinedButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.draftDialogClose),
            ),
          ],
        ),
      ],
    );
  }
}

class _TextOptionTile extends StatelessWidget {
  const _TextOptionTile({
    super.key,
    required this.label,
    required this.selected,
    required this.isCorrectChoice,
    required this.isWrongChoice,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isCorrectChoice;
  final bool isWrongChoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sem = context.semanticColors;
    final bg = isCorrectChoice
        ? sem.correct.fill
        : isWrongChoice
        ? sem.incorrect.fill
        : selected
        ? colors.primaryContainer
        : colors.surfaceContainerLow;
    final border = isCorrectChoice
        ? sem.correct.border
        : isWrongChoice
        ? sem.incorrect.border
        : selected
        ? colors.primary
        : colors.outlineVariant;

    return OutlinedButton(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        alignment: Alignment.centerLeft,
        minimumSize: const Size(double.infinity, AppTouchTargets.minSize),
        padding: const EdgeInsets.all(AppSpacing.space3),
        backgroundColor: bg,
        side: BorderSide(
          color: border,
          width: isCorrectChoice || isWrongChoice ? 2 : 1,
        ),
      ),
      child: Text(
        label,
        style: AppTypography.forText(context.appTypography.bodyLarge, label),
        textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
      ),
    );
  }
}

class _PictureOptionTile extends StatelessWidget {
  const _PictureOptionTile({
    super.key,
    required this.image,
    required this.label,
    required this.selected,
    required this.isCorrectChoice,
    required this.isWrongChoice,
    required this.onTap,
  });

  final ContentImage? image;
  final String label;
  final bool selected;
  final bool isCorrectChoice;
  final bool isWrongChoice;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final sem = context.semanticColors;
    final border = isCorrectChoice
        ? sem.correct.border
        : isWrongChoice
        ? sem.incorrect.border
        : selected
        ? colors.primary
        : colors.outlineVariant;

    return Semantics(
      button: true,
      label: image?.altText('en').text ?? label,
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(
            color: border,
            width: isCorrectChoice || isWrongChoice ? 3 : 1,
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: image == null
              ? Center(child: Text(label))
              : Image.asset(
                  image!.assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Center(child: Text(label)),
                ),
        ),
      ),
    );
  }
}
