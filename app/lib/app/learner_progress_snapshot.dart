import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:learning/learning.dart';

import '../core/content/content_repository.dart';
import '../core/content/official_quiz_repository.dart';
import '../core/content/signs_repository.dart';
import '../core/db/drift_learner_store.dart';
import '../core/db/review_event_codec.dart';

/// Aggregated read model of learner state for Home, Review, Dictionary, and
/// Progress screens.
@immutable
class LearnerProgressSnapshot {
  const LearnerProgressSnapshot({
    required this.generatedAtUtc,
    required this.cardsById,
    required this.eventsByCard,
    required this.allEvents,
    required this.dueCards,
    required this.masteryByCard,
    required this.masteryByConcept,
    required this.lessonSessions,
    required this.errorCounts,
    required this.highConfidenceErrors,
    required this.activeDaysLast7,
    required this.todayScoredCount,
    required this.delayedRecallAttempts,
    required this.delayedRecallCorrect,
    this.strugglingCards = const [],
  });

  final DateTime generatedAtUtc;
  final Map<String, CardState> cardsById;
  final Map<String, List<ReviewEvent>> eventsByCard;
  final List<ReviewEvent> allEvents;
  final List<CardState> dueCards;
  final Map<String, MasteryLabel> masteryByCard;
  final Map<String, MasteryLabel> masteryByConcept;
  final Map<String, SessionState> lessonSessions;
  final Map<ErrorCategory, int> errorCounts;
  final int highConfidenceErrors;
  final Set<DateTime> activeDaysLast7;
  final int todayScoredCount;
  final int delayedRecallAttempts;
  final int delayedRecallCorrect;
  final List<String> strugglingCards;

  int get dueCount => dueCards.length;

  double? get delayedRecallRate => delayedRecallAttempts == 0
      ? null
      : delayedRecallCorrect / delayedRecallAttempts;

  Map<MasteryLabel, int> get conceptMasteryCounts {
    final counts = {for (final m in MasteryLabel.values) m: 0};
    for (final m in masteryByConcept.values) {
      counts[m] = (counts[m] ?? 0) + 1;
    }
    return counts;
  }
}

/// Pure helpers mapping exercises to stable domain [CardKey]s and reading
/// progress snapshots from either [DriftLearnerStore] or any [LearnerStore].
abstract final class LearnerProgressQueries {
  static CardKey cardKeyForExercise(ContentExercise exercise) => CardKey(
    conceptId: exercise.conceptId,
    skill: Skill.values.byName(exercise.skill),
    direction: Direction.values.byName(exercise.direction),
  );

  static String sessionIdForLesson(String lessonId) => 'lesson:$lessonId';

  static Future<LearnerProgressSnapshot> load({
    required LearnerStore store,
    required ContentRepository content,
    required LearningService learningService,
    required DateTime nowUtc,
    Duration localOffset = Duration.zero,
    OfficialQuizRepository? officialQuiz,
    SignsRepository? signs,
  }) async {
    final cardsById = <String, CardState>{};
    final allEvents = <ReviewEvent>[];

    if (store is DriftLearnerStore) {
      final db = store.database;
      final cardRows = await db.select(db.learnerCards).get();
      for (final row in cardRows) {
        cardsById[row.cardId] = CardState(
          cardId: row.cardId,
          status: CardStatus.values.byName(row.status),
          schedulerConfig: row.schedulerConfig,
          stability: row.stability,
          difficulty: row.difficulty,
          step: row.step,
          due: row.dueUtcUs == null
              ? null
              : DateTime.fromMicrosecondsSinceEpoch(row.dueUtcUs!, isUtc: true),
          lastReview: row.lastReviewUtcUs == null
              ? null
              : DateTime.fromMicrosecondsSinceEpoch(
                  row.lastReviewUtcUs!,
                  isUtc: true,
                ),
          reps: row.reps,
          lapses: row.lapses,
        );
      }
      final eventRows = await (db.select(
        db.learnerEvents,
      )..orderBy([(t) => OrderingTerm.asc(t.sequence)])).get();
      for (final row in eventRows) {
        allEvents.add(decodeReviewEvent(row.payload));
      }
    } else {
      final knownCardIds = <String>{
        for (final lesson in content.lessons)
          for (final step in lesson.steps) cardKeyForExercise(step).id,
        if (officialQuiz != null)
          for (final q in officialQuiz.questions) q.cardId,
        if (signs != null)
          for (final s in signs.signs) s.cardId,
      };
      for (final cardId in knownCardIds) {
        final state = await store.card(cardId);
        if (state != null) cardsById[cardId] = state;
        final events = await store.eventsForCard(cardId);
        allEvents.addAll(events);
      }
      allEvents.sort((a, b) => a.at.compareTo(b.at));
    }

    final eventsByCard = <String, List<ReviewEvent>>{};
    for (final event in allEvents) {
      (eventsByCard[event.cardId] ??= []).add(event);
    }

    final dueCards = await store.dueCards(nowUtc);

    final masteryByCard = <String, MasteryLabel>{};
    for (final entry in cardsById.entries) {
      masteryByCard[entry.key] = masteryOf(
        entry.value,
        eventsByCard[entry.key] ?? const [],
        nowUtc,
        learningService.scheduler,
        localOffset: localOffset,
      );
    }

    final labelsByConcept = <String, List<MasteryLabel>>{};
    for (final entry in masteryByCard.entries) {
      final bar = entry.key.indexOf('|');
      if (bar <= 0) continue;
      labelsByConcept
          .putIfAbsent(entry.key.substring(0, bar), () => [])
          .add(entry.value);
    }
    final masteryByConcept = <String, MasteryLabel>{};
    for (final concept in content.concepts) {
      masteryByConcept[concept.id] = _aggregateConceptMastery(
        labelsByConcept[concept.id] ?? const [],
      );
    }

    final lessonSessions = <String, SessionState>{};
    for (final lesson in content.lessons) {
      final session = await store.session(sessionIdForLesson(lesson.id));
      if (session != null) lessonSessions[lesson.id] = session;
    }

    final undoneIds = {
      for (final e in allEvents)
        if (e.kind == EventKind.undo && e.compensatesEventId != null)
          e.compensatesEventId!,
    };
    final liveEvents = allEvents
        .where(
          (e) => e.kind != EventKind.undo && !undoneIds.contains(e.eventId),
        )
        .toList();

    final errorCounts = <ErrorCategory, int>{};
    var highConfidenceErrors = 0;
    final activeDays = <DateTime>{};
    var todayScoredCount = 0;
    var delayedAttempts = 0;
    var delayedCorrect = 0;

    DateTime localDay(DateTime utc) {
      final l = utc.add(localOffset);
      return DateTime.utc(l.year, l.month, l.day);
    }

    final today = localDay(nowUtc);
    final sevenDaysAgo = today.subtract(const Duration(days: 6));

    final lastByCard = <String, DateTime>{};
    for (final e in liveEvents) {
      final day = localDay(e.at);
      if (!day.isBefore(sevenDaysAgo) && !day.isAfter(today)) {
        activeDays.add(day);
      }
      if (e.kind == EventKind.scored && day == today) {
        todayScoredCount++;
      }
      if (e.highConfidenceError) {
        highConfidenceErrors++;
      }
      for (final err in e.errors) {
        errorCounts[err] = (errorCounts[err] ?? 0) + 1;
      }
      final prevAt = lastByCard[e.cardId];
      if (prevAt != null &&
          e.kind == EventKind.scored &&
          e.at.difference(prevAt) >= const Duration(hours: 24)) {
        delayedAttempts++;
        if (e.independentCorrect) delayedCorrect++;
      }
      lastByCard[e.cardId] = e.at;
    }

    final vocabEvents = <String, List<ReviewEvent>>{};
    final officialEvents = <String, List<ReviewEvent>>{};
    for (final entry in eventsByCard.entries) {
      if (OfficialQuizRepository.questionIdFromCardId(entry.key) != null) {
        officialEvents[entry.key] = entry.value;
      } else {
        vocabEvents[entry.key] = entry.value;
      }
    }
    final combinedStruggling = [
      ...strugglingCardIds(vocabEvents),
      ...strugglingCardIds(
        officialEvents,
        rule: const StruggleRule(minMistakes: 1, recoveryStreak: 2),
      ),
    ];

    return LearnerProgressSnapshot(
      generatedAtUtc: nowUtc,
      cardsById: Map.unmodifiable(cardsById),
      eventsByCard: Map.unmodifiable(
        eventsByCard.map(
          (k, v) => MapEntry(k, List<ReviewEvent>.unmodifiable(v)),
        ),
      ),
      allEvents: List.unmodifiable(allEvents),
      dueCards: List.unmodifiable(dueCards),
      masteryByCard: Map.unmodifiable(masteryByCard),
      masteryByConcept: Map.unmodifiable(masteryByConcept),
      lessonSessions: Map.unmodifiable(lessonSessions),
      errorCounts: Map.unmodifiable(errorCounts),
      highConfidenceErrors: highConfidenceErrors,
      activeDaysLast7: Set.unmodifiable(activeDays),
      todayScoredCount: todayScoredCount,
      delayedRecallAttempts: delayedAttempts,
      delayedRecallCorrect: delayedCorrect,
      strugglingCards: List<String>.unmodifiable(combinedStruggling),
    );
  }

  static MasteryLabel _aggregateConceptMastery(List<MasteryLabel> labels) {
    if (labels.isEmpty) return MasteryLabel.newItem;
    if (labels.contains(MasteryLabel.needsReview)) {
      return MasteryLabel.needsReview;
    }
    if (labels.every((l) => l == MasteryLabel.strong)) {
      return MasteryLabel.strong;
    }
    if (labels.contains(MasteryLabel.strong) ||
        labels.contains(MasteryLabel.practising)) {
      return MasteryLabel.practising;
    }
    if (labels.contains(MasteryLabel.learning)) return MasteryLabel.learning;
    return MasteryLabel.newItem;
  }

  /// Deletes all SQLite learner progress rows cleanly (used by Settings reset).
  static Future<void> clearAllLearnerData(LearnerStore store) async {
    if (store is DriftLearnerStore) {
      final db = store.database;
      await db.transaction(() async {
        await db.delete(db.learnerEvents).go();
        await db.delete(db.learnerCards).go();
        await db.delete(db.learnerSessions).go();
        await db.delete(db.examSimulations).go();
        await db.delete(db.chapterPracticeSessions).go();
      });
    }
  }

  /// Exports local learner progress as versioned JSON for offline backup.
  static String exportProgressJson({
    required LearnerProgressSnapshot snapshot,
    required Map<String, Object?> settingsJson,
  }) {
    final payload = {
      'export_format': 1,
      'exported_at_utc': snapshot.generatedAtUtc.toIso8601String(),
      'settings': settingsJson,
      'cards': [
        for (final c in snapshot.cardsById.values)
          {
            'card_id': c.cardId,
            'status': c.status.name,
            'reps': c.reps,
            'lapses': c.lapses,
            'due_utc': c.due?.toIso8601String(),
            'last_review_utc': c.lastReview?.toIso8601String(),
          },
      ],
      'event_count': snapshot.allEvents.length,
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }
}
