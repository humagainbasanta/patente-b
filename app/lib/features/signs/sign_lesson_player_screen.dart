import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:learning/learning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../app/app_settings.dart';
import '../../app/providers.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/official_explanations_repository.dart';
import '../../core/content/official_quiz_repository.dart';
import '../../core/content/sign_lessons_repository.dart';
import '../../core/content/signs_repository.dart';
import '../../ui/ui.dart';
import '../exam/exam_simulation_screen.dart';
import '../exam/exam_word_helper.dart';
import '../exam/official_explanation_card.dart';
import '../exam/official_figure_view.dart';
import '../exam/word_help_row.dart';

/// Lesson player for the Road-signs chapter in Learn (`AG-011F`):
/// plays `discover`, `pick_name`, `pick_sign`, `listen_pick`, and 3 linked
/// `official_tf` questions (with Part C's Why? explanation and Part D's
/// auto-play pronunciation).
class SignLessonPlayerScreen extends ConsumerStatefulWidget {
  const SignLessonPlayerScreen({super.key, required this.lessonId});

  final String lessonId;

  @override
  ConsumerState<SignLessonPlayerScreen> createState() =>
      _SignLessonPlayerScreenState();
}

class _SignLessonPlayerScreenState
    extends ConsumerState<SignLessonPlayerScreen> {
  static const _uuid = Uuid();

  bool _initialized = false;
  late String _sessionId;
  int _index = 0;
  bool _completed = false;
  String? _selectedSignOptionId;
  bool? _selectedTfAnswer;
  int _correctCount = 0;
  int _scoredCount = 0;
  final Set<String> _autoPlayedKeys = {};

  Future<void> _initCursor(SignLesson lesson) async {
    if (_initialized) return;
    _initialized = true;
    _sessionId = SignLessonsRepository.sessionIdFor(lesson.id);
    final existing = await ref.read(learnerStoreProvider).session(_sessionId);
    if (!mounted) return;
    final savedCursor = existing?.cursor ?? 0;
    setState(() {
      _index = savedCursor > 0 && savedCursor < lesson.steps.length
          ? savedCursor
          : 0;
    });
  }

  Future<void> _advanceStep(SignLesson lesson) async {
    final nextIndex = _index + 1;
    final store = ref.read(learnerStoreProvider);
    final now = ref.read(clockProvider).nowUtc();
    await store.putSession(
      SessionState(
        sessionId: _sessionId,
        cursor: nextIndex.clamp(0, lesson.steps.length),
        updatedAt: now,
      ),
    );
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    setState(() {
      _selectedSignOptionId = null;
      _selectedTfAnswer = null;
      if (nextIndex >= lesson.steps.length) {
        _completed = true;
      } else {
        _index = nextIndex;
      }
    });
  }

  Future<void> _answerSignChoice(
    SignLessonStep step,
    RoadSign targetSign,
    String chosenSignId,
  ) async {
    if (_selectedSignOptionId != null) return;
    final isCorrect = chosenSignId == targetSign.id;
    setState(() {
      _selectedSignOptionId = chosenSignId;
      _scoredCount++;
      if (isCorrect) _correctCount++;
    });

    await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _uuid.v4(),
            sessionId: _sessionId,
            cardId: targetSign.cardId,
            mode: AttemptMode.retrieval,
            response: ChoiceResponse(
              ChoiceKey(
                optionIds: step.optionSignIds.toSet(),
                correctOptionId: targetSign.id,
              ),
              chosenSignId,
            ),
            contentVersion: 'sign-lessons-1',
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> _answerOfficialTf(
    OfficialQuizQuestion question,
    bool chosen,
  ) async {
    if (_selectedTfAnswer != null) return;
    final isCorrect = chosen == question.answer;
    setState(() {
      _selectedTfAnswer = chosen;
      _scoredCount++;
      if (isCorrect) _correctCount++;
    });

    await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _uuid.v4(),
            sessionId: _sessionId,
            cardId: question.cardId,
            mode: AttemptMode.retrieval,
            response: TrueFalseResponse(
              expected: question.answer,
              answer: chosen,
            ),
            contentVersion: 'official-ab-1',
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final signLessonsAsync = ref.watch(signLessonsRepositoryProvider);
    final signsAsync = ref.watch(signsRepositoryProvider);
    final officialAsync = ref.watch(officialQuizRepositoryProvider);
    final explanations = ref
        .watch(officialExplanationsRepositoryProvider)
        .value;
    final content = ref.watch(contentRepositoryProvider).value;
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();
    final speech = ref.watch(uiSpeechControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          signLessonsAsync.value?.getLesson(widget.lessonId)?.titleIt ??
              l10n.signsScreenTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: context.appTypography.title,
        ),
      ),
      body: SafeArea(
        top: false,
        child: signLessonsAsync.when(
          loading: () => Center(child: Text(l10n.signsScreenTitle)),
          error: (err, _) => Center(child: Text('$err')),
          data: (signLessonsRepo) {
            final lesson = signLessonsRepo.getLesson(widget.lessonId);
            final signsRepo = signsAsync.value;
            final officialQuiz = officialAsync.value;
            if (lesson == null || signsRepo == null || officialQuiz == null) {
              return Center(child: Text(l10n.signsScreenTitle));
            }
            if (!_initialized) {
              _initCursor(lesson);
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxFocusedContentWidth,
                ),
                child: _completed
                    ? _buildCompleted(context, l10n, lesson)
                    : _buildStep(
                        context,
                        l10n,
                        lesson,
                        lesson.steps[_index],
                        signsRepo,
                        officialQuiz,
                        explanations,
                        content,
                        settings,
                        speech,
                      ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCompleted(
    BuildContext context,
    AppLocalizations l10n,
    SignLesson lesson,
  ) {
    final pct = _scoredCount == 0
        ? 100
        : ((_correctCount * 100.0) / _scoredCount).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.check_circle_rounded,
              size: 56,
              color: context.semanticColors.correct.ink,
            ),
            const SizedBox(height: AppSpacing.space3),
            Text(
              lesson.titleIt,
              style: context.appTypography.headline,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space2),
            Text(
              l10n.vocabQuizScoreSummary(_correctCount, _scoredCount, pct),
              key: const Key('sign_lesson_completed_summary'),
              style: context.appTypography.title,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.space4),
            FilledButton(
              key: const Key('sign_lesson_back_home_button'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(l10n.lessonBackToHome),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep(
    BuildContext context,
    AppLocalizations l10n,
    SignLesson lesson,
    SignLessonStep step,
    SignsRepository signsRepo,
    OfficialQuizRepository officialQuiz,
    OfficialExplanationsRepository? explanations,
    ContentRepository? content,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final colors = Theme.of(context).colorScheme;
    final targetSign = signsRepo.getSign(step.signId);
    if (targetSign == null) {
      return Center(
        child: FilledButton(
          onPressed: () => _advanceStep(lesson),
          child: Text(l10n.actionContinue),
        ),
      );
    }

    final isDiscover = step.type == SignLessonStepType.discover;
    final isOfficialTf = step.type == SignLessonStepType.officialTf;
    final answered = isDiscover
        ? true
        : (isOfficialTf
              ? _selectedTfAnswer != null
              : _selectedSignOptionId != null);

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
                  value: (_index + 1) / lesson.steps.length,
                  minHeight: 6,
                  backgroundColor: colors.surfaceContainerHigh,
                ),
              ),
              const SizedBox(width: AppSpacing.space2),
              Text(
                '${_index + 1} / ${lesson.steps.length}',
                style: AppTypography.tabular(context.appTypography.caption),
              ),
            ],
          ),
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.space4),
            child: switch (step.type) {
              SignLessonStepType.discover => _buildDiscoverBody(
                context,
                l10n,
                lesson,
                targetSign,
                settings,
                speech,
              ),
              SignLessonStepType.pickName => _buildPickNameBody(
                context,
                l10n,
                step,
                targetSign,
                signsRepo,
                settings,
                speech,
              ),
              SignLessonStepType.pickSign => _buildPickSignBody(
                context,
                l10n,
                step,
                targetSign,
                signsRepo,
                settings,
                speech,
                listenOnly: false,
              ),
              SignLessonStepType.listenPick => _buildPickSignBody(
                context,
                l10n,
                step,
                targetSign,
                signsRepo,
                settings,
                speech,
                listenOnly: true,
              ),
              SignLessonStepType.officialTf => _buildOfficialTfBody(
                context,
                l10n,
                step,
                targetSign,
                officialQuiz,
                explanations,
                content,
                settings,
                speech,
              ),
            },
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
                key: const Key('sign_lesson_continue_button'),
                onPressed: () => _advanceStep(lesson),
                child: Text(l10n.actionContinue),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildDiscoverBody(
    BuildContext context,
    AppLocalizations l10n,
    SignLesson lesson,
    RoadSign sign,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      key: Key('sign_lesson_discover_${sign.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.space3),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Image.asset(
              sign.assetPath,
              width: 160,
              height: 160,
              fit: BoxFit.contain,
              semanticLabel: sign.nameIt,
              errorBuilder: (_, _, _) =>
                  const Icon(Icons.signpost_outlined, size: 72),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Text(sign.nameIt, style: context.appTypography.italianPrompt),
        const SizedBox(height: AppSpacing.space2),
        AudioControlBar(
          controller: speech,
          italianText: sign.nameIt,
          normalRate: settings.defaultSpeechRate,
          autoPlay: settings.autoPlayAudio,
          autoPlayKey: 'sign_discover:${lesson.id}:${sign.id}',
          playedKeys: _autoPlayedKeys,
        ),
        const SizedBox(height: AppSpacing.space3),
        Text(sign.meaningEn, style: context.appTypography.headline),
        if (sign.meaningNe.trim().isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space1),
          Text(
            sign.meaningNe,
            style: AppTypography.forText(
              context.appTypography.title.copyWith(
                color: colors.onSurfaceVariant,
              ),
              sign.meaningNe,
            ),
            textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
          ),
        ],
        if (sign.officialRef != null && sign.officialRef!.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.space2),
          Text(
            '${l10n.signsOfficialRefLabel}: ${sign.officialRef!}',
            style: context.appTypography.caption,
          ),
        ],
      ],
    );
  }

  Widget _buildPickNameBody(
    BuildContext context,
    AppLocalizations l10n,
    SignLessonStep step,
    RoadSign targetSign,
    SignsRepository signsRepo,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final colors = Theme.of(context).colorScheme;
    final sem = context.semanticColors;
    final answered = _selectedSignOptionId != null;
    final isCorrect = answered && _selectedSignOptionId == targetSign.id;

    return Column(
      key: Key('sign_lesson_pick_name_${targetSign.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.signLessonPickNamePrompt,
          style: context.appTypography.labelLarge.copyWith(
            color: colors.primary,
          ),
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space3),
        Center(
          child: Image.asset(
            targetSign.assetPath,
            width: 140,
            height: 140,
            fit: BoxFit.contain,
            semanticLabel: targetSign.nameIt,
            errorBuilder: (_, _, _) =>
                const Icon(Icons.signpost_outlined, size: 64),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        for (final optId in step.optionSignIds)
          if (signsRepo.getSign(optId) case final optSign?) ...[
            OutlinedButton(
              key: Key('sign_opt_$optId'),
              onPressed: answered
                  ? null
                  : () => _answerSignChoice(step, targetSign, optId),
              style: OutlinedButton.styleFrom(
                alignment: Alignment.centerLeft,
                minimumSize: const Size(
                  double.infinity,
                  AppTouchTargets.minSize,
                ),
                padding: const EdgeInsets.all(AppSpacing.space3),
                backgroundColor: answered && optId == targetSign.id
                    ? sem.correct.fill
                    : answered && _selectedSignOptionId == optId
                    ? sem.incorrect.fill
                    : colors.surfaceContainerLow,
              ),
              child: Text(
                optSign.nameIt,
                style: context.appTypography.bodyLarge,
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
          ],
        if (answered) ...[
          const SizedBox(height: AppSpacing.space2),
          SemanticFeedbackBanner(
            verdict: isCorrect
                ? FeedbackVerdict.correct
                : FeedbackVerdict.incorrect,
            acceptedAnswer:
                '${targetSign.nameIt} — ${targetSign.meaning(settings.supportLocaleCode)}',
          ),
        ],
      ],
    );
  }

  Widget _buildPickSignBody(
    BuildContext context,
    AppLocalizations l10n,
    SignLessonStep step,
    RoadSign targetSign,
    SignsRepository signsRepo,
    AppSettings settings,
    UiSpeechController speech, {
    required bool listenOnly,
  }) {
    final colors = Theme.of(context).colorScheme;
    final sem = context.semanticColors;
    final answered = _selectedSignOptionId != null;
    final isCorrect = answered && _selectedSignOptionId == targetSign.id;

    return Column(
      key: Key(
        listenOnly
            ? 'sign_lesson_listen_pick_${targetSign.id}'
            : 'sign_lesson_pick_sign_${targetSign.id}',
      ),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          listenOnly
              ? l10n.signLessonListenPickPrompt
              : l10n.signLessonPickSignPrompt,
          style: context.appTypography.labelLarge.copyWith(
            color: colors.primary,
          ),
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space2),
        if (!listenOnly) ...[
          Text(targetSign.nameIt, style: context.appTypography.italianPrompt),
          const SizedBox(height: AppSpacing.space2),
        ],
        AudioControlBar(
          controller: speech,
          italianText: targetSign.nameIt,
          normalRate: settings.defaultSpeechRate,
          autoPlay: settings.autoPlayAudio && listenOnly,
          autoPlayKey: 'sign_listen:${step.id}',
          playedKeys: _autoPlayedKeys,
        ),
        const SizedBox(height: AppSpacing.space3),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppSpacing.space2,
          crossAxisSpacing: AppSpacing.space2,
          children: [
            for (final optId in step.optionSignIds)
              if (signsRepo.getSign(optId) case final optSign?)
                Card(
                  key: Key('sign_opt_$optId'),
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadii.cardBorder,
                    side: BorderSide(
                      color: answered && optId == targetSign.id
                          ? sem.correct.border
                          : answered && _selectedSignOptionId == optId
                          ? sem.incorrect.border
                          : colors.outlineVariant,
                      width:
                          answered &&
                              (optId == targetSign.id ||
                                  _selectedSignOptionId == optId)
                          ? 3
                          : 1,
                    ),
                  ),
                  child: InkWell(
                    onTap: answered
                        ? null
                        : () => _answerSignChoice(step, targetSign, optId),
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.space2),
                      child: Image.asset(
                        optSign.assetPath,
                        fit: BoxFit.contain,
                        semanticLabel: optSign.nameIt,
                        errorBuilder: (_, _, _) => Center(
                          child: Text(
                            optSign.nameIt,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
          ],
        ),
        if (answered) ...[
          const SizedBox(height: AppSpacing.space3),
          SemanticFeedbackBanner(
            verdict: isCorrect
                ? FeedbackVerdict.correct
                : FeedbackVerdict.incorrect,
            acceptedAnswer:
                '${targetSign.nameIt} — ${targetSign.meaning(settings.supportLocaleCode)}',
          ),
        ],
      ],
    );
  }

  Widget _buildOfficialTfBody(
    BuildContext context,
    AppLocalizations l10n,
    SignLessonStep step,
    RoadSign linkedSign,
    OfficialQuizRepository officialQuiz,
    OfficialExplanationsRepository? explanations,
    ContentRepository? content,
    AppSettings settings,
    UiSpeechController speech,
  ) {
    final question = step.questionId == null
        ? null
        : officialQuiz.getQuestion(step.questionId!);
    if (question == null) {
      return Text(l10n.dictEmptyResult);
    }
    final colors = Theme.of(context).colorScheme;
    final answered = _selectedTfAnswer != null;
    final isCorrect = answered && _selectedTfAnswer == question.answer;
    final explanation = answered
        ? explanations?.forQuestion(question.id)
        : null;
    final knownWords = answered && content != null
        ? ExamWordHelper.findKnownWords(question.text, content.concepts)
        : const <ContentConcept>[];

    return Column(
      key: Key('sign_lesson_official_tf_${question.id}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.signLessonOfficialTfPrompt,
          style: context.appTypography.labelLarge.copyWith(
            color: colors.primary,
          ),
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space3),
        if (question.figureAssetPath != null) ...[
          OfficialFigureView(
            assetPath: question.figureAssetPath!,
            semanticLabel: linkedSign.nameIt,
            maxHeight: 150,
          ),
          const SizedBox(height: AppSpacing.space3),
        ] else ...[
          Center(
            child: Image.asset(
              linkedSign.assetPath,
              width: 120,
              height: 120,
              fit: BoxFit.contain,
              semanticLabel: linkedSign.nameIt,
            ),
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
                  question.text,
                  style: context.appTypography.italianSentence,
                ),
                const SizedBox(height: AppSpacing.space2),
                AudioControlBar(
                  controller: speech,
                  italianText: question.text,
                  normalRate: settings.defaultSpeechRate,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space3),
        Wrap(
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space3,
          children: [
            NeutralExamChoiceButton(
              key: const Key('sign_lesson_tf_vero'),
              label: l10n.examTrueLabel,
              selected: _selectedTfAnswer == true,
              enabled: !answered,
              onTap: () => _answerOfficialTf(question, true),
            ),
            NeutralExamChoiceButton(
              key: const Key('sign_lesson_tf_falso'),
              label: l10n.examFalseLabel,
              selected: _selectedTfAnswer == false,
              enabled: !answered,
              onTap: () => _answerOfficialTf(question, false),
            ),
          ],
        ),
        if (answered) ...[
          const SizedBox(height: AppSpacing.space3),
          SemanticFeedbackBanner(
            verdict: isCorrect
                ? FeedbackVerdict.correct
                : FeedbackVerdict.incorrect,
            acceptedAnswer: question.answer
                ? l10n.examTrueLabel
                : l10n.examFalseLabel,
            detail: l10n.examCorrectAnswerLabel(
              question.answer ? l10n.examTrueLabel : l10n.examFalseLabel,
            ),
          ),
          const SizedBox(height: AppSpacing.space3),
          OfficialExplanationSection(
            explanation: explanation,
            matchedSign: linkedSign,
            supportLocaleCode: settings.supportLocaleCode,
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
    );
  }
}
