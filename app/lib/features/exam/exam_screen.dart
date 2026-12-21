import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../ui/ui.dart';

enum _ExamPhase { hub, running, report }

/// Exam UI shell (`docs/ui/DESIGN.md` S6): honestly labelled as a draft
/// practice preview until the 30-question official bank is cleared, running
/// neutral Italian-only `Vero`/`Falso` statements with [ExamTimer] and
/// [scoreExam] post-submit review.
class ExamScreen extends ConsumerStatefulWidget {
  const ExamScreen({super.key});

  @override
  ConsumerState<ExamScreen> createState() => _ExamScreenState();
}

class _ExamScreenState extends ConsumerState<ExamScreen> {
  _ExamPhase _phase = _ExamPhase.hub;
  List<ContentExercise> _questions = const [];
  List<bool?> _answers = const [];
  Set<int> _flagged = const {};
  int _currentIndex = 0;
  ExamPolicy? _policy;
  ExamTimer? _timer;
  Timer? _ticker;
  ExamScore? _score;

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _startPreview(ContentRepository content) {
    final tfSteps = [
      for (final lesson in content.lessons)
        for (final step in lesson.steps)
          if (step.type == 'true_false') step,
    ];
    if (tfSteps.isEmpty) return;
    final policy = ExamPolicy(
      id: 'draft-preview-${tfSteps.length}q-v1',
      questionCount: tfSteps.length,
      maxErrors: tfSteps.length >= 30 ? 3 : 0,
      duration: Duration(minutes: tfSteps.length >= 30 ? 20 : 3),
    );
    final now = ref.read(clockProvider).nowUtc();
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _timer == null) return;
      if (_timer!.expired(ref.read(clockProvider).nowUtc())) {
        _submitExam();
      } else {
        setState(() {});
      }
    });
    setState(() {
      _questions = tfSteps;
      _answers = List<bool?>.filled(tfSteps.length, null);
      _flagged = {};
      _currentIndex = 0;
      _policy = policy;
      _timer = ExamTimer.start(now, policy);
      _score = null;
      _phase = _ExamPhase.running;
    });
  }

  Future<void> _submitExam() async {
    _ticker?.cancel();
    final policy = _policy;
    if (policy == null) return;
    final key = [for (final q in _questions) q.answer['value'] as bool];
    final result = scoreExam(policy, key, _answers);
    await ref.read(appSettingsProvider.notifier).recordExamResult({
      'policy_id': result.policyId,
      'correct': result.correct,
      'wrong': result.wrong,
      'unanswered': result.unanswered,
      'errors': result.errors,
      'passed': result.passed,
      'is_full_mock': _questions.length >= 30,
      'at_utc': ref.read(clockProvider).nowUtc().toIso8601String(),
    });
    if (!mounted) return;
    setState(() {
      _score = result;
      _phase = _ExamPhase.report;
    });
  }

  Future<void> _confirmSubmit() async {
    final l10n = AppLocalizations.of(context);
    final answered = _answers.where((a) => a != null).length;
    final unanswered = _answers.length - answered;
    final submit = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.examFinishDialogTitle),
        content: Text(
          l10n.examFinishDialogBody(answered, _answers.length, unanswered),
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
      await _submitExam();
    }
  }

  Future<void> _showOverviewSheet() async {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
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
                        setState(() => _currentIndex = i);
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
                  _confirmSubmit();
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
    final minutes = d.inMinutes.toString().padLeft(2, '0');
    final seconds = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();

    return contentAsync.when(
      loading: () => Center(child: Text(l10n.appTitle)),
      error: (err, _) => Center(child: Text('$err')),
      data: (content) => switch (_phase) {
        _ExamPhase.hub => _buildHub(context, l10n, content, settings),
        _ExamPhase.running => _buildRunner(context, l10n),
        _ExamPhase.report => _buildReport(context, l10n),
      },
    );
  }

  Widget _buildHub(
    BuildContext context,
    AppLocalizations l10n,
    ContentRepository content,
    AppSettings settings,
  ) {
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
              verdict: FeedbackVerdict.correctWithWarning,
              titleOverride: l10n.draftBadgeLabel,
              detail: l10n.examDraftPracticeBanner,
              liveRegion: false,
            ),
            const SizedBox(height: AppSpacing.space4),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.examRulesSummary,
                      style: context.appTypography.bodyLarge,
                      textHeightBehavior:
                          AppTypography.devanagariTextHeightBehavior,
                    ),
                    const SizedBox(height: AppSpacing.space4),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        key: const Key('exam_start_preview_button'),
                        onPressed: () => _startPreview(content),
                        child: Text(l10n.examStartPreview),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (settings.examHistory.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.space4),
              for (final entry in settings.examHistory.take(5)) ...[
                Card(
                  child: ListTile(
                    leading: Icon(
                      entry['passed'] == true
                          ? Icons.check_circle_rounded
                          : Icons.cancel_rounded,
                    ),
                    title: Text(
                      '${entry['passed'] == true ? l10n.examPassed : l10n.examNotPassed} · '
                      '${entry['correct']}/${(entry['correct'] as int? ?? 0) + (entry['wrong'] as int? ?? 0) + (entry['unanswered'] as int? ?? 0)}',
                    ),
                    subtitle: Text(
                      '${l10n.examErrorCount(entry['errors'] as int? ?? 0)} · '
                      '${entry['policy_id']}',
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.space2),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildRunner(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final remaining = _timer!.remaining(ref.read(clockProvider).nowUtc());
    final q = _questions[_currentIndex];
    final statement = q.prompt['it'] as String? ?? '';
    final selected = _answers[_currentIndex];
    final flagged = _flagged.contains(_currentIndex);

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
                    l10n.examQuestionOf(_currentIndex + 1, _questions.length),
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
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.space4),
                        child: Text(
                          statement,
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
                          onTap: () => setState(() {
                            _answers[_currentIndex] = true;
                          }),
                        ),
                        _NeutralExamChoiceButton(
                          key: const Key('exam_falso_button'),
                          label: l10n.examFalseLabel,
                          selected: selected == false,
                          onTap: () => setState(() {
                            _answers[_currentIndex] = false;
                          }),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.space4),
              child: Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  OutlinedButton(
                    onPressed: _currentIndex > 0
                        ? () => setState(() => _currentIndex--)
                        : null,
                    child: Text(l10n.examPrevious),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => setState(() {
                      if (flagged) {
                        _flagged = {..._flagged}..remove(_currentIndex);
                      } else {
                        _flagged = {..._flagged, _currentIndex};
                      }
                    }),
                    icon: Icon(
                      flagged ? Icons.flag_rounded : Icons.flag_outlined,
                    ),
                    label: Text(l10n.examFlagQuestion),
                  ),
                  FilledButton(
                    key: const Key('exam_next_or_finish_button'),
                    onPressed: _currentIndex + 1 < _questions.length
                        ? () => setState(() => _currentIndex++)
                        : _confirmSubmit,
                    child: Text(
                      _currentIndex + 1 < _questions.length
                          ? l10n.examNext
                          : l10n.examFinish,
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

  Widget _buildReport(BuildContext context, AppLocalizations l10n) {
    final score = _score!;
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
                  'Correct: ${score.correct} · Wrong: ${score.wrong} · '
                  'Unanswered: ${score.unanswered} · Policy: ${score.policyId}',
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(l10n.examReviewHeading, style: context.appTypography.title),
            const SizedBox(height: AppSpacing.space2),
            for (var i = 0; i < _questions.length; i++) ...[
              _ExamReviewCard(
                index: i,
                exercise: _questions[i],
                givenAnswer: _answers[i],
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
            const SizedBox(height: AppSpacing.space3),
            OutlinedButton(
              onPressed: () => setState(() => _phase = _ExamPhase.hub),
              child: Text(l10n.draftDialogClose),
            ),
          ],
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
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      child: OutlinedButton(
        onPressed: onTap,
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

class _ExamReviewCard extends StatelessWidget {
  const _ExamReviewCard({
    required this.index,
    required this.exercise,
    required this.givenAnswer,
  });

  final int index;
  final ContentExercise exercise;
  final bool? givenAnswer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final expected = exercise.answer['value'] as bool;
    final correct = givenAnswer == expected;
    final statement = exercise.prompt['it'] as String? ?? '';
    final fbEn = exercise.feedback('en').text;
    final fbNe = exercise.feedback('ne');

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  correct ? Icons.check_circle_rounded : Icons.cancel_rounded,
                  color: correct
                      ? context.semanticColors.correct.ink
                      : context.semanticColors.incorrect.ink,
                ),
                const SizedBox(width: AppSpacing.space2),
                Text(
                  '#${index + 1} · ${correct ? l10n.feedbackCorrect : l10n.feedbackIncorrect}',
                  style: context.appTypography.labelLarge,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(statement, style: context.appTypography.bodyLarge),
            const SizedBox(height: AppSpacing.space1),
            Text(
              'Key: ${expected ? "Vero" : "Falso"} · '
              'Yours: ${givenAnswer == null ? "Unanswered" : (givenAnswer! ? "Vero" : "Falso")}',
              style: context.appTypography.caption,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.examShowStudyExplanation,
              style: context.appTypography.caption,
            ),
            const SizedBox(height: AppSpacing.space1),
            LocalizedFallbackText(
              content: LocalizedString(
                en: fbEn,
                ne: fbNe.usedEnglishFallback ? null : fbNe.text,
              ),
              style: context.appTypography.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
