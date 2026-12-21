import 'package:drift/drift.dart';
import 'package:learning/learning.dart';

import 'learner_database.dart';
import 'review_event_codec.dart';

/// SQLite-backed learner history. A single [LearnerDatabase] serialises service
/// transactions, and SQLite rolls back all writes when a transaction fails.
class DriftLearnerStore implements LearnerStore {
  DriftLearnerStore(this.database);

  final LearnerDatabase database;

  @override
  Future<T> transaction<T>(Future<T> Function() body) =>
      database.transaction(body);

  @override
  Future<CardState?> card(String cardId) async {
    final row = await (database.select(
      database.learnerCards,
    )..where((table) => table.cardId.equals(cardId))).getSingleOrNull();
    return row == null ? null : _cardFromRow(row);
  }

  @override
  Future<void> putCard(CardState state) async {
    await database
        .into(database.learnerCards)
        .insertOnConflictUpdate(
          LearnerCardsCompanion.insert(
            cardId: state.cardId,
            status: state.status.name,
            stability: Value(state.stability),
            difficulty: Value(state.difficulty),
            step: Value(state.step),
            dueUtcUs: Value(state.due?.toUtc().microsecondsSinceEpoch),
            lastReviewUtcUs: Value(
              state.lastReview?.toUtc().microsecondsSinceEpoch,
            ),
            reps: state.reps,
            lapses: state.lapses,
            schedulerConfig: state.schedulerConfig,
          ),
        );
  }

  @override
  Future<ReviewEvent?> event(String eventId) async {
    final row = await (database.select(
      database.learnerEvents,
    )..where((table) => table.eventId.equals(eventId))).getSingleOrNull();
    return row == null ? null : decodeReviewEvent(row.payload);
  }

  @override
  Future<void> appendEvent(ReviewEvent event) async {
    await database
        .into(database.learnerEvents)
        .insert(
          LearnerEventsCompanion.insert(
            eventId: event.eventId,
            sessionId: event.sessionId,
            cardId: event.cardId,
            atUtcUs: event.at.toUtc().microsecondsSinceEpoch,
            payload: encodeReviewEvent(event),
          ),
        );
  }

  @override
  Future<ReviewEvent?> lastEventInSession(String sessionId) async {
    final row =
        await (database.select(database.learnerEvents)
              ..where((table) => table.sessionId.equals(sessionId))
              ..orderBy([(table) => OrderingTerm.desc(table.sequence)])
              ..limit(1))
            .getSingleOrNull();
    return row == null ? null : decodeReviewEvent(row.payload);
  }

  @override
  Future<List<ReviewEvent>> eventsForCard(String cardId) async {
    final rows =
        await (database.select(database.learnerEvents)
              ..where((table) => table.cardId.equals(cardId))
              ..orderBy([(table) => OrderingTerm.asc(table.sequence)]))
            .get();
    return rows.map((row) => decodeReviewEvent(row.payload)).toList();
  }

  @override
  Future<List<CardState>> dueCards(DateTime nowUtc, {int limit = 1000}) async {
    if (limit <= 0) return [];
    final rows =
        await (database.select(database.learnerCards)
              ..where(
                (table) =>
                    table.dueUtcUs.isSmallerOrEqualValue(
                      nowUtc.toUtc().microsecondsSinceEpoch,
                    ) &
                    table.status.isNotIn([
                      CardStatus.newCard.name,
                      CardStatus.suspended.name,
                    ]),
              )
              ..orderBy([(table) => OrderingTerm.asc(table.dueUtcUs)])
              ..limit(limit))
            .get();
    return rows.map(_cardFromRow).toList();
  }

  @override
  Future<SessionState?> session(String sessionId) async {
    final row = await (database.select(
      database.learnerSessions,
    )..where((table) => table.sessionId.equals(sessionId))).getSingleOrNull();
    return row == null
        ? null
        : SessionState(
            sessionId: row.sessionId,
            cursor: row.cursor,
            updatedAt: _utc(row.updatedAtUtcUs),
            lastEventId: row.lastEventId,
          );
  }

  @override
  Future<void> putSession(SessionState state) async {
    await database
        .into(database.learnerSessions)
        .insertOnConflictUpdate(
          LearnerSessionsCompanion.insert(
            sessionId: state.sessionId,
            cursor: state.cursor,
            updatedAtUtcUs: state.updatedAt.toUtc().microsecondsSinceEpoch,
            lastEventId: Value(state.lastEventId),
          ),
        );
  }

  CardState _cardFromRow(LearnerCard row) => CardState(
    cardId: row.cardId,
    status: CardStatus.values.byName(row.status),
    schedulerConfig: row.schedulerConfig,
    stability: row.stability,
    difficulty: row.difficulty,
    step: row.step,
    due: row.dueUtcUs == null ? null : _utc(row.dueUtcUs!),
    lastReview: row.lastReviewUtcUs == null ? null : _utc(row.lastReviewUtcUs!),
    reps: row.reps,
    lapses: row.lapses,
  );

  DateTime _utc(int milliseconds) =>
      DateTime.fromMicrosecondsSinceEpoch(milliseconds, isUtc: true);
}
