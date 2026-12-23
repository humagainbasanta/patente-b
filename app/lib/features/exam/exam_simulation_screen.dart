import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../core/db/exam_history_store.dart';
import '../../ui/ui.dart';
import 'exam_word_helper.dart';
import 'official_figure_view.dart';
import 'word_help_row.dart';
import 'tappable_question_text.dart';

/// Full-screen 30-question / 20-minute official Patente B exam simulation
/// (`AG-010`, upgraded in `AG-011A`):
/// - AppBar has a Back button, live countdown timer, and an **End exam** action.
/// - Both the system back gesture and the AppBar Back button open the
///   confirmation dialog ("End the exam? Your answers so far will be scored.")
///   with *Continue exam* and *End and see result* — never exiting silently.
/// - Ending early scores answered questions and counts unanswered ones as wrong,
///   clearly reporting the unanswered count on the result screen.
class ExamSimulationScreen extends ConsumerStatefulWidget {
  const ExamSimulationScreen({
    super.key,
    required this.officialQuiz,
    this.random,
  });

  final OfficialQuizRepository officialQuiz;
  final Random? random;

  @override
  ConsumerState<ExamSimulationScreen> createState() =>
      _ExamSimulationScreenState();
}

class _ExamSimulationScreenState extends ConsumerState<ExamSimulationScreen> {
  static const _uuid = Uuid();

  late final List<OfficialQuizQuestion> _questions;
  late final List<bool?> _answers;
  Set<int> _flagged = const {};
  int _index = 0;
  late final ExamPolicy _policy;
  late final ExamTimer _timer;
  Timer? _ticker;
  ExamScore? _score;
  bool _confirmDialogOpen = false;
  bool _submitting = false;
  BuildContext? _activeDialogContext;

  @override
  void initState() {
    super.initState();
    final targetCount = widget.officialQuiz.questions.length >= 30
        ? 30
        : widget.officialQuiz.questions.length;
    _questions = ExamWordHelper.buildSimulationQuestions(
      widget.officialQuiz,
      count: targetCount,
      random: widget.random,
    );
    _answers = List<bool?>.filled(_questions.length, null);
    _policy = targetCount == 30
        ? const ExamPolicy()
        : ExamPolicy(
            id: 'patente-b-sim-${_questions.length}q-v1',
            questionCount: _questions.length,
            maxErrors: 3.clamp(0, _questions.length),
            duration: const Duration(minutes: 20),
          );
    final now = ref.read(clockProvider).nowUtc();
    _timer = ExamTimer.start(now, _policy);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _score != null) return;
      if (_timer.expired(ref.read(clockProvider).nowUtc())) {
        final dialogCtx = _activeDialogContext;
        if (dialogCtx != null && dialogCtx.mounted) {
          Navigator.of(dialogCtx).pop(false);
        }
        _submitSimulation();
      } else {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _submitSimulation() async {
    if (_submitting || _score != null) return;
    _submitting = true;
    _ticker?.cancel();

    final key = [for (final q in _questions) q.answer];
    final result = scoreExam(_policy, key, _answers);

    final now = ref.read(clockProvider).nowUtc();
    final rawElapsed = now.difference(_timer.startedAt);
    final elapsed = rawElapsed.isNegative
        ? Duration.zero
        : (rawElapsed > _policy.duration ? _policy.duration : rawElapsed);
    final wrongQuestionIds = <int>[];
    final unansweredQuestionIds = <int>[];

    // Record answered simulation questions through LearningService so chapter
    // accuracy updates and wrong answers enter Needs practice automatically.
    final service = ref.read(learningServiceProvider);
    final simSessionId = 'official_sim:${_uuid.v4()}';
    for (var i = 0; i < _questions.length; i++) {
      final q = _questions[i];
      final given = _answers[i];
      if (given == null) {
        unansweredQuestionIds.add(q.id);
        continue;
      }
      if (given != q.answer) {
        wrongQuestionIds.add(q.id);
      }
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

    await ref
        .read(examHistoryStoreProvider)
        .saveSimulation(
          ExamSimulationRecord(
            completedAtUtc: now,
            duration: elapsed,
            totalQuestions: _questions.length,
            correct: result.correct,
            wrong: result.wrong,
            unanswered: result.unanswered,
            errors: result.errors,
            passed: result.passed,
            wrongQuestionIds: wrongQuestionIds,
            unansweredQuestionIds: unansweredQuestionIds,
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();

    await ref.read(appSettingsProvider.notifier).recordExamResult({
      'policy_id': result.policyId,
      'correct': result.correct,
      'wrong': result.wrong,
      'unanswered': result.unanswered,
      'errors': result.errors,
      'passed': result.passed,
      'duration_seconds': elapsed.inSeconds,
      'wrong_question_ids': wrongQuestionIds,
      'unanswered_question_ids': unansweredQuestionIds,
      'is_full_mock': _questions.length >= 30,
      'at_utc': now.toIso8601String(),
    });
    if (!mounted) return;
    setState(() {
      _score = result;
      _submitting = false;
    });
  }

  Future<void> _confirmEndExam() async {
    if (_confirmDialogOpen || _submitting || _score != null) return;
    _confirmDialogOpen = true;
    final l10n = AppLocalizations.of(context);
    final answered = _answers.where((a) => a != null).length;
    final unanswered = _answers.length - answered;
    bool? shouldEnd;
    try {
      shouldEnd = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          _activeDialogContext = dialogContext;
          return AlertDialog(
            key: const Key('exam_end_confirm_dialog'),
            scrollable: true,
            title: Text(
              l10n.examEndDialogTitle,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            content: Text(
              l10n.examEndDialogBody(answered, _answers.length, unanswered),
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
            ),
            actions: [
              OutlinedButton(
                key: const Key('exam_continue_button'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(l10n.examContinueAction),
              ),
              FilledButton(
                key: const Key('exam_confirm_submit_button'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(l10n.examEndAndSeeResult),
              ),
            ],
          );
        },
      );
    } finally {
      _confirmDialogOpen = false;
      _activeDialogContext = null;
    }
    if (shouldEnd == true && mounted) {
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
                  for (var i = 0; i < _questions.length; i++)
                    OutlinedButton(
                      onPressed: () {
                        setState(() => _index = i);
                        Navigator.of(sheetContext).pop();
                      },
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(
                          AppTouchTargets.minSize,
                          AppTouchTargets.minSize,
                        ),
                        backgroundColor: _answers[i] != null
                            ? colors.primaryContainer
                            : null,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('${i + 1}'),
                          if (_flagged.contains(i)) ...[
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
                  _confirmEndExam();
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
    final content = ref.watch(contentRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);
    final isFinished = _score != null;

    return PopScope(
      canPop: isFinished,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmEndExam();
      },
      child: Scaffold(
        appBar: isFinished
            ? _buildReportAppBar(context, l10n)
            : _buildRunningAppBar(context, l10n),
        body: SafeArea(
          top: false,
          child: isFinished
              ? _buildReportBody(context, l10n, content, settings, speech)
              : _buildRunningBody(context, l10n),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildRunningAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    final remaining = _timer.remaining(ref.read(clockProvider).nowUtc());
    final textScale = MediaQuery.textScalerOf(context).scale(16) / 16;
    final maxActionWidth = (MediaQuery.sizeOf(context).width * 0.45).clamp(
      120.0,
      240.0,
    );
    return AppBar(
      toolbarHeight: textScale > 1.35 ? 80 : null,
      titleSpacing: AppSpacing.space1,
      leading: IconButton(
        key: const Key('exam_sim_back_button'),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: _confirmEndExam,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.timer_outlined, size: 20),
          const SizedBox(width: AppSpacing.space1),
          Flexible(
            child: Text(
              _formatRemaining(remaining),
              key: const Key('exam_timer_text'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.tabular(context.appTypography.title),
            ),
          ),
        ],
      ),
      actions: [
        ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxActionWidth),
          child: Padding(
            padding: const EdgeInsets.only(right: AppSpacing.space2),
            child: TextButton(
              key: const Key('exam_end_button'),
              onPressed: _confirmEndExam,
              style: TextButton.styleFrom(
                minimumSize: const Size(
                  AppTouchTargets.minSize,
                  AppTouchTargets.minSize,
                ),
              ),
              child: Text(
                l10n.examEndAction,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ),
        ),
      ],
    );
  }

  PreferredSizeWidget _buildReportAppBar(
    BuildContext context,
    AppLocalizations l10n,
  ) {
    return AppBar(
      leading: IconButton(
        key: const Key('exam_report_back_button'),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        onPressed: () => Navigator.of(context).pop(),
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      title: Text(
        l10n.examSimulationTitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.appTypography.title,
        textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
      ),
    );
  }

  Widget _buildRunningBody(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final q = _questions[_index];
    final selected = _answers[_index];
    final flagged = _flagged.contains(_index);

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
                vertical: AppSpacing.space1,
              ),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                border: Border(
                  bottom: BorderSide(color: colors.outlineVariant),
                ),
              ),
              child: Wrap(
                spacing: AppSpacing.space3,
                runSpacing: AppSpacing.space1,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    l10n.examQuestionOf(_index + 1, _questions.length),
                    style: AppTypography.tabular(
                      context.appTypography.labelLarge,
                    ),
                  ),
                  OutlinedButton.icon(
                    key: const Key('exam_overview_button'),
                    onPressed: _showOverviewSheet,
                    icon: const Icon(Icons.grid_view_rounded, size: 18),
                    label: Text(l10n.examOverviewButton),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (q.figureAssetPath != null) ...[
                      OfficialFigureView(
                        assetPath: q.figureAssetPath!,
                        semanticLabel: 'Question ${_index + 1}',
                        maxHeight: 140,
                      ),
                      const SizedBox(height: AppSpacing.space2),
                    ],
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space3),
                        child: Text(
                          q.text,
                          style: context.appTypography.italianSentence,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    Wrap(
                      spacing: AppSpacing.space3,
                      runSpacing: AppSpacing.space3,
                      children: [
                        NeutralExamChoiceButton(
                          key: const Key('exam_vero_button'),
                          label: l10n.examTrueLabel,
                          selected: selected == true,
                          enabled: true,
                          onTap: () => setState(() {
                            _answers[_index] = true;
                          }),
                        ),
                        NeutralExamChoiceButton(
                          key: const Key('exam_falso_button'),
                          label: l10n.examFalseLabel,
                          selected: selected == false,
                          enabled: true,
                          onTap: () => setState(() {
                            _answers[_index] = false;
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
                      onPressed: _index > 0
                          ? () => setState(() => _index--)
                          : null,
                      child: Text(l10n.examPrevious),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => setState(() {
                        if (flagged) {
                          _flagged = {..._flagged}..remove(_index);
                        } else {
                          _flagged = {..._flagged, _index};
                        }
                      }),
                      icon: Icon(
                        flagged ? Icons.flag_rounded : Icons.flag_outlined,
                      ),
                      label: Text(l10n.examFlagQuestion),
                    ),
                    FilledButton(
                      key: const Key('exam_next_or_finish_button'),
                      onPressed: _index + 1 < _questions.length
                          ? () => setState(() => _index++)
                          : _confirmEndExam,
                      child: Text(
                        _index + 1 < _questions.length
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

  Widget _buildReportBody(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository? content,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final score = _score!;
    final mistakes = <(int, OfficialQuizQuestion, bool?)>[];
    for (var i = 0; i < _questions.length; i++) {
      if (_answers[i] != _questions[i].answer) {
        mistakes.add((i, _questions[i], _answers[i]));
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
                  '${score.correct}/${_questions.length} · '
                  '${l10n.examErrorCount(score.errors)}',
            ),
            const SizedBox(height: AppSpacing.space3),
            Card(
              key: const Key('exam_result_breakdown_card'),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.space4,
                      runSpacing: AppSpacing.space2,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.check_circle_outline_rounded,
                              size: 18,
                              color: context.semanticColors.correct.ink,
                            ),
                            const SizedBox(width: AppSpacing.space1),
                            Flexible(
                              child: Text(
                                l10n.examResultCorrectCount(
                                  score.correct,
                                  _questions.length,
                                ),
                                style: AppTypography.tabular(
                                  context.appTypography.labelLarge,
                                ),
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              size: 18,
                              color: context.semanticColors.incorrect.ink,
                            ),
                            const SizedBox(width: AppSpacing.space1),
                            Flexible(
                              child: Text(
                                l10n.examResultWrongCount(score.wrong),
                                style: AppTypography.tabular(
                                  context.appTypography.labelLarge,
                                ),
                                textHeightBehavior:
                                    AppTypography.devanagariTextHeightBehavior,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.help_outline_rounded,
                          size: 18,
                          color: score.unanswered > 0
                              ? context.semanticColors.incorrect.ink
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.space1),
                        Expanded(
                          child: Text(
                            l10n.examResultUnansweredCount(score.unanswered),
                            key: const Key('exam_result_unanswered_text'),
                            style: context.appTypography.bodyMedium,
                            textHeightBehavior:
                                AppTypography.devanagariTextHeightBehavior,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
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
                ExamMistakeCard(
                  index: item.$1,
                  question: item.$2,
                  givenAnswer: item.$3,
                  knownWords: content == null
                      ? const []
                      : ExamWordHelper.findKnownWords(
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
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.examBackToChapters),
            ),
          ],
        ),
      ),
    );
  }
}

class NeutralExamChoiceButton extends StatelessWidget {
  const NeutralExamChoiceButton({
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

class ExamMistakeCard extends StatelessWidget {
  const ExamMistakeCard({
    super.key,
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
    final answerText = givenAnswer == null
        ? l10n.examUnansweredLabel
        : (givenAnswer! ? l10n.examTrueLabel : l10n.examFalseLabel);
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
                    '#${index + 1} · ${l10n.examCorrectAnswerLabel(question.answer ? l10n.examTrueLabel : l10n.examFalseLabel)}',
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
            TappableQuestionText(
              text: question.text,
              style: context.appTypography.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.space1),
            Text(
              l10n.examYourAnswerLabel(answerText),
              style: context.appTypography.caption,
              textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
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
