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
import '../exam/exam_word_helper.dart';
import '../exam/official_figure_view.dart';
import '../exam/word_help_row.dart';
import 'lesson_step_helpers.dart';

class _PlayableStep {
  const _PlayableStep({
    required this.cardId,
    this.exercise,
    this.officialQuestion,
    this.roadSign,
    this.signDistractors = const [],
    this.isRepair = false,
    this.queueReason,
  }) : assert(exercise != null || officialQuestion != null || roadSign != null);

  final ContentExercise? exercise;
  final OfficialQuizQuestion? officialQuestion;
  final RoadSign? roadSign;
  final List<RoadSign> signDistractors;
  final String cardId;
  final bool isRepair;
  final QueueReason? queueReason;

  bool get isOfficial => officialQuestion != null;
  bool get isSign => roadSign != null;
}

class _PendingFeedback {
  const _PendingFeedback({
    required this.response,
    required this.gradeResult,
    required this.revealedBeforeRecall,
    required this.userAnswerDisplay,
  });

  final AttemptResponse response;
  final GradeResult gradeResult;
  final bool revealedBeforeRecall;
  final String? userAnswerDisplay;

  bool get isIndependentCorrect =>
      gradeResult.grade == Grade.correct && !revealedBeforeRecall;
}

/// Full-screen Lesson & Review Player supporting all 7 exercise types
/// (`discover`, `choice`, `image_choice`, `listen_choice`, `typed`,
/// `true_false`, `order`), feedback sheet, 3 confidence buttons, Undo, and
/// in-session repair (`docs/ui/DESIGN.md` S4).
class LessonPlayerScreen extends ConsumerStatefulWidget {
  const LessonPlayerScreen({
    super.key,
    this.lessonId,
    this.reviewMode = false,
    this.voluntaryExtraPractice = false,
    this.strugglingPractice = false,
    this.conceptFilterId,
  });

  final String? lessonId;
  final bool reviewMode;
  final bool voluntaryExtraPractice;
  final bool strugglingPractice;
  final String? conceptFilterId;

  @override
  ConsumerState<LessonPlayerScreen> createState() => _LessonPlayerScreenState();
}

class _LessonPlayerScreenState extends ConsumerState<LessonPlayerScreen> {
  static const _uuid = Uuid();
  static const _accentChars = ['à', 'è', 'é', 'ì', 'ò', 'ù', "'"];

  final _typedController = TextEditingController();
  final Set<String> _autoPlayedCardKeys = {};

  bool _initialized = false;
  late String _sessionId;
  List<_PlayableStep> _steps = const [];
  int _currentIndex = 0;
  String _currentAttemptId = '';
  bool _canUndo = false;
  bool _completed = false;
  int _completedSteps = 0;
  int _independentCorrectCount = 0;

  // Per-step interaction state
  String? _selectedOptionId;
  bool? _selectedTrueFalse;
  List<String> _availableTokens = const [];
  List<String> _placedTokens = const [];
  _PendingFeedback? _pendingFeedback;

  @override
  void dispose() {
    _typedController.dispose();
    super.dispose();
  }

  Future<void> _initSession(ContentRepository content) async {
    if (_initialized) return;
    _initialized = true;

    final store = ref.read(learnerStoreProvider);
    final service = ref.read(learningServiceProvider);
    final clock = ref.read(clockProvider);
    final settings = ref.read(appSettingsProvider).value ?? const AppSettings();

    final sortedLessons = content.lessons.toList()
      ..sort((a, b) {
        final byOrder = a.order.compareTo(b.order);
        return byOrder != 0 ? byOrder : a.id.compareTo(b.id);
      });

    if (widget.reviewMode) {
      _sessionId = 'review:${_uuid.v4()}';
      final dueCards = await store.dueCards(clock.nowUtc());
      final allSteps = [
        for (final lesson in sortedLessons)
          for (final step in lesson.steps)
            if (step.type != 'discover') step,
      ];
      final stepByCardId = <String, ContentExercise>{
        for (final step in allSteps)
          LearnerProgressQueries.cardKeyForExercise(step).id: step,
      };
      final stepByConceptId = <String, ContentExercise>{
        for (final step in allSteps) step.conceptId: step,
      };
      final conceptToTopic = <String, String>{};
      for (final lesson in sortedLessons) {
        final topic = lesson.topicId ?? lesson.id;
        for (final cid in lesson.conceptIds) {
          conceptToTopic.putIfAbsent(cid, () => topic);
        }
        for (final step in lesson.steps) {
          conceptToTopic.putIfAbsent(step.conceptId, () => topic);
        }
      }

      List<_PlayableStep> built = [];
      if (widget.strugglingPractice) {
        final eventsByCard = <String, List<ReviewEvent>>{};
        final knownIds = <String>{
          for (final step in allSteps)
            LearnerProgressQueries.cardKeyForExercise(step).id,
        };
        for (final cardId in knownIds) {
          final events = await store.eventsForCard(cardId);
          if (events.isNotEmpty) eventsByCard[cardId] = events;
        }
        final vocabIds = strugglingCardIds(eventsByCard);
        for (final cardId in vocabIds) {
          final conceptId = cardId.split('|').first;
          final ex = stepByCardId[cardId] ?? stepByConceptId[conceptId];
          if (ex != null) {
            built.add(
              _PlayableStep(
                exercise: ex,
                cardId: cardId,
                queueReason: QueueReason.misconception,
              ),
            );
          }
        }
        // Also include any struggling official Ministry quiz questions.
        final snapshot = ref.read(learnerProgressProvider).value;
        final strugglingOfficialIds = (snapshot?.strugglingCards ?? const [])
            .map(OfficialQuizRepository.questionIdFromCardId)
            .whereType<int>()
            .toList();
        if (strugglingOfficialIds.isNotEmpty) {
          final officialQuiz = await ref.read(
            officialQuizRepositoryProvider.future,
          );
          for (final qid in strugglingOfficialIds) {
            final q = officialQuiz.getQuestion(qid);
            if (q != null) {
              built.add(
                _PlayableStep(
                  officialQuestion: q,
                  cardId: q.cardId,
                  queueReason: QueueReason.misconception,
                ),
              );
            }
          }
        }
      } else if (widget.voluntaryExtraPractice) {
        final List<ContentExercise> filtered;
        if (widget.conceptFilterId != null) {
          filtered = allSteps
              .where((s) => s.conceptId == widget.conceptFilterId)
              .toList();
        } else {
          final perLesson = [
            for (final lesson in sortedLessons)
              lesson.steps.where((s) => s.type != 'discover').toList(),
          ];
          final sampled = <ContentExercise>[];
          for (var idx = 0; sampled.length < 8; idx++) {
            var addedAny = false;
            for (final steps in perLesson) {
              if (idx < steps.length) {
                sampled.add(steps[idx]);
                addedAny = true;
                if (sampled.length >= 8) break;
              }
            }
            if (!addedAny) break;
          }
          filtered = sampled;
        }
        built = [
          for (final s in filtered)
            _PlayableStep(
              exercise: s,
              cardId: LearnerProgressQueries.cardKeyForExercise(s).id,
            ),
        ];
      } else {
        final dueCandidates = <DueCandidate>[];
        for (final c in dueCards) {
          final conceptId = c.cardId.split('|').first;
          final events = await store.eventsForCard(c.cardId);
          dueCandidates.add(
            DueCandidate(
              state: c,
              conceptId: conceptId,
              topicId: conceptToTopic[conceptId] ?? 'general',
              unresolvedHighConfidenceError: _hasUnresolvedHighConfidenceError(
                events,
              ),
            ),
          );
        }
        final queueItems = buildQueue(
          QueueRequest(
            nowUtc: clock.nowUtc(),
            due: dueCandidates,
            fresh: const [],
            size: dueCandidates.length.clamp(20, 200),
            allowNewDespiteBacklog: settings.allowNewDespiteBacklog,
          ),
          service.scheduler,
        );
        final signsRepo = ref.read(signsRepositoryProvider).value;
        for (final item in queueItems) {
          final signId = SignsRepository.signIdFromCardId(item.cardId);
          if (signId != null && signsRepo != null) {
            final sign = signsRepo.getSign(signId);
            if (sign != null) {
              final distractors = signsRepo.signs
                  .where((s) => s.id != sign.id)
                  .take(3)
                  .toList();
              built.add(
                _PlayableStep(
                  roadSign: sign,
                  signDistractors: distractors,
                  cardId: item.cardId,
                  queueReason: item.reason,
                ),
              );
              continue;
            }
          }
          final ex =
              stepByCardId[item.cardId] ?? stepByConceptId[item.conceptId];
          if (ex != null) {
            built.add(
              _PlayableStep(
                exercise: ex,
                cardId: item.cardId,
                queueReason: item.reason,
              ),
            );
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _steps = built;
        _currentIndex = 0;
        _completed = built.isEmpty;
        _prepareStepState();
      });
      return;
    }

    // Guided lesson mode
    final lesson =
        (widget.lessonId != null
            ? content.getLesson(widget.lessonId!)
            : null) ??
        sortedLessons.first;
    final canonicalSessionId = LearnerProgressQueries.sessionIdForLesson(
      lesson.id,
    );
    final existing = await store.session(canonicalSessionId);
    final existingCursor = existing?.cursor ?? 0;
    final isReplay = existingCursor >= lesson.steps.length;

    _sessionId = isReplay
        ? '$canonicalSessionId:${_uuid.v4()}'
        : canonicalSessionId;
    final startIndex = isReplay
        ? 0
        : existingCursor.clamp(0, lesson.steps.length);

    if (!mounted) return;
    setState(() {
      _steps = [
        for (final step in lesson.steps)
          _PlayableStep(
            exercise: step,
            cardId: LearnerProgressQueries.cardKeyForExercise(step).id,
          ),
      ];
      _currentIndex = startIndex;
      _completed = startIndex >= _steps.length;
      _prepareStepState();
    });
  }

  static bool _hasUnresolvedHighConfidenceError(List<ReviewEvent> events) {
    if (events.isEmpty) return false;
    final undoneIds = {
      for (final e in events)
        if (e.kind == EventKind.undo && e.compensatesEventId != null)
          e.compensatesEventId!,
    };
    var unresolved = false;
    for (final e in events) {
      if (e.kind != EventKind.scored || undoneIds.contains(e.eventId)) continue;
      if (e.independentCorrect) {
        unresolved = false;
      } else if (e.highConfidenceError) {
        unresolved = true;
      }
    }
    return unresolved;
  }

  Widget? _buildQueueReasonChip(AppLocalizations l10n, QueueReason? reason) {
    return switch (reason) {
      QueueReason.misconception => Chip(
        key: const Key('review_reason_chip'),
        avatar: const Icon(Icons.priority_high_rounded, size: 16),
        label: Text(l10n.reviewReasonMisconception),
      ),
      QueueReason.learningStep => Chip(
        key: const Key('review_reason_chip'),
        avatar: const Icon(Icons.school_outlined, size: 16),
        label: Text(l10n.reviewReasonLearning),
      ),
      QueueReason.review => Chip(
        key: const Key('review_reason_chip'),
        avatar: const Icon(Icons.schedule_rounded, size: 16),
        label: Text(l10n.reviewReasonScheduled),
      ),
      _ => null,
    };
  }

  void _prepareStepState() {
    _currentAttemptId = _uuid.v4();
    _selectedOptionId = null;
    _selectedTrueFalse = null;
    _typedController.clear();
    _pendingFeedback = null;
    if (_currentIndex < _steps.length) {
      final ex = _steps[_currentIndex].exercise;
      if (ex != null && ex.type == 'order') {
        _availableTokens = LessonStepHelpers.shuffledTokens(ex);
        _placedTokens = [];
      } else {
        _availableTokens = const [];
        _placedTokens = const [];
      }
    }
  }

  Future<void> _submitDiscovery(ContentRepository content) async {
    final playable = _steps[_currentIndex];
    await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _currentAttemptId,
            sessionId: _sessionId,
            cardId: playable.cardId,
            mode: AttemptMode.discovery,
            response: const NoResponse(),
            contentVersion: content.version,
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    setState(() {
      _canUndo = true;
      _completedSteps++;
      _advanceToNext();
    });
  }

  void _evaluateCurrentStep({bool revealAnswer = false}) {
    final playable = _steps[_currentIndex];
    if (playable.isOfficial) {
      final q = playable.officialQuestion!;
      final response = TrueFalseResponse(
        expected: q.answer,
        answer: revealAnswer ? null : _selectedTrueFalse,
      );
      final gradeResult = response.grade();
      final userDisplay = revealAnswer || _selectedTrueFalse == null
          ? null
          : (_selectedTrueFalse! ? 'Vero' : 'Falso');
      setState(() {
        _pendingFeedback = _PendingFeedback(
          response: response,
          gradeResult: gradeResult,
          revealedBeforeRecall: revealAnswer,
          userAnswerDisplay: userDisplay,
        );
      });
      return;
    }
    if (playable.isSign) {
      final sign = playable.roadSign!;
      final options = [sign, ...playable.signDistractors];
      final AttemptResponse response;
      String? userDisplay;
      if (options.length >= 2) {
        final key = ChoiceKey(
          optionIds: {for (final s in options) s.id},
          correctOptionId: sign.id,
        );
        response = ChoiceResponse(key, revealAnswer ? null : _selectedOptionId);
        if (!revealAnswer && _selectedOptionId != null) {
          final chosen = options.firstWhere(
            (s) => s.id == _selectedOptionId,
            orElse: () => sign,
          );
          userDisplay = chosen.nameIt;
        }
      } else {
        response = SelfReportResponse(recalled: !revealAnswer);
      }
      setState(() {
        _pendingFeedback = _PendingFeedback(
          response: response,
          gradeResult: response.grade(),
          revealedBeforeRecall: revealAnswer,
          userAnswerDisplay: userDisplay,
        );
      });
      return;
    }
    final ex = playable.exercise!;
    final response = revealAnswer
        ? LessonStepHelpers.buildResponse(ex)
        : LessonStepHelpers.buildResponse(
            ex,
            selectedOptionId: _selectedOptionId,
            typedText: _typedController.text,
            trueFalseChoice: _selectedTrueFalse,
            orderedTokens: _placedTokens,
          );
    final gradeResult = response.grade();
    String? userDisplay;
    if (!revealAnswer) {
      switch (ex.type) {
        case 'typed':
          userDisplay = _typedController.text.trim();
        case 'true_false':
          userDisplay = _selectedTrueFalse == null
              ? null
              : (_selectedTrueFalse! ? 'Vero' : 'Falso');
        case 'order':
          userDisplay = _placedTokens.join(' ');
        case 'choice' || 'listen_choice':
          if (_selectedOptionId != null) {
            final opt = ex.options.firstWhere(
              (o) => o['id'] == _selectedOptionId,
              orElse: () => const {},
            );
            final t = LessonStepHelpers.optionText(opt);
            userDisplay = ex.type == 'listen_choice' ? (t.it ?? t.en) : t.en;
          }
      }
    }
    setState(() {
      _pendingFeedback = _PendingFeedback(
        response: response,
        gradeResult: gradeResult,
        revealedBeforeRecall: revealAnswer,
        userAnswerDisplay: userDisplay,
      );
    });
  }

  Future<void> _commitAndAdvance(
    ContentRepository content, {
    Confidence? confidence,
  }) async {
    final pending = _pendingFeedback;
    if (pending == null) return;
    final playable = _steps[_currentIndex];
    final result = await ref
        .read(learningServiceProvider)
        .recordAttempt(
          AttemptCommand(
            attemptId: _currentAttemptId,
            sessionId: _sessionId,
            cardId: playable.cardId,
            mode: AttemptMode.retrieval,
            response: pending.response,
            contentVersion: content.version,
            revealedBeforeRecall: pending.revealedBeforeRecall,
            confidence: confidence,
            voluntaryExtraPractice:
                widget.voluntaryExtraPractice || playable.isRepair,
          ),
        );
    ref.read(progressRevisionProvider.notifier).bump();

    if (!mounted) return;
    setState(() {
      _canUndo = true;
      _completedSteps++;
      if (result.event.independentCorrect) {
        _independentCorrectCount++;
      } else if (!playable.isRepair &&
          (!widget.reviewMode || widget.strugglingPractice)) {
        // Re-insert a repair copy after 3 intervening steps using learning's
        // insertRepair semantics.
        final queueProxy = [
          for (var i = 0; i < _steps.length; i++)
            QueueItem(
              _steps[i].cardId,
              _steps[i].exercise?.conceptId ?? _steps[i].cardId,
              QueueReason.review,
            ),
        ];
        final repaired = insertRepair(
          queueProxy,
          _currentIndex,
          QueueItem(
            playable.cardId,
            playable.exercise?.conceptId ?? playable.cardId,
            QueueReason.learningStep,
          ),
          gap: 3,
        );
        final insertAt = repaired.length > _steps.length
            ? (_currentIndex + 4).clamp(0, _steps.length)
            : _steps.length;
        _steps = [
          ..._steps.take(insertAt),
          _PlayableStep(
            exercise: playable.exercise,
            officialQuestion: playable.officialQuestion,
            roadSign: playable.roadSign,
            signDistractors: playable.signDistractors,
            cardId: playable.cardId,
            isRepair: true,
          ),
          ..._steps.skip(insertAt),
        ];
      }
      _advanceToNext();
    });
  }

  void _advanceToNext() {
    if (_currentIndex + 1 >= _steps.length) {
      _completed = true;
      _pendingFeedback = null;
    } else {
      _currentIndex++;
      _prepareStepState();
    }
  }

  Future<void> _handleUndo() async {
    final l10n = AppLocalizations.of(context);
    final res = await ref.read(learningServiceProvider).undoLast(_sessionId);
    ref.read(progressRevisionProvider.notifier).bump();
    if (!mounted) return;
    if (res.undone) {
      setState(() {
        _canUndo = false;
        _completed = false;
        _currentIndex = (_currentIndex - 1).clamp(0, _steps.length - 1);
        _completedSteps = (_completedSteps - 1).clamp(0, 1 << 20);
        _prepareStepState();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.lessonUndoneNotice)));
    } else {
      setState(() => _canUndo = false);
      if (res.reason != null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(res.reason!)));
      }
    }
  }

  Future<void> _confirmExit() async {
    if (_completed) {
      if (mounted) context.pop();
      return;
    }
    final l10n = AppLocalizations.of(context);
    final leave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.lessonLeaveTitle),
        content: Text(l10n.lessonLeaveBody),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.lessonKeepStudying),
          ),
          OutlinedButton(
            key: const Key('lesson_confirm_exit_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.lessonSaveAndExit),
          ),
        ],
      ),
    );
    if (leave == true && mounted) {
      context.pop();
    }
  }

  void _insertAccent(String char) {
    final sel = _typedController.selection;
    final text = _typedController.text;
    final start = sel.isValid ? sel.start : text.length;
    final end = sel.isValid ? sel.end : text.length;
    final next = text.replaceRange(start, end, char);
    _typedController.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: start + char.length),
    );
    setState(() {});
  }

  bool _canCheckPlayable(_PlayableStep playable) {
    if (playable.isOfficial) return _selectedTrueFalse != null;
    if (playable.isSign) {
      return playable.signDistractors.isEmpty || _selectedOptionId != null;
    }
    final ex = playable.exercise!;
    return switch (ex.type) {
      'choice' ||
      'image_choice' ||
      'listen_choice' => _selectedOptionId != null,
      'typed' => _typedController.text.trim().isNotEmpty,
      'true_false' => _selectedTrueFalse != null,
      'order' => _placedTokens.isNotEmpty,
      _ => true,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final contentAsync = ref.watch(contentRepositoryProvider);
    final speech = ref.watch(uiSpeechControllerProvider);
    final settings =
        ref.watch(appSettingsProvider).value ?? const AppSettings();

    return contentAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: Center(child: Text(l10n.appTitle)),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: Text(l10n.appTitle)),
        body: Center(child: Text('$err')),
      ),
      data: (content) {
        if (!_initialized) {
          WidgetsBinding.instance.addPostFrameCallback(
            (_) => _initSession(content),
          );
          return Scaffold(
            appBar: AppBar(title: Text(l10n.appTitle)),
            body: Center(child: Text(l10n.appTitle)),
          );
        }

        if (_completed || _steps.isEmpty) {
          return _buildRecap(context, l10n);
        }

        final playable = _steps[_currentIndex];
        final ex = playable.exercise;
        final concept = ex == null ? null : content.getConcept(ex.conceptId);
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(
            leading: IconButton(
              key: const Key('lesson_exit_button'),
              tooltip: l10n.lessonSaveAndExit,
              onPressed: _confirmExit,
              icon: const Icon(Icons.close_rounded),
            ),
            title: Semantics(
              label: l10n.homeLessonProgress(_currentIndex + 1, _steps.length),
              child: Text(
                '${_currentIndex + 1} / ${_steps.length}',
                style: AppTypography.tabular(context.appTypography.labelLarge),
              ),
            ),
            actions: [
              IconButton(
                key: const Key('lesson_undo_button'),
                tooltip: l10n.actionUndo,
                onPressed: _canUndo ? _handleUndo : null,
                icon: const Icon(Icons.undo_rounded),
              ),
            ],
          ),
          body: SafeArea(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppBreakpoints.maxFocusedContentWidth,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final textScale =
                        MediaQuery.textScalerOf(context).scale(16) / 16;
                    final maxSheetHeight =
                        constraints.maxHeight *
                        (textScale >= 1.5 ? 0.78 : 0.72);
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        LinearProgressIndicator(
                          value: (_currentIndex + 1) / _steps.length,
                          minHeight: 5,
                          backgroundColor: colors.surfaceContainerHigh,
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(AppSpacing.space4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Wrap(
                                  spacing: AppSpacing.space2,
                                  runSpacing: AppSpacing.space1,
                                  children: [
                                    if (content.isDraft) const DraftBadge(),
                                    if (playable.isRepair)
                                      Chip(
                                        avatar: const Icon(
                                          Icons.replay_rounded,
                                          size: 16,
                                        ),
                                        label: Text(l10n.lessonRepairBadge),
                                      ),
                                    ?_buildQueueReasonChip(
                                      l10n,
                                      playable.queueReason,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: AppSpacing.space3),
                                if (playable.isOfficial)
                                  _buildOfficialQuestionBody(
                                    context,
                                    l10n,
                                    playable.officialQuestion!,
                                    speech,
                                  )
                                else if (playable.isSign)
                                  _buildSignReviewBody(
                                    context,
                                    l10n,
                                    playable,
                                    settings,
                                  )
                                else
                                  _buildExerciseBody(
                                    context,
                                    l10n,
                                    ex!,
                                    concept!,
                                    content,
                                    speech,
                                    settings,
                                  ),
                              ],
                            ),
                          ),
                        ),
                        if (_pendingFeedback != null)
                          _buildDockedFeedbackSheet(
                            context,
                            l10n,
                            playable,
                            concept,
                            content,
                            speech,
                            settings,
                            _pendingFeedback!,
                            maxHeight: maxSheetHeight,
                          )
                        else
                          _buildBottomActionBar(
                            context,
                            l10n,
                            playable,
                            content,
                            speech,
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSignReviewBody(
    BuildContext context,
    AppLocalizations l10n,
    _PlayableStep playable,
    AppSettings settings,
  ) {
    final sign = playable.roadSign!;
    final locked = _pendingFeedback != null;
    final options = [sign, ...playable.signDistractors]
      ..sort((a, b) => a.id.compareTo(b.id));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.signsReviewPrompt,
          style: context.appTypography.title,
          textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
        ),
        const SizedBox(height: AppSpacing.space3),
        OfficialFigureView(
          assetPath: sign.assetPath,
          semanticLabel: l10n.signsScreenTitle,
          maxHeight: 190,
        ),
        const SizedBox(height: AppSpacing.space4),
        if (options.length >= 2)
          for (var i = 0; i < options.length; i++) ...[
            _ChoiceOptionTile(
              key: Key('option_${options[i].id}'),
              letter: String.fromCharCode(65 + i),
              content: LocalizedString(
                en: '${options[i].nameIt} — ${options[i].meaningEn}',
                ne: options[i].meaningNe.isEmpty
                    ? null
                    : '${options[i].nameIt} — ${options[i].meaningNe}',
              ),
              selected: _selectedOptionId == options[i].id,
              enabled: !locked,
              onTap: () => setState(() => _selectedOptionId = options[i].id),
            ),
            const SizedBox(height: AppSpacing.space2),
          ]
        else
          Card(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space3),
              child: Text(
                sign.meaning(settings.supportLocaleCode),
                style: context.appTypography.bodyLarge,
                textHeightBehavior: AppTypography.devanagariTextHeightBehavior,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildOfficialQuestionBody(
    BuildContext context,
    AppLocalizations l10n,
    OfficialQuizQuestion question,
    UiSpeechController speech,
  ) {
    final locked = _pendingFeedback != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (question.figureAssetPath != null) ...[
          OfficialFigureView(
            assetPath: question.figureAssetPath!,
            semanticLabel: 'Quiz #${question.id}',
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
                const SizedBox(height: AppSpacing.space3),
                AudioControlBar(controller: speech, italianText: question.text),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.space4),
        Wrap(
          spacing: AppSpacing.space3,
          runSpacing: AppSpacing.space3,
          children: [
            _TrueFalseButton(
              key: const Key('lesson_tf_true'),
              label: l10n.examTrueLabel,
              icon: Icons.check_circle_outline_rounded,
              selected: _selectedTrueFalse == true,
              enabled: !locked,
              onTap: () => setState(() => _selectedTrueFalse = true),
            ),
            _TrueFalseButton(
              key: const Key('lesson_tf_false'),
              label: l10n.examFalseLabel,
              icon: Icons.cancel_outlined,
              selected: _selectedTrueFalse == false,
              enabled: !locked,
              onTap: () => setState(() => _selectedTrueFalse = false),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildExerciseBody(
    BuildContext context,
    AppLocalizations l10n,
    ContentExercise ex,
    ContentConcept concept,
    ContentRepository content,
    UiSpeechController speech,
    AppSettings settings,
  ) {
    final conceptImage = concept.imageId == null
        ? null
        : content.getImage(concept.imageId!);
    final locked = _pendingFeedback != null;

    switch (ex.type) {
      case 'discover':
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ConceptMediaFrame(
              italianTerm: concept.displayIt,
              imageAssetPath: conceptImage?.assetPath,
              altText: conceptImage == null
                  ? null
                  : LocalizedString(
                      en: conceptImage.altText('en').text,
                      ne: conceptImage.altText('ne').usedEnglishFallback
                          ? null
                          : conceptImage.altText('ne').text,
                    ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Text(concept.displayIt, style: context.appTypography.italianPrompt),
            const SizedBox(height: AppSpacing.space2),
            AudioControlBar(
              controller: speech,
              italianText: concept.displayIt,
              normalRate: settings.defaultSpeechRate,
              autoPlay: settings.autoPlayAudio,
              autoPlayKey: 'discover:${concept.id}',
              playedKeys: _autoPlayedCardKeys,
            ),
            const SizedBox(height: AppSpacing.space3),
            LocalizedFallbackText(
              content: LocalizedString(
                en: concept.meaning('en').text,
                ne: concept.meaning('ne').usedEnglishFallback
                    ? null
                    : concept.meaning('ne').text,
              ),
              style: context.appTypography.headline,
            ),
            if (concept.pluralIt != null) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                'Plural: ${concept.pluralIt}',
                style: context.appTypography.bodyMedium,
              ),
            ],
            const SizedBox(height: AppSpacing.space3),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space3),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      concept.definitionIt,
                      style: context.appTypography.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.space2),
                    Text(
                      concept.exampleIt,
                      style: context.appTypography.italianSentence,
                    ),
                    if (concept.exampleEn != null) ...[
                      const SizedBox(height: AppSpacing.space1),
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
        );

      case 'choice':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final promptIt = ex.prompt['it'] as String? ?? concept.displayIt;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.title,
              ),
            if (conceptImage != null) ...[
              const SizedBox(height: AppSpacing.space2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 156),
                child: ConceptMediaFrame(
                  key: Key('lesson_concept_image_${concept.id}'),
                  italianTerm: concept.displayIt,
                  imageAssetPath: conceptImage.assetPath,
                  fit: BoxFit.contain,
                  altText: LocalizedString(
                    en: conceptImage.altText('en').text,
                    ne: conceptImage.altText('ne').usedEnglishFallback
                        ? null
                        : conceptImage.altText('ne').text,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.space2),
            Text(promptIt, style: context.appTypography.italianPrompt),
            const SizedBox(height: AppSpacing.space2),
            AudioControlBar(controller: speech, italianText: promptIt),
            const SizedBox(height: AppSpacing.space4),
            for (var i = 0; i < ex.options.length; i++) ...[
              _ChoiceOptionTile(
                key: Key('option_${ex.options[i]['id']}'),
                letter: String.fromCharCode(65 + i),
                content: LessonStepHelpers.optionText(ex.options[i]),
                selected: _selectedOptionId == ex.options[i]['id'],
                enabled: !locked,
                onTap: () => setState(
                  () => _selectedOptionId = ex.options[i]['id'] as String,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
        );

      case 'image_choice':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final promptIt = ex.prompt['it'] as String? ?? concept.displayIt;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.title,
              ),
            const SizedBox(height: AppSpacing.space2),
            Text(promptIt, style: context.appTypography.italianPrompt),
            const SizedBox(height: AppSpacing.space2),
            AudioControlBar(controller: speech, italianText: promptIt),
            const SizedBox(height: AppSpacing.space4),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth < 300 ? 1 : 2;
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: ex.options.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: AppSpacing.space3,
                    mainAxisSpacing: AppSpacing.space3,
                    childAspectRatio: 1.25,
                  ),
                  itemBuilder: (context, i) {
                    final opt = ex.options[i];
                    final optId = opt['id'] as String;
                    final imgId = opt['image'] as String?;
                    final img = imgId == null ? null : content.getImage(imgId);
                    final selected = _selectedOptionId == optId;
                    return _ImageOptionCard(
                      key: Key('option_$optId'),
                      letter: String.fromCharCode(65 + i),
                      image: img,
                      selected: selected,
                      enabled: !locked,
                      onTap: () => setState(() => _selectedOptionId = optId),
                    );
                  },
                );
              },
            ),
          ],
        );

      case 'listen_choice':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final audioText =
            ex.prompt['audio_text_it'] as String? ?? concept.displayIt;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.title,
              ),
            const SizedBox(height: AppSpacing.space3),
            AudioControlBar(controller: speech, italianText: audioText),
            const SizedBox(height: AppSpacing.space4),
            for (var i = 0; i < ex.options.length; i++) ...[
              _ChoiceOptionTile(
                key: Key('option_${ex.options[i]['id']}'),
                letter: String.fromCharCode(65 + i),
                content: LessonStepHelpers.optionText(ex.options[i]),
                forceItalian: true,
                selected: _selectedOptionId == ex.options[i]['id'],
                enabled: !locked,
                onTap: () => setState(
                  () => _selectedOptionId = ex.options[i]['id'] as String,
                ),
              ),
              const SizedBox(height: AppSpacing.space2),
            ],
          ],
        );

      case 'typed':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final forgiveArticles = ex.policy['forgive_articles'] == true;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.headline,
              ),
            if (conceptImage != null) ...[
              const SizedBox(height: AppSpacing.space2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 156),
                child: ConceptMediaFrame(
                  key: Key('lesson_concept_image_${concept.id}'),
                  italianTerm: concept.displayIt,
                  imageAssetPath: conceptImage.assetPath,
                  fit: BoxFit.contain,
                  altText: LocalizedString(
                    en: conceptImage.altText('en').text,
                    ne: conceptImage.altText('ne').usedEnglishFallback
                        ? null
                        : conceptImage.altText('ne').text,
                  ),
                ),
              ),
            ],
            if (forgiveArticles) ...[
              const SizedBox(height: AppSpacing.space2),
              Text(
                l10n.lessonArticleOptionalHint,
                style: context.appTypography.caption,
              ),
            ],
            const SizedBox(height: AppSpacing.space4),
            TextField(
              key: const Key('lesson_typed_input'),
              controller: _typedController,
              enabled: !locked,
              autocorrect: false,
              enableSuggestions: false,
              textInputAction: TextInputAction.done,
              decoration: InputDecoration(labelText: l10n.lessonTypeHint),
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) {
                if (!locked && _canCheckPlayable(_steps[_currentIndex])) {
                  _evaluateCurrentStep();
                }
              },
            ),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space1,
              runSpacing: AppSpacing.space1,
              children: [
                for (final ch in _accentChars)
                  OutlinedButton(
                    key: Key('accent_$ch'),
                    onPressed: locked ? null : () => _insertAccent(ch),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(
                        AppTouchTargets.minSize,
                        AppTouchTargets.minSize,
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    child: Text(ch),
                  ),
              ],
            ),
          ],
        );

      case 'true_false':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final statement = ex.prompt['it'] as String? ?? '';
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.title,
              ),
            const SizedBox(height: AppSpacing.space3),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.space4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      statement,
                      style: context.appTypography.italianSentence,
                    ),
                    const SizedBox(height: AppSpacing.space3),
                    AudioControlBar(controller: speech, italianText: statement),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.space4),
            Wrap(
              spacing: AppSpacing.space3,
              runSpacing: AppSpacing.space3,
              children: [
                _TrueFalseButton(
                  key: const Key('lesson_tf_true'),
                  label: l10n.examTrueLabel,
                  icon: Icons.check_circle_outline_rounded,
                  selected: _selectedTrueFalse == true,
                  enabled: !locked,
                  onTap: () => setState(() => _selectedTrueFalse = true),
                ),
                _TrueFalseButton(
                  key: const Key('lesson_tf_false'),
                  label: l10n.examFalseLabel,
                  icon: Icons.cancel_outlined,
                  selected: _selectedTrueFalse == false,
                  enabled: !locked,
                  onTap: () => setState(() => _selectedTrueFalse = false),
                ),
              ],
            ),
          ],
        );

      case 'order':
        final instruction = LessonStepHelpers.promptInstruction(ex);
        final colors = Theme.of(context).colorScheme;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (instruction != null)
              LocalizedFallbackText(
                content: instruction,
                style: context.appTypography.title,
              ),
            const SizedBox(height: AppSpacing.space3),
            Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 72),
              padding: const EdgeInsets.all(AppSpacing.space3),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppRadii.cardBorder,
                border: Border.all(color: colors.outline),
              ),
              child: Wrap(
                spacing: AppSpacing.space2,
                runSpacing: AppSpacing.space2,
                children: [
                  for (var i = 0; i < _placedTokens.length; i++)
                    ActionChip(
                      key: Key('placed_token_$i'),
                      label: Text(_placedTokens[i]),
                      onPressed: locked
                          ? null
                          : () => setState(() {
                              final removed = _placedTokens.removeAt(i);
                              _availableTokens = [..._availableTokens, removed];
                            }),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.space2),
            if (_placedTokens.isNotEmpty && !locked)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => setState(() {
                    _availableTokens = LessonStepHelpers.shuffledTokens(ex);
                    _placedTokens = [];
                  }),
                  child: Text(l10n.lessonOrderClear),
                ),
              ),
            const SizedBox(height: AppSpacing.space2),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: AppSpacing.space2,
              children: [
                for (var i = 0; i < _availableTokens.length; i++)
                  OutlinedButton(
                    key: Key('bank_token_${_availableTokens[i]}'),
                    onPressed: locked
                        ? null
                        : () => setState(() {
                            final token = _availableTokens[i];
                            _availableTokens = [
                              ..._availableTokens.take(i),
                              ..._availableTokens.skip(i + 1),
                            ];
                            _placedTokens = [..._placedTokens, token];
                          }),
                    child: Text(_availableTokens[i]),
                  ),
              ],
            ),
          ],
        );

      default:
        return Text(concept.displayIt);
    }
  }

  Widget _buildDockedFeedbackSheet(
    BuildContext context,
    AppLocalizations l10n,
    _PlayableStep playable,
    ContentConcept? concept,
    ContentRepository content,
    UiSpeechController speech,
    AppSettings settings,
    _PendingFeedback pending, {
    required double maxHeight,
  }) {
    final colors = Theme.of(context).colorScheme;
    final ex = playable.exercise;
    final official = playable.officialQuestion;
    final roadSign = playable.roadSign;
    final verdict = pending.revealedBeforeRecall
        ? FeedbackVerdict.skipped
        : pending.gradeResult.grade == Grade.correct
        ? (pending.gradeResult.errors.isNotEmpty
              ? FeedbackVerdict.correctWithWarning
              : FeedbackVerdict.correct)
        : FeedbackVerdict.incorrect;
    final acceptedDisplay = official != null
        ? (official.answer ? 'Vero' : 'Falso')
        : roadSign != null
        ? '${roadSign.nameIt} — ${roadSign.meaning(settings.supportLocaleCode)}'
        : LessonStepHelpers.acceptedAnswerDisplay(
            ex!,
            content,
            settings.supportLocaleCode,
          );
    final feedbackStr = ex == null
        ? null
        : LessonStepHelpers.feedbackString(ex);
    final wordHelpMatches = official == null
        ? const <ContentConcept>[]
        : ExamWordHelper.findKnownWords(official.text, content.concepts);

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: maxHeight),
      child: Material(
        color: colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.sheetTopBorder,
          side: BorderSide(color: colors.outlineVariant),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space4,
                  AppSpacing.space4,
                  AppSpacing.space2,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SemanticFeedbackBanner(
                      verdict: verdict,
                      wrongInput: verdict == FeedbackVerdict.incorrect
                          ? pending.userAnswerDisplay
                          : null,
                      acceptedAnswer: acceptedDisplay,
                    ),
                    if (pending.gradeResult.errors.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space2),
                      Wrap(
                        spacing: AppSpacing.space2,
                        runSpacing: AppSpacing.space1,
                        children: [
                          for (final err in pending.gradeResult.errors)
                            Chip(
                              label: Text(
                                LessonStepHelpers.errorCategoryLabel(err),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (feedbackStr != null) ...[
                      const SizedBox(height: AppSpacing.space3),
                      LocalizedFallbackText(
                        content: feedbackStr,
                        style: context.appTypography.bodyLarge,
                      ),
                    ],
                    if (wordHelpMatches.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.space3),
                      WordHelpRow(
                        words: wordHelpMatches,
                        supportLocaleCode: settings.supportLocaleCode,
                        speech: speech,
                      ),
                    ],
                    if (concept != null) ...[
                      const SizedBox(height: AppSpacing.space3),
                      AudioControlBar(
                        controller: speech,
                        italianText: concept.displayIt,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.space3),
                    ConfidenceRatingBar(
                      showSchedulerOverrideNotice:
                          !pending.isIndependentCorrect,
                      onSelect: (confidence) =>
                          _commitAndAdvance(content, confidence: confidence),
                    ),
                    const SizedBox(height: AppSpacing.space1),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () async {
                          await ref
                              .read(appSettingsProvider.notifier)
                              .addIssueReport({
                                'exercise_id':
                                    ex?.id ?? 'quiz_ab_${official?.id}',
                                'concept_id': ex?.conceptId ?? playable.cardId,
                                'at_utc': ref
                                    .read(clockProvider)
                                    .nowUtc()
                                    .toIso8601String(),
                              });
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(l10n.lessonReportSaved)),
                            );
                          }
                        },
                        child: Text(l10n.lessonReportIssue),
                      ),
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
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.space4,
                  AppSpacing.space2,
                  AppSpacing.space4,
                  AppSpacing.space3,
                ),
                child: FilledButton(
                  key: const Key('feedback_continue_button'),
                  onPressed: () => _commitAndAdvance(content),
                  child: Text(l10n.actionContinue),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    AppLocalizations l10n,
    _PlayableStep playable,
    ContentRepository content,
    UiSpeechController speech,
  ) {
    final colors = Theme.of(context).colorScheme;
    final ex = playable.exercise;
    if (ex != null && ex.type == 'discover') {
      return DecoratedBox(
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
            key: const Key('lesson_discover_continue'),
            onPressed: () => _submitDiscovery(content),
            child: Text(l10n.actionContinue),
          ),
        ),
      );
    }

    final voiceMissing =
        ex != null &&
        ex.type == 'listen_choice' &&
        (speech.status == UiSpeechStatus.noOfflineItalianVoice ||
            speech.status == UiSpeechStatus.unavailable);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(top: BorderSide(color: colors.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.space4,
          AppSpacing.space2,
          AppSpacing.space4,
          AppSpacing.space2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            FilledButton(
              key: const Key('lesson_check_button'),
              onPressed: _canCheckPlayable(playable)
                  ? _evaluateCurrentStep
                  : null,
              child: Text(l10n.lessonCheckAnswer),
            ),
            Wrap(
              spacing: AppSpacing.space2,
              runSpacing: 0,
              alignment: WrapAlignment.center,
              children: [
                TextButton(
                  key: const Key('lesson_show_answer_button'),
                  onPressed: () => _evaluateCurrentStep(revealAnswer: true),
                  child: Text(l10n.lessonShowAnswer),
                ),
                if (voiceMissing)
                  TextButton(
                    key: const Key('lesson_skip_listening_button'),
                    onPressed: () => _evaluateCurrentStep(revealAnswer: true),
                    child: Text(l10n.lessonSkipListening),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecap(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.lessonCompleteTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxFocusedContentWidth,
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.space5),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.task_alt_rounded, size: 56, color: colors.primary),
                  const SizedBox(height: AppSpacing.space3),
                  Text(
                    l10n.lessonCompleteTitle,
                    style: context.appTypography.headline,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space2),
                  Text(
                    l10n.lessonCompleteSummary(
                      _completedSteps,
                      _independentCorrectCount,
                    ),
                    style: AppTypography.tabular(
                      context.appTypography.bodyLarge,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppSpacing.space5),
                  FilledButton(
                    key: const Key('lesson_back_home_button'),
                    onPressed: () => context.go(AppRoutes.learn),
                    child: Text(l10n.lessonBackToHome),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ChoiceOptionTile extends StatelessWidget {
  const _ChoiceOptionTile({
    super.key,
    required this.letter,
    required this.content,
    required this.selected,
    required this.enabled,
    required this.onTap,
    this.forceItalian = false,
  });

  final String letter;
  final LocalizedString content;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;
  final bool forceItalian;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = selected ? colors.primaryContainer : colors.surfaceContainerLow;
    final fg = selected ? colors.onPrimaryContainer : colors.onSurface;
    final border = selected ? colors.primary : colors.outline;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: bg,
        borderRadius: AppRadii.cardBorder,
        child: InkWell(
          borderRadius: AppRadii.cardBorder,
          onTap: enabled ? onTap : null,
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(
              minHeight: AppTouchTargets.minOptionHeight,
            ),
            padding: const EdgeInsets.all(AppSpacing.space3),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardBorder,
              border: Border.all(color: border, width: selected ? 2 : 1),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: selected
                      ? colors.primary
                      : colors.surfaceContainerHigh,
                  foregroundColor: selected
                      ? colors.onPrimary
                      : colors.onSurface,
                  child: Text(letter, style: context.appTypography.caption),
                ),
                const SizedBox(width: AppSpacing.space3),
                Expanded(
                  child: forceItalian
                      ? Text(
                          content.it ?? content.en,
                          style: context.appTypography.bodyLarge.copyWith(
                            color: fg,
                          ),
                        )
                      : LocalizedFallbackText(
                          content: content,
                          style: context.appTypography.bodyLarge.copyWith(
                            color: fg,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ImageOptionCard extends StatelessWidget {
  const _ImageOptionCard({
    super.key,
    required this.letter,
    required this.image,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String letter;
  final ContentImage? image;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final locale = Localizations.localeOf(context).languageCode;
    final alt = image?.altText(locale).text ?? 'Option $letter';

    return Semantics(
      button: true,
      selected: selected,
      label: 'Option $letter: $alt',
      child: Material(
        color: selected ? colors.primaryContainer : colors.surfaceContainerLow,
        borderRadius: AppRadii.cardBorder,
        child: InkWell(
          borderRadius: AppRadii.cardBorder,
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.space2),
            decoration: BoxDecoration(
              borderRadius: AppRadii.cardBorder,
              border: Border.all(
                color: selected ? colors.primary : colors.outline,
                width: selected ? 2.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: selected
                          ? colors.primary
                          : colors.surfaceContainerHigh,
                      foregroundColor: selected
                          ? colors.onPrimary
                          : colors.onSurface,
                      child: Text(letter, style: context.appTypography.caption),
                    ),
                    const Spacer(),
                    if (selected)
                      Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: colors.primary,
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.space1),
                Expanded(
                  child: ClipRRect(
                    borderRadius: AppRadii.chipBorder,
                    child: image == null
                        ? const Center(child: Icon(Icons.image_outlined))
                        : Image.asset(
                            image!.assetPath,
                            fit: BoxFit.cover,
                            semanticLabel: alt,
                            errorBuilder: (_, _, _) => const Center(
                              child: Icon(Icons.broken_image_outlined),
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TrueFalseButton extends StatelessWidget {
  const _TrueFalseButton({
    super.key,
    required this.label,
    required this.icon,
    required this.selected,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final IconData icon;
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
            Icon(icon, size: 22),
            const SizedBox(width: AppSpacing.space2),
            Text(label),
          ],
        ),
      ),
    );
  }
}
