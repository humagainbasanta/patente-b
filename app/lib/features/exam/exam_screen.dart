import 'dart:async';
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
import '../../core/content/official_quiz_repository.dart';
import '../../core/content/signs_repository.dart';
import '../../ui/ui.dart';
import 'exam_word_helper.dart';
import 'official_figure_view.dart';
import 'word_help_row.dart';

enum _ExamPhase { hub, chapterPractice, simulationRunning, simulationReport }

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

  // Full 30-question exam simulation state
  List<OfficialQuizQuestion> _simQuestions = const [];
  List<bool?> _simAnswers = const [];
  Set<int> _simFlagged = const {};
  int _simIndex = 0;
  ExamPolicy? _simPolicy;
  ExamTimer? _simTimer;
  Timer? _simTicker;
  ExamScore? _simScore;

  @override
  void dispose() {
    _simTicker?.cancel();
    super.dispose();
  }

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
      _phase = _ExamPhase.chapterPractice;
    });
  }

  Future<void> _answerChapterQuestion(bool chosen) async {
    if (_practiceSelectedAnswer != null) return;
    final q = _practiceQuestions[_practiceIndex];
    setState(() => _practiceSelectedAnswer = chosen);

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

  void _nextChapterQuestion() {
    if (_practiceIndex + 1 < _practiceQuestions.length) {
      setState(() {
        _practiceIndex++;
        _practiceSelectedAnswer = null;
      });
    } else {
      setState(() {
        _phase = _ExamPhase.hub;
        _practiceSelectedAnswer = null;
      });
    }
  }

  void _startSimulation(OfficialQuizRepository officialQuiz) {
    final targetCount = officialQuiz.questions.length >= 30
        ? 30
        : officialQuiz.questions.length;
    if (targetCount == 0) return;

    final picked = ExamWordHelper.buildSimulationQuestions(
      officialQuiz,
      count: targetCount,
      random: widget.random,
    );
    final policy = targetCount == 30
        ? const ExamPolicy()
        : ExamPolicy(
            id: 'patente-b-sim-${picked.length}q-v1',
            questionCount: picked.length,
            maxErrors: 3.clamp(0, picked.length),
            duration: const Duration(minutes: 20),
          );
    final now = ref.read(clockProvider).nowUtc();
    _simTicker?.cancel();
    _simTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _simTimer == null) return;
      if (_simTimer!.expired(ref.read(clockProvider).nowUtc())) {
        _submitSimulation();
      } else {
        setState(() {});
      }
    });
    setState(() {
      _simQuestions = picked;
      _simAnswers = List<bool?>.filled(picked.length, null);
      _simFlagged = {};
      _simIndex = 0;
      _simPolicy = policy;
      _simTimer = ExamTimer.start(now, policy);
      _simScore = null;
      _phase = _ExamPhase.simulationRunning;
    });
  }

  Future<void> _submitSimulation() async {
    _simTicker?.cancel();
    final policy = _simPolicy;
    if (policy == null) return;

    final key = [for (final q in _simQuestions) q.answer];
    final result = scoreExam(policy, key, _simAnswers);

    // Record answered simulation questions through LearningService so chapter
    // accuracy updates and wrong answers enter Needs practice automatically.
    final service = ref.read(learningServiceProvider);
    final simSessionId = 'official_sim:${_uuid.v4()}';
    for (var i = 0; i < _simQuestions.length; i++) {
      final given = _simAnswers[i];
      if (given == null) continue;
      final q = _simQuestions[i];
      await service.recordAttempt(
        AttemptCommand(
          attemptId: _uuid.v4(),
          sessionId: simSessionId,
          cardId: q.cardId,
          mode: AttemptMode.retrieval,
          response: TrueFalseResponse(expected: q.answer, answer: given),
          contentVersion: 'official-ab-1',
        ),
      );
    }
    ref.read(progressRevisionProvider.notifier).bump();

    await ref.read(appSettingsProvider.notifier).recordExamResult({
      'policy_id': result.policyId,
      'correct': result.correct,
      'wrong': result.wrong,
      'unanswered': result.unanswered,
      'errors': result.errors,
      'passed': result.passed,
      'is_full_mock': _simQuestions.length >= 30,
      'at_utc': ref.read(clockProvider).nowUtc().toIso8601String(),
    });
    if (!mounted) return;
    setState(() {
      _simScore = result;
      _phase = _ExamPhase.simulationReport;
    });
  }

  Future<void> _confirmSubmitSimulation() async {
    final l10n = AppLocalizations.of(context);
    final answered = _simAnswers.where((a) => a != null).length;
    final unanswered = _simAnswers.length - answered;
    final submit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.examFinishDialogTitle),
        content: Text(
          l10n.examFinishDialogBody(answered, _simAnswers.length, unanswered),
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            key: const Key('exam_confirm_submit_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.examSubmitConfirm),
          ),
        ],
      ),
    );
    if (submit == true) {
      await _submitSimulation();
    }
  }

  Future<void> _showOverviewSheet() async {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.examOverviewButton,
                style: sheetContext.appTypography.title,
              ),
              const SizedBox(height: AppSpacing.space3),
              Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  for (var i = 0; i < _simQuestions.length; i++)
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _simIndex = i);
                        Navigator.of(sheetContext).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          AppTouchTargets.minSize,
                          AppTouchTargets.minSize,
                        ),
                        backgroundColor: _simAnswers[i] != null
                            ? colors.primaryContainer
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${i + 1}'),
                          if (_simFlagged.contains(i)) ...[
                            const SizedBox(width: 4),
                            const Icon(Icons.flag_rounded, size: 14),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.space4),
              FilledButton(
                onPressed: () {
                  Navigator.of(sheetContext).pop();
                  _confirmSubmitSimulation();
                },
                child: Text(l10n.examFinish),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRemaining(Duration d) {
    final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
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
          ),
          _ExamPhase.chapterPractice => _buildChapterPractice(
            context,
            l10n,
            content,
            settings,
            speech,
          ),
          _ExamPhase.simulationRunning => _buildSimulationRunner(context, l10n),
          _ExamPhase.simulationReport => _buildSimulationReport(
            context,
            l10n,
            content,
            settings,
            speech,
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
            if (settings.examHistory.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              Text(
                l10n.examHistoryHeading,
                style: context.appTypography.title,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
              const SizedBox(height: AppSpacing.space2),
              for (final entry in settings.examHistory.take(5)) ...[
                Card(
                  child: ListTile(
                    leading: Icon(
                      entry['passed'] == true
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                      color: entry['passed'] == true
                          ? context.semanticColors.correct.ink
                          : context.semanticColors.incorrect.ink,
                    ),
                    title: Text(
                      '${entry['passed'] == true ? l10n.examPassed : l10n.examNotPassed} · '
                      '${entry['correct']}/${(entry['correct'] as int? ?? 0) + (entry['wrong'] as int? ?? 0) + (entry['unanswered'] as int? ?? 0)}',
                    ),
                    subtitle: Text(
                      l10n.examErrorCount(entry['errors'] as int? ?? 0),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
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
  ) {
    final colors = Theme.of(context).colorScheme;
    final chapter = _activeChapter!;
    final q = _practiceQuestions[_practiceIndex];
    final answered = _practiceSelectedAnswer != null;
    final isCorrect = answered && _practiceSelectedAnswer == q.answer;
    final knownWords = answered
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
                    onPressed: () => setState(() {
                      _phase = _ExamPhase.hub;
                      _practiceSelectedAnswer = null;
                    }),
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
                        _NeutralExamChoiceButton(
                          key: const Key('exam_practice_vero_button'),
                          label: l10n.examTrueLabel,
                          selected: _practiceSelectedAnswer == true,
                          enabled: !answered,
                          onTap: () => _answerChapterQuestion(true),
                        ),
                        _NeutralExamChoiceButton(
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
                  border: Border(top: BorderSide(color: colors.outlineVariant)),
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
    );
  }

  Widget _buildSimulationRunner(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final remaining = _simTimer!.remaining(ref.read(clockProvider).nowUtc());
    final q = _simQuestions[_simIndex];
    final selected = _simAnswers[_simIndex];
    final flagged = _simFlagged.contains(_simIndex);

    return Align(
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
                horizontal: AppSpacing.space4,
                vertical: AppSpacing.space2,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                border: Border(
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Wrap(
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space2,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined, size: 20),
                      const SizedBox(width: AppSpacing.space1),
                      Text(
                        _formatRemaining(remaining),
                        key: const Key('exam_timer_text'),
                        style: AppTypography.tabular(
                          context.appTypography.title,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    l10n.examQuestionOf(_simIndex + 1, _simQuestions.length),
                    style: AppTypography.tabular(
                      context.appTypography.labelLarge,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _showOverviewSheet,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(l10n.examOverviewButton),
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
                        semanticLabel: 'Question ${_simIndex + 1}',
                      ),
                      const SizedBox(height: AppSpacing.space3),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        child: Text(
                          q.text,
                          style: context.appTypography.italianSentence,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    Wrap(
                      spacing: AppSpacing.space3,
                      runSpacing: AppSpacing.space3,
                      children: [
                        _NeutralExamChoiceButton(
                          key: const Key('exam_vero_button'),
                          label: l10n.examTrueLabel,
                          selected: selected == true,
                          enabled: true,
                          onTap: () => setState(() {
                            _simAnswers[_simIndex] = true;
                          }),
                        ),
                        _NeutralExamChoiceButton(
                          key: const Key('exam_falso_button'),
                          label: l10n.examFalseLabel,
                          selected: selected == false,
                          enabled: true,
                          onTap: () => setState(() {
                            _simAnswers[_simIndex] = false;
                          }),
                        ),
                      ],
                    ),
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
                child: Wrap(
                  spacing: AppSpacing.space2,
                  runSpacing: AppSpacing.space2,
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    OutlinedButton(
                      onPressed: _simIndex > 0
                          ? () => setState(() => _simIndex--)
                          : null,
                      child: Text(l10n.examPrevious),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        if (flagged) {
                          _simFlagged = {..._simFlagged}..remove(_simIndex);
                        } else {
                          _simFlagged = {..._simFlagged, _simIndex};
                        }
                      }),
                      icon: Icon(
                        flagged ? Icons.flag_rounded : Icons.flag_outlined,
                      ),
                      label: Text(l10n.examFlagQuestion),
                    ),
                    FilledButton(
                      key: const Key('exam_next_or_finish_button'),
                      onPressed: _simIndex + 1 < _simQuestions.length
                          ? () => setState(() => _simIndex++)
                          : _confirmSubmitSimulation,
                      child: Text(
                        _simIndex + 1 < _simQuestions.length
                            ? l10n.examNext
                            : l10n.examFinish,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimulationReport(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final score = _simScore!;
    final mistakes = <(int, OfficialQuizQuestion, bool?)>[];
    for (var i = 0; i < _simQuestions.length; i++) {
      if (_simAnswers[i] != _simQuestions[i].answer) {
        mistakes.add((i, _simQuestions[i], _simAnswers[i]));
      }
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppBreakpoints.maxExamContentWidth,
        ),
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.space4),
          children: [
            SemanticFeedbackBanner(
              verdict: score.passed
                  ? FeedbackVerdict.correct
                  : FeedbackVerdict.incorrect,
              titleOverride: score.passed
                  ? l10n.examPassed
                  : l10n.examNotPassed,
              detail:
                  '${score.correct}/${_simQuestions.length} · '
                  '${l10n.examErrorCount(score.errors)} '
                  '(wrong: ${score.wrong}, unanswered: ${score.unanswered})',
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(
              l10n.examMistakesHeading(mistakes.length),
              style: context.appTypography.title,
            ),
            const SizedBox(height: AppSpacing.space2),
            if (mistakes.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.space4),
                  child: Text(
                    l10n.examNoMistakes,
                    style: context.appTypography.bodyLarge,
                  ),
                ),
              )
            else
              for (final item in mistakes) ...[
                _ExamMistakeCard(
                  index: item.$1,
                  question: item.$2,
                  givenAnswer: item.$3,
                  knownWords: ExamWordHelper.findKnownWords(
                    item.$2.text,
                    content.concepts,
                  ),
                  supportLocaleCode: settings.supportLocaleCode,
                  speech: speech,
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
            const SizedBox(height: AppSpacing.space3),
            FilledButton(
              key: const Key('exam_report_close_button'),
              onPressed: () => setState(() => _phase = _ExamPhase.hub),
              child: Text(l10n.examBackToChapters),
            ),
          ],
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
    required this.onTap,
  });

  final OfficialQuizChapter chapter;
  final String supportLocaleCode;
  final ChapterProgressStats stats;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final subtitle = chapter.title(supportLocaleCode);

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
            ],
          ),
        ),
      ),
    );
  }
}

class _NeutralExamChoiceButton extends StatelessWidget {
  const _NeutralExamChoiceButton({
    super.key,
    required this.label,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: OutlinedButton(
        onPressed: enabled ? onTap : null,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(140, AppTouchTargets.minExamChoiceHeight),
          backgroundColor: selected
              ? colors.primaryContainer
              : colors.surfaceContainerLow,
          foregroundColor: selected
              ? colors.onPrimaryContainer
              : colors.onSurface,
          side: BorderSide(
            color: selected ? colors.primary : colors.outline,
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
            ),
            const SizedBox(width: AppSpacing.space2),
            Text(label),
          ],
        ),
      ),
    );
  }
}

class _ExamMistakeCard extends StatelessWidget {
  const _ExamMistakeCard({
    required this.index,
    required this.question,
    required this.givenAnswer,
    required this.knownWords,
    required this.supportLocaleCode,
    required this.speech,
  });

  final int index;
  final OfficialQuizQuestion question;
  final bool? givenAnswer;
  final List<ContentConcept> knownWords;
  final String supportLocaleCode;
  final UiSpeechController speech;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      key: Key('exam_mistake_${question.id}'),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.cancel_rounded,
                  color: context.semanticColors.incorrect.ink,
                ),
                const SizedBox(width: AppSpacing.space2),
                Expanded(
                  child: Text(
                    '#${index + 1} · ${l10n.examCorrectAnswerLabel(question.answer ? "Vero" : "Falso")}',
                    style: context.appTypography.labelLarge,
                  ),
                ),
              ],
            ),
            if (question.figureAssetPath != null) ...[
              const SizedBox(height: AppSpacing.space2),
              OfficialFigureView(
                assetPath: question.figureAssetPath!,
                semanticLabel: 'Question #${index + 1}',
                maxHeight: 140,
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            Text(question.text, style: context.appTypography.bodyLarge),
            const SizedBox(height: AppSpacing.space1),
            Text(
              'Yours: ${givenAnswer == null ? "Unanswered" : (givenAnswer! ? "Vero" : "Falso")}',
              style: context.appTypography.caption,
            ),
            if (knownWords.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space3),
              WordHelpRow(
                words: knownWords,
                supportLocaleCode: supportLocaleCode,
                speech: speech,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
