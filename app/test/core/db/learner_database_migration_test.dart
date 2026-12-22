import 'dart:io';

import 'package:drift/drift.dart'
    show OpeningDetails, QueryExecutor, QueryExecutorUser;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/exam_history_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/core/db/review_event_codec.dart';

class _V1Schema implements QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}

void main() {
  final at = DateTime.utc(2026, 12, 21, 9);
  const cardId = 'voc_strada|meaningRecall|itToSupport|v1';

  test(
    'v1 to v2 migration preserves cards, events and session cursor',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'learner-v1-test-',
      );
      final file = File('${directory.path}/learner.sqlite');
      final executor = NativeDatabase(file);
      await executor.ensureOpen(_V1Schema());
      final before = CardState.newCard(cardId, schedulerConfig: 'test');
      final event = ReviewEvent(
        eventId: 'old-attempt',
        sessionId: 'old-session',
        cardId: cardId,
        kind: EventKind.exposure,
        at: at,
        grade: Grade.skipped,
        before: before,
        after: before,
        contentVersion: 'core-draft',
      );
      // Version 1 had the same card and event tables, but no last_event_id on
      // learner_sessions. Seed it directly to exercise a real file upgrade.
      await executor.runCustom('''
      CREATE TABLE learner_cards (
        card_id TEXT NOT NULL PRIMARY KEY,
        status TEXT NOT NULL,
        stability REAL, difficulty REAL, step INTEGER,
        due_utc_us INTEGER, last_review_utc_us INTEGER,
        reps INTEGER NOT NULL, lapses INTEGER NOT NULL,
        scheduler_config TEXT NOT NULL
      )
    ''');
      await executor.runCustom('''
      CREATE TABLE learner_events (
        sequence INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
        event_id TEXT NOT NULL UNIQUE,
        session_id TEXT NOT NULL,
        card_id TEXT NOT NULL,
        at_utc_us INTEGER NOT NULL,
        payload TEXT NOT NULL
      )
    ''');
      await executor.runCustom('''
      CREATE TABLE learner_sessions (
        session_id TEXT NOT NULL PRIMARY KEY,
        cursor INTEGER NOT NULL,
        updated_at_utc_us INTEGER NOT NULL
      )
    ''');
      await executor.runInsert(
        'INSERT INTO learner_cards (card_id, status, reps, lapses, '
        'scheduler_config) VALUES (?, ?, ?, ?, ?)',
        [cardId, CardStatus.newCard.name, 0, 0, 'test'],
      );
      await executor.runInsert(
        'INSERT INTO learner_events (event_id, session_id, card_id, '
        'at_utc_us, payload) VALUES (?, ?, ?, ?, ?)',
        [
          'old-attempt',
          'old-session',
          cardId,
          at.microsecondsSinceEpoch,
          encodeReviewEvent(event),
        ],
      );
      await executor.runInsert(
        'INSERT INTO learner_sessions (session_id, cursor, updated_at_utc_us) '
        'VALUES (?, ?, ?)',
        ['old-session', 1, at.microsecondsSinceEpoch],
      );
      await executor.runCustom('PRAGMA user_version = 1');
      await executor.close();

      final database = LearnerDatabase(NativeDatabase(file));
      final store = DriftLearnerStore(database);
      final examHistory = DriftExamHistoryStore(database);
      try {
        expect(database.schemaVersion, 3);
        expect(await store.card(cardId), before);
        expect((await store.event('old-attempt'))!.eventId, event.eventId);
        expect((await store.session('old-session'))!.cursor, 1);
        expect((await store.session('old-session'))!.lastEventId, isNull);
        await store.putSession(
          SessionState(
            sessionId: 'old-session',
            cursor: 2,
            updatedAt: at,
            lastEventId: 'new-attempt',
          ),
        );
        expect(
          (await store.session('old-session'))!.lastEventId,
          'new-attempt',
        );
        // v3 exam history tables are created and usable right after migration.
        await examHistory.saveSimulation(
          ExamSimulationRecord(
            completedAtUtc: at,
            duration: const Duration(minutes: 6),
            totalQuestions: 30,
            correct: 28,
            wrong: 2,
            unanswered: 0,
            errors: 2,
            passed: true,
            wrongQuestionIds: const [101, 202],
          ),
        );
        expect(await examHistory.listSimulations(), hasLength(1));
        await examHistory.saveChapterSession(
          ChapterPracticeRecord(
            chapterId: 'ch_01_pericolo',
            completedAtUtc: at,
            answered: 10,
            correct: 8,
            wrong: 2,
          ),
        );
        expect(
          await examHistory.listChapterSessions(chapterId: 'ch_01_pericolo'),
          hasLength(1),
        );
      } finally {
        await database.close();
        await directory.delete(recursive: true);
      }
    },
  );

  test('a completed attempt survives closing and reopening the file', () async {
    final directory = await Directory.systemTemp.createTemp('learner-db-test-');
    final file = File('${directory.path}/learner.sqlite');
    final firstDatabase = LearnerDatabase(NativeDatabase(file));
    final firstStore = DriftLearnerStore(firstDatabase);
    final service = LearningService(firstStore, FakeClock(at));
    try {
      final result = await service.recordAttempt(
        AttemptCommand(
          attemptId: 'persisted-attempt',
          sessionId: 'persisted-session',
          cardId: cardId,
          mode: AttemptMode.retrieval,
          response: ChoiceResponse(
            ChoiceKey(
              optionIds: const {'road', 'lane'},
              correctOptionId: 'road',
            ),
            'road',
          ),
          contentVersion: 'core-draft',
        ),
      );
      await firstDatabase.close();

      final secondDatabase = LearnerDatabase(NativeDatabase(file));
      try {
        final reopened = DriftLearnerStore(secondDatabase);
        expect(await reopened.card(cardId), result.after);
        expect(
          (await reopened.event('persisted-attempt'))!.after,
          result.after,
        );
        expect((await reopened.session('persisted-session'))!.cursor, 1);
        final replay =
            await LearningService(
              reopened,
              FakeClock(at.add(const Duration(days: 3))),
            ).recordAttempt(
              AttemptCommand(
                attemptId: 'persisted-attempt',
                sessionId: 'persisted-session',
                cardId: cardId,
                mode: AttemptMode.retrieval,
                response: ChoiceResponse(
                  ChoiceKey(
                    optionIds: const {'road', 'lane'},
                    correctOptionId: 'road',
                  ),
                  'lane',
                ),
                contentVersion: 'core-draft',
              ),
            );
        expect(replay.replayed, isTrue);
        expect(replay.event.grade, Grade.correct);
        expect(await reopened.eventsForCard(cardId), hasLength(1));
      } finally {
        await secondDatabase.close();
      }
    } finally {
      await directory.delete(recursive: true);
    }
  });
}
