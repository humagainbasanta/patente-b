import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'learner_database.g.dart';

/// The current learner schema. Timestamps are UTC milliseconds since epoch.
class LearnerCards extends Table {
  TextColumn get cardId => text()();
  TextColumn get status => text()();
  RealColumn get stability => real().nullable()();
  RealColumn get difficulty => real().nullable()();
  IntColumn get step => integer().nullable()();
  IntColumn get dueUtcUs => integer().nullable()();
  IntColumn get lastReviewUtcUs => integer().nullable()();
  IntColumn get reps => integer()();
  IntColumn get lapses => integer()();
  TextColumn get schedulerConfig => text()();

  @override
  Set<Column> get primaryKey => {cardId};
}

/// Events are append-only. [sequence] gives a stable commit order even when
/// timestamps are equal; [eventId] is the attempt idempotency key.
class LearnerEvents extends Table {
  IntColumn get sequence => integer().autoIncrement()();
  TextColumn get eventId => text().unique()();
  TextColumn get sessionId => text()();
  TextColumn get cardId => text()();
  IntColumn get atUtcUs => integer()();
  TextColumn get payload => text()();
}

class LearnerSessions extends Table {
  TextColumn get sessionId => text()();
  IntColumn get cursor => integer()();
  IntColumn get updatedAtUtcUs => integer()();
  TextColumn get lastEventId => text().nullable()();

  @override
  Set<Column> get primaryKey => {sessionId};
}

@DriftDatabase(tables: [LearnerCards, LearnerEvents, LearnerSessions])
class LearnerDatabase extends _$LearnerDatabase {
  LearnerDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'patente_learner'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _createIndexes();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(learnerSessions, learnerSessions.lastEventId);
      }
      await _createIndexes();
    },
  );

  Future<void> _createIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS learner_cards_due_idx '
      'ON learner_cards (due_utc_us)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS learner_events_session_seq_idx '
      'ON learner_events (session_id, sequence)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS learner_events_card_seq_idx '
      'ON learner_events (card_id, sequence)',
    );
  }
}
