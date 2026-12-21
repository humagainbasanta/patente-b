// recordAttempt / undo contract (docs/LEARNING_ENGINE.md, ADR 0001).
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';

final t0 = DateTime.utc(2026, 12, 21, 9);
const card = 'voc_strada|meaningRecall|itToSupport|v1';
final choiceKey = ChoiceKey(
  optionIds: const {'road', 'lane', 'kerb'},
  correctOptionId: 'road',
);

AttemptCommand attempt(
  String id, {
  String session = 's1',
  String cardId = card,
  String selected = 'road',
  AttemptMode mode = AttemptMode.retrieval,
  Confidence? confidence,
  bool hint = false,
  bool revealed = false,
  bool voluntary = false,
}) => AttemptCommand(
  attemptId: id,
  sessionId: session,
  cardId: cardId,
  mode: mode,
  response: mode == AttemptMode.discovery
      ? const NoResponse()
      : ChoiceResponse(choiceKey, selected),
  contentVersion: 'core-1.0.0-draft',
  confidence: confidence,
  hintUsed: hint,
  revealedBeforeRecall: revealed,
  voluntaryExtraPractice: voluntary,
);

void main() {
  // Every test creates its own isolated in-memory executor. The deterministic
  // parity scenario deliberately opens two more while the fixture is alive.
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);

  late LearnerDatabase database;
  late DriftLearnerStore store;
  late FakeClock clock;
  late LearningService svc;

  setUp(() {
    database = LearnerDatabase(NativeDatabase.memory());
    store = DriftLearnerStore(database);
    clock = FakeClock(t0);
    svc = LearningService(store, clock);
  });

  tearDown(() async => database.close());

  Future<List<ReviewEvent>> allEvents() async {
    final rows = await database.select(database.learnerEvents).get();
    rows.sort((a, b) => a.sequence.compareTo(b.sequence));
    return [for (final row in rows) (await store.event(row.eventId))!];
  }

  test('CardKey id is stable', () {
    expect(
      const CardKey(
        conceptId: 'voc_strada',
        skill: Skill.meaningRecall,
        direction: Direction.itToSupport,
      ).id,
      card,
    );
  });

  group('recordAttempt', () {
    test(
      'first correct attempt on a new card is scored and persisted',
      () async {
        final r = await svc.recordAttempt(attempt('a1'));
        expect(r.replayed, isFalse);
        expect(r.scheduled, isTrue);
        expect(r.rating, Rating.good);
        expect(r.before.status, CardStatus.newCard);
        expect(r.after.status, CardStatus.learning);
        expect(r.after.reps, 1);
        expect(r.after.due!.isAfter(t0), isTrue);
        expect(r.after.schedulerConfig, contains('fsrs-2.0.1'));
        expect(await store.card(card), r.after);
        expect((await store.session('s1'))!.cursor, 1);
        expect((await allEvents()).single.eventId, 'a1');
      },
    );

    test(
      'duplicate attempt ID replays once and returns the stored result',
      () async {
        final first = await svc.recordAttempt(attempt('a1'));
        clock.advance(const Duration(days: 3));
        final again = await svc.recordAttempt(attempt('a1', selected: 'lane'));
        expect(again.replayed, isTrue);
        expect(again.event.eventId, first.event.eventId);
        expect(await allEvents(), hasLength(1));
        expect((await store.session('s1'))!.cursor, 1);
      },
    );

    test('reusing an attempt ID for another card is rejected', () async {
      await svc.recordAttempt(attempt('a1'));
      expect(
        () => svc.recordAttempt(attempt('a1', cardId: 'other')),
        throwsStateError,
      );
    });

    test(
      'wrong + "I know this well" is scheduled as Again and flagged',
      () async {
        final r = await svc.recordAttempt(
          attempt('a1', selected: 'lane', confidence: Confidence.knowWell),
        );
        expect(r.rating, Rating.again);
        expect(r.event.highConfidenceError, isTrue);
        expect(r.event.confidence, Confidence.knowWell);
        expect(r.gradeResult.grade, Grade.incorrect);
      },
    );

    test(
      'correct with hint: Again, assisted success, not independent',
      () async {
        final r = await svc.recordAttempt(attempt('a1', hint: true));
        expect(r.rating, Rating.again);
        expect(r.event.assistedSuccess, isTrue);
        expect(r.event.independentCorrect, isFalse);
      },
    );

    test('discovery is an exposure only and never schedules', () async {
      final r = await svc.recordAttempt(
        attempt(
          'a1',
          mode: AttemptMode.discovery,
          confidence: Confidence.knowWell,
        ),
      );
      expect(r.event.kind, EventKind.exposure);
      expect(r.scheduled, isFalse);
      expect(r.after.status, CardStatus.newCard);
      expect(r.event.rating, isNull);
    });

    test(
      'answering again before due is extra practice; state unchanged',
      () async {
        final first = await svc.recordAttempt(attempt('a1'));
        final early = await svc.recordAttempt(
          attempt('a2', confidence: Confidence.knowWell),
        );
        expect(early.event.kind, EventKind.extraPractice);
        expect(early.after, first.after);
        expect(early.event.rating, isNull);
        expect(await store.card(card), first.after);
      },
    );

    test('a due card is scored again after its due time', () async {
      final first = await svc.recordAttempt(attempt('a1'));
      clock.now = first.after.due!;
      final second = await svc.recordAttempt(attempt('a2'));
      expect(second.event.kind, EventKind.scored);
      expect(second.after.reps, 2);
      expect(second.before, first.after);
    });

    test('voluntary practice on a due card does not reschedule it', () async {
      final first = await svc.recordAttempt(attempt('a1'));
      clock.now = first.after.due!;
      final v = await svc.recordAttempt(attempt('a2', voluntary: true));
      expect(v.event.kind, EventKind.extraPractice);
      expect(await store.card(card), first.after);
    });

    test('a lapse on a review card increments lapses', () async {
      var r = await svc.recordAttempt(attempt('a0'));
      var i = 1;
      while (r.after.status != CardStatus.review) {
        clock.now = r.after.due!;
        r = await svc.recordAttempt(attempt('a${i++}'));
      }
      clock.now = r.after.due!;
      final lapse = await svc.recordAttempt(attempt('lapse', selected: 'kerb'));
      expect(lapse.after.status, CardStatus.relearning);
      expect(lapse.after.lapses, 1);
    });

    test('suspended cards cannot be answered', () async {
      await store.putCard(
        const CardState.newCard(
          card,
          schedulerConfig: 'x',
        ).copyWith(status: CardStatus.suspended),
      );
      expect(() => svc.recordAttempt(attempt('a1')), throwsStateError);
    });

    test(
      'a failure mid-transaction leaves no partial state (crash safety)',
      () async {
        await database.customStatement(
          "CREATE TRIGGER fail_card BEFORE INSERT ON learner_cards "
          "BEGIN SELECT RAISE(FAIL, 'simulated write failure'); END;",
        );
        await expectLater(
          svc.recordAttempt(attempt('a1')),
          throwsA(isA<Exception>()),
        );
        await database.customStatement('DROP TRIGGER fail_card');
        expect(await allEvents(), isEmpty);
        expect(await store.card(card), isNull);
        expect(await store.session('s1'), isNull);
        // Retry with the same attempt ID succeeds exactly once.
        final r = await svc.recordAttempt(attempt('a1'));
        expect(r.replayed, isFalse);
        expect(await allEvents(), hasLength(1));
      },
    );

    test('scheduling is deterministic for the same inputs', () async {
      Future<CardState> run() async {
        final db = LearnerDatabase(NativeDatabase.memory());
        try {
          final s = LearningService(DriftLearnerStore(db), FakeClock(t0));
          return (await s.recordAttempt(attempt('a1'))).after;
        } finally {
          await db.close();
        }
      }

      expect(await run(), await run());
    });

    test('concurrent attempts are serialised', () async {
      await Future.wait([
        svc.recordAttempt(attempt('a1')),
        svc.recordAttempt(attempt('a2', cardId: 'c2')),
        svc.recordAttempt(attempt('a3', cardId: 'c3')),
      ]);
      expect((await store.session('s1'))!.cursor, 3);
    });

    test(
      'predictRecall is null for new cards and in (0,1] once scheduled',
      () async {
        expect(
          svc.predictRecall(
            const CardState.newCard(card, schedulerConfig: 'x'),
          ),
          isNull,
        );
        final r = await svc.recordAttempt(attempt('a1'));
        clock.advance(const Duration(days: 2));
        final p = svc.predictRecall(r.after)!;
        expect(p, greaterThan(0));
        expect(p, lessThanOrEqualTo(1));
      },
    );
  });

  group('dueCards', () {
    test('returns due, scheduled cards oldest first; excludes new', () async {
      await svc.recordAttempt(attempt('a1'));
      await svc.recordAttempt(attempt('a2', cardId: 'c2'));
      await svc.recordAttempt(
        attempt('a3', cardId: 'c3', mode: AttemptMode.discovery),
      );
      expect(await store.dueCards(t0), isEmpty);
      clock.advance(const Duration(days: 1));
      final due = await store.dueCards(clock.nowUtc());
      expect(due.map((c) => c.cardId), unorderedEquals([card, 'c2']));
    });
  });

  group('undoLast', () {
    test('restores the previous state via a compensating event', () async {
      final r = await svc.recordAttempt(attempt('a1'));
      final u = await svc.undoLast('s1');
      expect(u.undone, isTrue);
      expect(u.restored, r.before);
      expect(await store.card(card), r.before);
      expect(await allEvents(), hasLength(2));
      expect((await allEvents()).last.kind, EventKind.undo);
      expect((await allEvents()).last.compensatesEventId, 'a1');
      expect((await store.session('s1'))!.cursor, 0);
    });

    test('only one step: a second undo does nothing', () async {
      await svc.recordAttempt(attempt('a1', cardId: 'c1'));
      await svc.recordAttempt(attempt('a2', cardId: 'c2'));
      expect((await svc.undoLast('s1')).undone, isTrue);
      final second = await svc.undoLast('s1');
      expect(second.undone, isFalse);
      expect(second.reason, 'already undone');
      expect(await store.card('c1'), isNotNull);
    });

    test('nothing to undo in an empty session', () async {
      expect((await svc.undoLast('s1')).undone, isFalse);
    });

    test(
      'refused if a later event in another session touched the card',
      () async {
        final first = await svc.recordAttempt(attempt('a1'));
        clock.now = first.after.due!;
        await svc.recordAttempt(attempt('b1', session: 's2'));
        final u = await svc.undoLast('s1');
        expect(u.undone, isFalse);
        expect(u.reason, 'card changed by a later event');
      },
    );

    test('after undo the same card can be answered again and scored', () async {
      await svc.recordAttempt(attempt('a1', selected: 'lane'));
      await svc.undoLast('s1');
      final r = await svc.recordAttempt(attempt('a2'));
      expect(r.event.kind, EventKind.scored);
      expect(r.before.status, CardStatus.newCard);
      expect(r.rating, Rating.good);
    });

    test('undo is atomic: a failed write keeps the attempt', () async {
      final r = await svc.recordAttempt(attempt('a1'));
      await database.customStatement(
        "CREATE TRIGGER fail_undo BEFORE INSERT ON learner_events "
        "BEGIN SELECT RAISE(FAIL, 'simulated write failure'); END;",
      );
      await expectLater(svc.undoLast('s1'), throwsA(isA<Exception>()));
      await database.customStatement('DROP TRIGGER fail_undo');
      expect(await store.card(card), r.after);
      expect(await allEvents(), hasLength(1));
    });
  });

  test('self-reported "I forgot" schedules Again', () async {
    final r = await svc.recordAttempt(
      const AttemptCommand(
        attemptId: 'a1',
        sessionId: 's1',
        cardId: card,
        mode: AttemptMode.retrieval,
        response: SelfReportResponse(recalled: false),
        contentVersion: 'v',
        confidence: Confidence.knowWell,
      ),
    );
    expect(r.rating, Rating.again);
  });
}
