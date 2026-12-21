import 'package:meta/meta.dart';

import 'grader.dart';
import 'rating.dart';

enum Skill {
  imageRecognition,
  meaningRecall,
  production,
  listening,
  contextUsage,
  ruleUnderstanding,
}

enum Direction { itToSupport, supportToIt, audioToIt, imageToIt, none }

enum CardStatus { newCard, learning, review, relearning, suspended }

enum MasteryLabel { newItem, learning, practising, strong, needsReview }

enum EventKind { exposure, scored, extraPractice, undo }

@immutable
class CardKey {
  const CardKey({
    required this.conceptId,
    required this.skill,
    required this.direction,
    this.variantGroup = 'v1',
  });

  final String conceptId;
  final Skill skill;
  final Direction direction;
  final String variantGroup;

  String get id => '$conceptId|${skill.name}|${direction.name}|$variantGroup';

  @override
  bool operator ==(Object other) => other is CardKey && other.id == id;
  @override
  int get hashCode => id.hashCode;
  @override
  String toString() => id;
}

@immutable
class CardState {
  const CardState({
    required this.cardId,
    required this.status,
    required this.schedulerConfig,
    this.stability,
    this.difficulty,
    this.step,
    this.due,
    this.lastReview,
    this.reps = 0,
    this.lapses = 0,
  });

  /// A card that exists but has never been scored.
  const CardState.newCard(this.cardId, {required this.schedulerConfig})
      : status = CardStatus.newCard,
        stability = null,
        difficulty = null,
        step = null,
        due = null,
        lastReview = null,
        reps = 0,
        lapses = 0;

  final String cardId;
  final CardStatus status;
  final double? stability;
  final double? difficulty;
  final int? step;
  final DateTime? due;
  final DateTime? lastReview;
  final int reps;
  final int lapses;
  final String schedulerConfig;

  bool isDueAt(DateTime nowUtc) =>
      status != CardStatus.suspended &&
      status != CardStatus.newCard &&
      due != null &&
      !due!.isAfter(nowUtc);

  CardState copyWith({CardStatus? status}) => CardState(
        cardId: cardId,
        status: status ?? this.status,
        schedulerConfig: schedulerConfig,
        stability: stability,
        difficulty: difficulty,
        step: step,
        due: due,
        lastReview: lastReview,
        reps: reps,
        lapses: lapses,
      );

  @override
  bool operator ==(Object other) =>
      other is CardState &&
      other.cardId == cardId &&
      other.status == status &&
      other.stability == stability &&
      other.difficulty == difficulty &&
      other.step == step &&
      other.due == due &&
      other.lastReview == lastReview &&
      other.reps == reps &&
      other.lapses == lapses &&
      other.schedulerConfig == schedulerConfig;

  @override
  int get hashCode => Object.hash(cardId, status, stability, difficulty, step,
      due, lastReview, reps, lapses, schedulerConfig);

  @override
  String toString() => 'CardState($cardId, $status, S=$stability, '
      'D=$difficulty, step=$step, due=$due, reps=$reps, lapses=$lapses)';
}

/// Immutable, append-only record of one attempt (or its undo).
@immutable
class ReviewEvent {
  const ReviewEvent({
    required this.eventId,
    required this.sessionId,
    required this.cardId,
    required this.kind,
    required this.at,
    required this.grade,
    required this.before,
    required this.after,
    required this.contentVersion,
    this.rating,
    this.errors = const {},
    this.confidence,
    this.hintUsed = false,
    this.revealedBeforeRecall = false,
    this.independentCorrect = false,
    this.assistedSuccess = false,
    this.highConfidenceError = false,
    this.latencyMs,
    this.compensatesEventId,
  });

  /// Equals the attempt ID: the idempotency key.
  final String eventId;
  final String sessionId;
  final String cardId;
  final EventKind kind;
  final DateTime at;
  final Rating? rating;
  final Grade grade;
  final Set<ErrorCategory> errors;
  final Confidence? confidence;
  final bool hintUsed;
  final bool revealedBeforeRecall;
  final bool independentCorrect;
  final bool assistedSuccess;
  final bool highConfidenceError;
  final int? latencyMs;
  final CardState before;
  final CardState after;
  final String contentVersion;
  final String? compensatesEventId;
}

@immutable
class SessionState {
  const SessionState({
    required this.sessionId,
    required this.cursor,
    required this.updatedAt,
    this.lastEventId,
  });

  final String sessionId;

  /// Number of committed attempts in the session (undo decrements it).
  final int cursor;
  final DateTime updatedAt;
  final String? lastEventId;
}

/// The learner's response, graded deterministically inside the service.
sealed class AttemptResponse {
  const AttemptResponse();
  GradeResult grade();
}

/// Discovery: answer visible, nothing to grade.
class NoResponse extends AttemptResponse {
  const NoResponse();
  @override
  GradeResult grade() => const GradeResult(Grade.skipped);
}

class ChoiceResponse extends AttemptResponse {
  const ChoiceResponse(this.key, this.selectedOptionId);
  final ChoiceKey key;
  final String? selectedOptionId;
  @override
  GradeResult grade() => gradeChoice(key, selectedOptionId);
}

class TrueFalseResponse extends AttemptResponse {
  const TrueFalseResponse({required this.expected, required this.answer});
  final bool expected;
  final bool? answer;
  @override
  GradeResult grade() => gradeTrueFalse(expected, answer);
}

class TypedResponse extends AttemptResponse {
  const TypedResponse(this.key, this.text);
  final TypedAnswerKey key;
  final String text;
  @override
  GradeResult grade() => gradeTyped(key, text);
}

class OrderResponse extends AttemptResponse {
  const OrderResponse(this.key, this.tokens);
  final OrderKey key;
  final List<String> tokens;
  @override
  GradeResult grade() => gradeOrder(key, tokens);
}

/// Self-graded card: the learner honestly reports recall ("I forgot" = false).
class SelfReportResponse extends AttemptResponse {
  const SelfReportResponse({required this.recalled});
  final bool recalled;
  @override
  GradeResult grade() =>
      GradeResult(recalled ? Grade.correct : Grade.incorrect);
}

@immutable
class AttemptCommand {
  const AttemptCommand({
    required this.attemptId,
    required this.sessionId,
    required this.cardId,
    required this.mode,
    required this.response,
    required this.contentVersion,
    this.hintUsed = false,
    this.revealedBeforeRecall = false,
    this.confidence,
    this.latencyMs,
    this.voluntaryExtraPractice = false,
  });

  final String attemptId;
  final String sessionId;
  final String cardId;
  final AttemptMode mode;
  final AttemptResponse response;
  final String contentVersion;
  final bool hintUsed;
  final bool revealedBeforeRecall;
  final Confidence? confidence;
  final int? latencyMs;

  /// Learner chose to practise a card that is not due: never rescheduled.
  final bool voluntaryExtraPractice;
}

@immutable
class AttemptResult {
  const AttemptResult({
    required this.event,
    required this.gradeResult,
    required this.replayed,
  });

  final ReviewEvent event;

  /// Full grader output, including `matchedAnswer` and `needsContentReview`.
  /// On a replay it is rebuilt from the stored event (grade and errors only).
  final GradeResult gradeResult;

  /// True when this attempt ID was already committed and the stored result
  /// is returned unchanged.
  final bool replayed;

  CardState get before => event.before;
  CardState get after => event.after;
  Rating? get rating => event.rating;
  bool get scheduled => event.kind == EventKind.scored;
}

@immutable
class UndoResult {
  const UndoResult({required this.undone, this.restored, this.reason});
  final bool undone;
  final CardState? restored;

  /// Why nothing was undone, for UI messages and logs.
  final String? reason;
}
