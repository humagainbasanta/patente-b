import 'clock.dart';
import 'grader.dart';
import 'model.dart';
import 'rating.dart';
import 'scheduler.dart';
import 'store.dart';
import 'struggle.dart';

/// Records attempts atomically and idempotently (docs/LEARNING_ENGINE.md,
/// "State model and transaction").
class LearningService {
  LearningService(this.store, this.clock, {Scheduler? scheduler})
      : scheduler = scheduler ?? const Scheduler();

  final LearnerStore store;
  final Clock clock;
  final Scheduler scheduler;

  Future<AttemptResult> recordAttempt(AttemptCommand c) {
    return store.transaction(() async {
      final existing = await store.event(c.attemptId);
      if (existing != null) {
        if (existing.sessionId != c.sessionId || existing.cardId != c.cardId) {
          throw StateError('Attempt ID ${c.attemptId} reused for a different '
              'session or card');
        }
        return AttemptResult(
          event: existing,
          gradeResult: GradeResult(existing.grade, errors: existing.errors),
          replayed: true,
        );
      }

      final now = clock.nowUtc();
      final gradeResult = c.response.grade();
      final rawDecision = mapRating(RetrievalAttempt(
        mode: c.mode,
        grade: gradeResult.grade,
        gradeSource: c.response is SelfReportResponse
            ? GradeSource.selfReported
            : GradeSource.objective,
        substantialHintUsed: c.hintUsed,
        revealedBeforeRecall: c.revealedBeforeRecall,
        confidence: c.confidence,
      ));
      // Owner rule: a struggling card cannot jump to Easy on one answer.
      final struggle = rawDecision.scheduled
          ? struggleStatus(await store.eventsForCard(c.cardId))
          : StruggleStatus.none;
      final decision = RatingDecision(
        rating: capRatingForStruggle(rawDecision.rating, struggle),
        independentCorrect: rawDecision.independentCorrect,
        assistedSuccess: rawDecision.assistedSuccess,
        highConfidenceError: rawDecision.highConfidenceError,
        recordedConfidence: rawDecision.recordedConfidence,
      );

      final before = await store.card(c.cardId) ??
          CardState.newCard(c.cardId, schedulerConfig: scheduler.config.id);
      if (before.status == CardStatus.suspended) {
        throw StateError('Card ${c.cardId} is suspended');
      }

      final EventKind kind;
      final CardState after;
      if (!decision.scheduled) {
        kind = EventKind.exposure;
        after = before;
      } else if (!c.voluntaryExtraPractice &&
          (before.status == CardStatus.newCard || before.isDueAt(now))) {
        kind = EventKind.scored;
        after = scheduler.review(before, decision.rating!, now);
      } else {
        // Not due, or voluntary: practice never inflates scheduling.
        kind = EventKind.extraPractice;
        after = before;
      }

      final event = ReviewEvent(
        eventId: c.attemptId,
        sessionId: c.sessionId,
        cardId: c.cardId,
        kind: kind,
        at: now,
        rating: kind == EventKind.scored ? decision.rating : null,
        grade: gradeResult.grade,
        errors: gradeResult.errors,
        confidence: decision.recordedConfidence,
        hintUsed: c.hintUsed,
        revealedBeforeRecall: c.revealedBeforeRecall,
        independentCorrect: decision.independentCorrect,
        assistedSuccess: decision.assistedSuccess,
        highConfidenceError: decision.highConfidenceError,
        latencyMs: c.latencyMs,
        before: before,
        after: after,
        contentVersion: c.contentVersion,
      );
      await store.appendEvent(event);
      if (after != before || await store.card(c.cardId) == null) {
        await store.putCard(after);
      }
      final session = await store.session(c.sessionId);
      await store.putSession(SessionState(
        sessionId: c.sessionId,
        cursor: (session?.cursor ?? 0) + 1,
        updatedAt: now,
        lastEventId: event.eventId,
      ));
      return AttemptResult(
          event: event, gradeResult: gradeResult, replayed: false);
    });
  }

  /// Undoes the most recent committed attempt of [sessionId], once, and only
  /// if no later event has touched the same card. Implemented as a
  /// compensating event, never a deletion. Idempotent.
  Future<UndoResult> undoLast(String sessionId) {
    return store.transaction(() async {
      final last = await store.lastEventInSession(sessionId);
      if (last == null) {
        return const UndoResult(undone: false, reason: 'nothing to undo');
      }
      if (last.kind == EventKind.undo) {
        return const UndoResult(undone: false, reason: 'already undone');
      }
      final cardEvents = await store.eventsForCard(last.cardId);
      if (cardEvents.isEmpty || cardEvents.last.eventId != last.eventId) {
        return const UndoResult(
            undone: false, reason: 'card changed by a later event');
      }

      final now = clock.nowUtc();
      final current = await store.card(last.cardId) ?? last.after;
      await store.appendEvent(ReviewEvent(
        eventId: 'undo:${last.eventId}',
        sessionId: sessionId,
        cardId: last.cardId,
        kind: EventKind.undo,
        at: now,
        grade: last.grade,
        before: current,
        after: last.before,
        contentVersion: last.contentVersion,
        compensatesEventId: last.eventId,
      ));
      await store.putCard(last.before);
      final session = await store.session(sessionId);
      await store.putSession(SessionState(
        sessionId: sessionId,
        cursor: ((session?.cursor ?? 1) - 1).clamp(0, 1 << 30),
        updatedAt: now,
        lastEventId: 'undo:${last.eventId}',
      ));
      return UndoResult(undone: true, restored: last.before);
    });
  }

  double? predictRecall(CardState state) =>
      scheduler.predictRecall(state, clock.nowUtc());
}
