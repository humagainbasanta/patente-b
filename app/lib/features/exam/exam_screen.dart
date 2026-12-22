import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_router.dart';
import '../../app/app_settings.dart';
import '../../app/learner_progress_snapshot.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/official_explanations_repository.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../core/content/signs_repository.dart';
import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';
import 'exam_history_detail_screen.dart';
import 'exam_simulation_screen.dart';
import 'exam_trend_chart.dart';
import 'exam_word_helper.dart';
import 'official_explanation_card.dart';
import 'official_figure_view.dart';
import 'word_help_row.dart';

enum _ExamPhase { hub, chapterPractice }

/// Exam tab (`AG-010`):
/// 1. 25 official Ministry A/B chapters grouped into Signs (9) and Rules (16),
///    each with question count, % answered correctly, and progress bar.
/// 2. Chapter practice: Vero/Falso cards with tap-to-zoom official figures,
///    soft "ready for questions" ordering, tappable EN/NE Word help after
///    answering, and wrong answers routed straight into Needs practice.
/// 3. Official Exam Simulation: 30 random questions spread across chapters,
///    20-minute countdown, pass with <= 3 errors, mistakes with word-help
///    explanations, and persisted exam history.
class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key, this.random});

  final Random? random;

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  static const _uuid = Uuid();

  _ExamPhase _phase = _ExamPhase.hub;

  // Chapter practice state
  OfficialQuizChapter? _activeChapter;
  List<OfficialQuizQuestion> _practiceQuestions = const [];
  int _practiceIndex = 0;
  bool? _practiceSelectedAnswer;
  String _practiceSessionId = '';
  int _practiceAnsweredCount = 0;
  int _practiceCorrectCount = 0;

  void _startChapterPractice(
    OfficialQuizChapter chapter,
    OfficialQuizRepository officialQuiz,
    ContentRepository content,
    LearnerProgressSnapshot? progress,
  ) {
    final chapterQuestions = officialQuiz.questionsForChapter(chapter.id);
    if (chapterQuestions.isEmpty) return;

    final studiedConcepts = <String>{
      if (progress != null)
        for (final entry in progress.masteryByConcept.entries)
          if (entry.value != MasteryLabel.newItem) entry.key,
    };
    final masteredQuestions = <int>{
      if (progress != null)
        for (final q in chapterQuestions)
          if (progress.eventsByCard[q.cardId] case final events?)
            if (effectiveAttempts(events) case final attempts
                when attempts.isNotEmpty && attempts.last.independentCorrect)
              q.id,
    };

    final ranked = ExamWordHelper.rankQuestionsByReadiness(
      questions: chapterQuestions,
      vocabulary: content.concepts,
      studiedConceptIds: studiedConcepts,
      masteredQuestionIds: masteredQuestions,
    );

    setState(() {
      _activeChapter = chapter;
      _practiceQuestions = ranked;
      _practiceIndex = 0;
      _practiceSelectedAnswer = null;
      _practiceSessionId = 'official:${chapter.id}:${_uuid.v4()}';
      _practiceAnsweredCount = 0;
      _practiceCorrectCount = 0;
      _phase = _ExamPhase.chapterPractice;
    });
  }

  Future<void> _answerChapterQuestion(bool chosen) async {
    if (_practiceSelectedAnswer != null) return;
    final q = _practiceQuestions[_practiceIndex];
    final isCorrect = chosen == q.answer;
    setState(() {
      _practiceSelectedAnswer = chosen;
      _practiceAnsweredCount++;
      if (isCorrect) _practiceCorrectCount++;
    });

    await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _uuid.v4(),
            sessionId: _practiceSessionId,
            cardId: q.cardId,
            mode: AttemptMode.retrieval,
            response: TrueFalseResponse(expected: q.answer, answer: chosen),
            contentVersion: 'official-ab-1',
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> _exitChapterPractice() async {
    final chapter = _activeChapter;
    final answered = _practiceAnsweredCount;
    final correct = _practiceCorrectCount;
    setState(() {
      _phase = _ExamPhase.hub;
      _practiceSelectedAnswer = null;
      _practiceAnsweredCount = 0;
      _practiceCorrectCount = 0;
    });
    if (chapter != null && answered > 0) {
      await ref
          .read(examHistoryStoreProvider)
          .saveChapterSession(
            ChapterPracticeRecord(
              chapterId: chapter.id,
              completedAtUtc: ref.read(clockProvider).nowUtc(),
              answered: answered,
              correct: correct,
              wrong: answered - correct,
            ),
          );
      ref.read(progressRevisionProvider.notifier).bump();
    }
  }

  void _nextChapterQuestion() {
    if (_practiceIndex + 1 < _practiceQuestions.length) {
      setState(() {
        _practiceIndex++;
        _practiceSelectedAnswer = null;
      });
    } else {
      _exitChapterPractice();
    }
  }

  void _startSimulation(OfficialQuizRepository officialQuiz) {
    if (officialQuiz.questions.isEmpty) return;
    Navigator.of(context, rootNavigator: true).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => ExamSimulationScreen(
          officialQuiz: officialQuiz,
          random: widget.random,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final officialAsync = ref.watch(officialQuizRepositoryProvider);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final progress = ref.watch(learnerProgressProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    final simulations =
        ref.watch(examHistoryProvider).value ?? const <ExamSimulationRecord>[];
    final chapterHistory =
        ref.watch(chapterPracticeHistoryProvider).value ??
        const <String, List<ChapterPracticeRecord>>{};
    final explanations = ref
        .watch(officialExplanationsRepositoryProvider)
        .value;
    final signs = ref.watch(signsRepositoryProvider).value;

    return officialAsync.when(
      loading: () => Center(child: Text(l10n.navExam)),
      error: (err, _) => Center(child: Text('$err')),
      data: (officialQuiz) {
        final content = contentAsync.value;
        if (content == null) return Center(child: Text(l10n.navExam));
        return switch (_phase) {
          _ExamPhase.hub => _buildChaptersHub(
            context,
            l10n,
            officialQuiz,
            content,
            progress,
            settings,
            simulations,
            chapterHistory,
          ),
          _ExamPhase.chapterPractice => _buildChapterPractice(
            context,
            l10n,
            content,
            settings,
            speech,
            explanations,
            signs,
          ),
        };
      },
    );
  }

  Widget _buildChaptersHub(
    BuildContext context,
    AppLocalizations l10n,
    OfficialQuizRepository officialQuiz,
    ContentRepository content,
    LearnerProgressSnapshot? progress,
    AppSettings settings,
    List<ExamSimulationRecord> simulations,
    Map<String, List<ChapterPracticeRecord>> chapterHistory,
  ) {
    final eventsByCard = progress?.eventsByCard ?? const {};
    final signsChapters = officialQuiz.chapters
        .where((c) => c.isSigns)
        .toList();
    final rulesChapters = officialQuiz.chapters
        .where((c) => !c.isSigns)
        .toList();

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxExamContentWidth,
        ),
        child: ListView(
          key: const Key('exam_chapters_list'),
          padding: const EdgeInsets.all(AppSpacing.space4),
          children: [
            Card(
              key: const Key('exam_simulation_card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: AppSpacing.space2),
                        Expanded(
                          child: Text(
                            l10n.examSimulationTitle,
                            style: context.appTypography.title,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      l10n.examRulesSummary,
                      style: context.appTypography.bodyMedium,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('exam_start_simulation_button'),
                        onPressed: () => _startSimulation(officialQuiz),
                        child: Text(l10n.examSimulationStart),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (simulations.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Card(
                key: const Key('exam_history_card'),
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.examHistoryCardTitle,
                        style: context.appTypography.title,
                        textHeightBehavior:
                            AppTypography.devanagariTextHeightBehavior,
                      ),
                      const SizedBox(height: AppSpacing.space3),
                      ExamTrendChart(simulationsNewestFirst: simulations),
                      const SizedBox(height: AppSpacing.space3),
                      const Divider(height: 1),
                      for (final record in simulations) ...[
                        ListTile(
                          key: Key('exam_history_item_${record.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(
                            record.passed
                                ? Icons.check_circle_rounded
                                : Icons.cancel_rounded,
                            color: record.passed
                                ? context.semanticColors.correct.ink
                                : context.semanticColors.incorrect.ink,
                          ),
                          title: Text(
                            '${record.passed ? l10n.examPassed : l10n.examNotPassed} · '
                            '${record.correct}/${record.totalQuestions} '
                            '(${record.roundedPercentCorrect}%)',
                            style: AppTypography.tabular(
                              context.appTypography.labelLarge,
                            ),
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                          subtitle: Text(
                            '${formatSimulationDate(record.completedAtUtc)} · '
                            '${formatSimulationDuration(record.duration)} · '
                            '${l10n.examErrorCount(record.errors)}',
                            style: AppTypography.tabular(
                              context.appTypography.caption,
                            ),
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                          trailing: const Icon(Icons.chevron_right_rounded),
                          onTap: () =>
                              Navigator.of(context, rootNavigator: true).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => ExamHistoryDetailScreen(
                                    record: record,
                                    officialQuiz: officialQuiz,
                                  ),
                                ),
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            Text(
              l10n.examSignsGroupHeading(signsChapters.length),
              key: const Key('exam_signs_group_heading'),
              style: context.appTypography.title,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space2),
            OutlinedButton.icon(
              key: const Key('exam_open_signs_button'),
              onPressed: () => context.push(AppRoutes.signs),
              icon: const Icon(Icons.signpost_outlined, size: 18),
              label: Text(l10n.signsOpenFromExam),
            ),
            const SizedBox(height: AppSpacing.space2),
            for (final chapter in signsChapters) ...[
              _ChapterCard(
                chapter: chapter,
                supportLocaleCode: settings.supportLocaleCode,
                stats: ExamWordHelper.chapterStats(
                  chapter: chapter,
                  chapterQuestions: officialQuiz.questionsForChapter(
                    chapter.id,
                  ),
                  eventsByCard: eventsByCard,
                ),
                sessionsNewestFirst: chapterHistory[chapter.id] ?? const [],
                onTap: () => _startChapterPractice(
                  chapter,
                  officialQuiz,
                  content,
                  progress,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
            const SizedBox(height: AppSpacing.space4),
            Text(
              l10n.examRulesGroupHeading(rulesChapters.length),
              key: const Key('exam_rules_group_heading'),
              style: context.appTypography.title,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            const SizedBox(height: AppSpacing.space2),
            for (final chapter in rulesChapters) ...[
              _ChapterCard(
                chapter: chapter,
                supportLocaleCode: settings.supportLocaleCode,
                stats: ExamWordHelper.chapterStats(
                  chapter: chapter,
                  chapterQuestions: officialQuiz.questionsForChapter(
                    chapter.id,
                  ),
                  eventsByCard: eventsByCard,
                ),
                sessionsNewestFirst: chapterHistory[chapter.id] ?? const [],
                onTap: () => _startChapterPractice(
                  chapter,
                  officialQuiz,
                  content,
                  progress,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChapterPractice(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
    UiSpeechController speech,
    OfficialExplanationsRepository? explanations,
    SignsRepository? signs,
  ) {
    final colors = Theme.of(context).colorScheme;
    final chapter = _activeChapter!;
    final q = _practiceQuestions[_practiceIndex];
    final answered = _practiceSelectedAnswer != null;
    final isCorrect = answered && _practiceSelectedAnswer == q.answer;
    final knownWords = answered
        ? ExamWordHelper.findKnownWords(q.text, content.concepts)
        : const <ContentConcept>[];
    final explanation = answered ? explanations?.forQuestion(q.id) : null;
    final matchedSign = (answered && q.figure != null)
        ? signs?.signForQuizId(q.id)
        : null;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _exitChapterPractice();
      },
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxExamContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.space3,
                  vertical: AppSpacing.space2,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  border: Border(
                    bottom: BorderSide(color: colors.outlineVariant),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      key: const Key('exam_practice_back_button'),
                      tooltip: l10n.examBackToChapters,
                      onPressed: _exitChapterPractice,
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    Expanded(
                      child: Text(
                        chapter.titleIt,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.appTypography.labelLarge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.space2),
                    Text(
                      '${_practiceIndex + 1} / ${_practiceQuestions.length}',
                      style: AppTypography.tabular(
                        context.appTypography.labelLarge,
                      ),
                    ),
                    if (chapter.isSigns)
                      IconButton(
                        key: const Key('exam_chapter_open_signs_button'),
                        tooltip: l10n.signsOpenFromExam,
                        onPressed: () => context.push(
                          AppRoutes.signsForKind(
                            signKindForOfficialChapter(chapter.id),
                          ),
                        ),
                        icon: const Icon(Icons.signpost_outlined),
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
                      if (q.figureAssetPath != null) ...[
                        OfficialFigureView(
                          assetPath: q.figureAssetPath!,
                          semanticLabel: '${chapter.titleIt} · #${q.id}',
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
                                style: context.appTypography.italianSentence,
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
                          NeutralExamChoiceButton(
                            key: const Key('exam_practice_vero_button'),
                            label: l10n.examTrueLabel,
                            selected: _practiceSelectedAnswer == true,
                            enabled: !answered,
                            onTap: () => _answerChapterQuestion(true),
                          ),
                          NeutralExamChoiceButton(
                            key: const Key('exam_practice_falso_button'),
                            label: l10n.examFalseLabel,
                            selected: _practiceSelectedAnswer == false,
                            enabled: !answered,
                            onTap: () => _answerChapterQuestion(false),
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
                            q.answer ? l10n.examTrueLabel : l10n.examFalseLabel,
                          ),
                        ),
                        if (explanation != null || matchedSign != null) ...[
                          const SizedBox(height: AppSpacing.space3),
                          OfficialExplanationSection(
                            explanation: explanation,
                            matchedSign: matchedSign,
                            supportLocaleCode: settings.supportLocaleCode,
                          ),
                        ],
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
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.space4,
                      AppSpacing.space2,
                      AppSpacing.space4,
                      AppSpacing.space3,
                    ),
                    child: FilledButton(
                      key: const Key('exam_practice_next_button'),
                      onPressed: _nextChapterQuestion,
                      child: Text(l10n.examNextQuestion),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  const _ChapterCard({
    required this.chapter,
    required this.supportLocaleCode,
    required this.stats,
    required this.sessionsNewestFirst,
    required this.onTap,
  });

  final OfficialQuizChapter chapter;
  final String supportLocaleCode;
  final ChapterProgressStats stats;
  final List<ChapterPracticeRecord> sessionsNewestFirst;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final subtitle = chapter.title(supportLocaleCode);
    final recentChronological = sessionsNewestFirst.take(5).toList().reversed;
    final trendText = [
      for (final s in recentChronological) '${s.roundedPercentCorrect}%',
    ].join(' → ');

    return Card(
      key: Key('exam_chapter_${chapter.id}'),
      child: InkWell(
        borderRadius: AppRadii.cardBorder,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          chapter.titleIt,
                          style: context.appTypography.labelLarge,
                        ),
                        if (subtitle != chapter.titleIt) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            style: AppTypography.forText(
                              context.appTypography.bodyMedium.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                              subtitle,
                            ),
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.space2),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
              const SizedBox(height: AppSpacing.space2),
              LinearProgressIndicator(
                value: stats.coverageFraction,
                minHeight: 6,
                backgroundColor: colors.surfaceContainerHigh,
              ),
              const SizedBox(height: AppSpacing.space2),
              Text(
                l10n.examChapterMeta(
                  stats.totalQuestions,
                  stats.correctPercent,
                ),
                style: AppTypography.tabular(context.appTypography.caption),
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              if (sessionsNewestFirst.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.space1),
                Text(
                  l10n.examChapterSessionsTrend(
                    sessionsNewestFirst.length,
                    trendText,
                  ),
                  key: Key('exam_chapter_trend_${chapter.id}'),
                  style: AppTypography.tabular(
                    context.appTypography.caption.copyWith(
                      color: colors.primary,
                    ),
                  ),
                  textHeightBehavior:
                      AppTypography.devanagariTextHeightBehavior,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
