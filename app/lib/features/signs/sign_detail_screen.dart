import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../core/content/signs_repository.dart';
import '../../ui/ui.dart';
import '../exam/exam_word_helper.dart';
import '../exam/official_figure_view.dart';
import '../exam/word_help_row.dart';

/// Road sign detail screen (`SIG-001`): large real road sign (tap to zoom),
/// Italian name with TTS, EN/NE meaning, "Practise questions with this sign",
/// "Add to review" via [LearningService], and author/licence/source attribution.
class SignDetailScreen extends ConsumerStatefulWidget {
  const SignDetailScreen({super.key, required this.signId});

  final String signId;

  @override
  ConsumerState<SignDetailScreen> createState() => _SignDetailScreenState();
}

class _SignDetailScreenState extends ConsumerState<SignDetailScreen> {
  final _uuid = const Uuid();
  bool _addingToReview = false;

  Future<void> _addToReview(RoadSign sign) async {
    if (_addingToReview) return;
    setState(() => _addingToReview = true);
    try {
      final service = ref.read(learningServiceProvider);
      await service.recordAttempt(
        AttemptCommand(
          attemptId: _uuid.v4(),
          sessionId: 'sign-add:${sign.id}',
          cardId: sign.cardId,
          mode: AttemptMode.retrieval,
          response: const SelfReportResponse(recalled: false),
          revealedBeforeRecall: true,
          contentVersion: 'signs-v1',
        ),
      );
      ref.read(progressRevisionProvider.notifier).bump();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.signsAddedToReview)));
    } finally {
      if (mounted) setState(() => _addingToReview = false);
    }
  }

  void _openSignQuizPractice(RoadSign sign) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => _SignQuizPracticeScreen(sign: sign),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signsAsync = ref.watch(signsRepositoryProvider);
    final progress = ref.watch(learnerProgressProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    return signsAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.signsScreenTitle)),
        body: Center(child: Text(l10n.signsScreenTitle)),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.signsScreenTitle)),
        body: Center(child: Text('$err')),
      ),
      data: (repo) {
        final sign = repo.getSign(widget.signId);
        if (sign == null) {
          return Scaffold(
            appBar: AppBar(title: Text(l10n.signsScreenTitle)),
            body: Center(child: Text(l10n.dictEmptyResult)),
          );
        }
        final kindMeta = signKindMetaFor(sign.kind);
        final inReviewQueue =
            progress?.cardsById.containsKey(sign.cardId) ?? false;

        return Scaffold(
          appBar: AppBar(title: Text(kindMeta.titleIt)),
          body: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxFocusedContentWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.space4),
                children: [
                  OfficialFigureView(
                    assetPath: sign.assetPath,
                    semanticLabel: sign.nameIt,
                    maxHeight: 220,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Text(sign.nameIt, style: context.appTypography.italianPrompt),
                  const SizedBox(height: AppSpacing.space2),
                  AudioControlBar(
                    controller: speech,
                    italianText: sign.nameIt,
                    normalRate: settings.defaultSpeechRate,
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sign.meaningEn.isNotEmpty)
                            Text(
                              sign.meaningEn,
                              style: context.appTypography.title,
                            ),
                          if (sign.meaningNe.isNotEmpty) ...[
                            const SizedBox(height: AppSpacing.space2),
                            Text(
                              sign.meaningNe,
                              style: AppTypography.forText(
                                context.appTypography.title,
                                sign.meaningNe,
                              ),
                              textHeightBehavior:
                                  AppTypography.devanagariTextHeightBehavior,
                            ),
                          ],
                          if (sign.isDraft) ...[
                            const SizedBox(height: AppSpacing.space2),
                            const DraftBadge(),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  if (sign.quizIds.isNotEmpty)
                    FilledButton.icon(
                      key: const Key('sign_practise_questions_button'),
                      onPressed: () => _openSignQuizPractice(sign),
                      icon: const Icon(Icons.quiz_outlined),
                      label: Text(
                        l10n.signsPractiseQuestions(sign.quizIds.length),
                      ),
                    )
                  else
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space3),
                        child: Text(
                          l10n.signsNoLinkedQuestions,
                          style: context.appTypography.bodyMedium,
                          textHeightBehavior:
                              AppTypography.devanagariTextHeightBehavior,
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.space3),
                  OutlinedButton.icon(
                    key: const Key('sign_add_to_review_button'),
                    onPressed: _addingToReview
                        ? null
                        : () => _addToReview(sign),
                    icon: Icon(
                      inReviewQueue
                          ? Icons.check_circle_outline_rounded
                          : Icons.add_circle_outline_rounded,
                    ),
                    label: Text(
                      inReviewQueue
                          ? l10n.signsAlreadyInReview
                          : l10n.signsAddToReview,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.space4),
                  Card(
                    key: const Key('sign_attribution_card'),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space3),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.signsAuthorLabel}: ${sign.author}',
                            style: context.appTypography.caption,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${l10n.signsLicenseLabel}: ${sign.license} (${sign.licenseUrl})',
                            style: context.appTypography.caption,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${l10n.signsSourceLabel}: ${sign.source}',
                            style: context.appTypography.caption,
                          ),
                          if (sign.officialRef != null &&
                              sign.officialRef!.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              '${l10n.signsOfficialRefLabel}: ${sign.officialRef}',
                              key: const Key('sign_official_ref'),
                              style: context.appTypography.caption,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Official Patente A/B question practice session scoped to a single road
/// sign's linked [RoadSign.quizIds]. Records attempts through [LearningService]
/// so wrong answers flow into Review Hub's Needs practice queue.
class _SignQuizPracticeScreen extends ConsumerStatefulWidget {
  const _SignQuizPracticeScreen({required this.sign});

  final RoadSign sign;

  @override
  ConsumerState<_SignQuizPracticeScreen> createState() =>
      _SignQuizPracticeScreenState();
}

class _SignQuizPracticeScreenState
    extends ConsumerState<_SignQuizPracticeScreen> {
  final _uuid = const Uuid();
  int _index = 0;
  bool? _selectedAnswer;
  late final String _sessionId = 'sign-quiz:${widget.sign.id}:${_uuid.v4()}';

  Future<void> _answer(OfficialQuizQuestion q, bool picked) async {
    if (_selectedAnswer != null) return;
    setState(() => _selectedAnswer = picked);

    final service = ref.read(learningServiceProvider);
    await service.recordAttempt(
      AttemptCommand(
        attemptId: _uuid.v4(),
        sessionId: _sessionId,
        cardId: q.cardId,
        mode: AttemptMode.retrieval,
        response: TrueFalseResponse(expected: q.answer, answer: picked),
        contentVersion: 'official-ab-2026',
      ),
    );
    ref.read(progressRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final officialAsync = ref.watch(officialQuizRepositoryProvider);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(widget.sign.nameIt)),
      body: officialAsync.when(
        loading: () => Center(child: Text(l10n.navExam)),
        error: (err, _) => Center(child: Text('$err')),
        data: (official) {
          final questions = [
            for (final id in widget.sign.quizIds)
              if (official.getQuestion(id) != null) official.getQuestion(id)!,
          ];
          if (questions.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Text(l10n.signsNoLinkedQuestions),
              ),
            );
          }
          final q = questions[_index % questions.length];
          final answered = _selectedAnswer != null;
          final isCorrect = answered && _selectedAnswer == q.answer;
          final content = contentAsync.value;
          final knownWords = answered && content != null
              ? ExamWordHelper.findKnownWords(q.text, content.concepts)
              : const <ContentConcept>[];

          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppBreakpoints.maxExamContentWidth,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(AppSpacing.space4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${(_index % questions.length) + 1} / ${questions.length}',
                            style: AppTypography.tabular(
                              context.appTypography.caption,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space2),
                          if (q.figureAssetPath != null) ...[
                            OfficialFigureView(
                              assetPath: q.figureAssetPath!,
                              semanticLabel: '${widget.sign.nameIt} · #${q.id}',
                            ),
                            const SizedBox(height: AppSpacing.space3),
                          ],
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.space4),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    q.text,
                                    style:
                                        context.appTypography.italianSentence,
                                  ),
                                  const SizedBox(height: AppSpacing.space3),
                                  AudioControlBar(
                                    controller: speech,
                                    italianText: q.text,
                                    normalRate: settings.defaultSpeechRate,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.space4),
                          Wrap(
                            spacing: AppSpacing.space3,
                            runSpacing: AppSpacing.space3,
                            children: [
                              OutlinedButton(
                                key: const Key('sign_quiz_vero_button'),
                                onPressed: answered
                                    ? null
                                    : () => _answer(q, true),
                                child: Text(l10n.examTrueLabel),
                              ),
                              OutlinedButton(
                                key: const Key('sign_quiz_falso_button'),
                                onPressed: answered
                                    ? null
                                    : () => _answer(q, false),
                                child: Text(l10n.examFalseLabel),
                              ),
                            ],
                          ),
                          if (answered) ...[
                            const SizedBox(height: AppSpacing.space4),
                            SemanticFeedbackBanner(
                              verdict: isCorrect
                                  ? FeedbackVerdict.correct
                                  : FeedbackVerdict.incorrect,
                              acceptedAnswer: q.answer
                                  ? l10n.examTrueLabel
                                  : l10n.examFalseLabel,
                              detail: l10n.examCorrectAnswerLabel(
                                q.answer
                                    ? l10n.examTrueLabel
                                    : l10n.examFalseLabel,
                              ),
                            ),
                            if (knownWords.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.space3),
                              WordHelpRow(
                                words: knownWords,
                                supportLocaleCode: settings.supportLocaleCode,
                                speech: speech,
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                  if (answered)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.surface,
                        border: Border(
                          top: BorderSide(color: colors.outlineVariant),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space3),
                        child: FilledButton(
                          key: const Key('sign_quiz_next_button'),
                          onPressed: () => setState(() {
                            _index = (_index + 1) % questions.length;
                            _selectedAnswer = null;
                          }),
                          child: Text(l10n.examNextQuestion),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
