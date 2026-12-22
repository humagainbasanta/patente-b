// Owner rule 2026-12-22: repeated mistakes send a word back to practice,
// whatever confidence the learner taps (docs/LEARNING_ENGINE.md, struggle).
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:test/test.dart';

final t0 = DateTime.utc(2026, 12, 22, 9);
const card = 'voc_corsia|meaningRecall|itToSupport|v1';
const other = 'voc_strada|meaningRecall|itToSupport|v1';
final key = ChoiceKey(
    optionIds: const {'lane', 'road', 'kerb'}, correctOptionId: 'lane');

void main() {
  late InMemoryLearnerStore store;
  late FakeClock clock;
  late LearningService svc;
  var n = 0;

  setUp(() {
    store = InMemoryLearnerStore();
    clock = FakeClock(t0);
    svc = LearningService(store, clock);
    n = 0;
  });

  /// One attempt a month after the previous, so every attempt is due and
  /// scored unless [voluntary].
  Future<AttemptResult> answer(
    bool correct, {
    Confidence? confidence,
    String cardId = card,
    bool voluntary = false,
  }) {
    clock.advance(const Duration(days: 30));
    n++;
    return svc.recordAttempt(AttemptCommand(
      attemptId: 'a$n',
      sessionId: 's$n',
      cardId: cardId,
      mode: AttemptMode.retrieval,
      response: ChoiceResponse(key, correct ? 'lane' : 'road'),
      contentVersion: 'core-1.0.0-draft',
      confidence: confidence,
      voluntaryExtraPractice: voluntary,
    ));
  }

  Future<StruggleStatus> status([String id = card]) async =>
      struggleStatus(await store.eventsForCard(id));

  test('no history is not struggling', () async {
    expect(await status(), StruggleStatus.none);
  });

  test('one ordinary mistake is not struggling', () async {
    await answer(false);
    final s = await status();
    expect(s.struggling, isFalse);
    expect(s.recentMistakes, 1);
  });

  test('two mistakes make the word struggling', () async {
    await answer(false);
    await answer(true);
    await answer(false);
    final s = await status();
    expect(s.struggling, isTrue);
    expect(s.recentMistakes, 2);
    expect(s.correctStreak, 0);
  });

  test('a single wrong answer with "know well" is struggling at once',
      () async {
    await answer(false, confidence: Confidence.knowWell);
    final s = await status();
    expect(s.struggling, isTrue);
    expect(s.highConfidenceError, isTrue);
  });

  test('"know well" after repeated mistakes is capped at Good, not Easy',
      () async {
    await answer(false);
    await answer(false, confidence: Confidence.knowWell);
    final r = await answer(true, confidence: Confidence.knowWell);
    expect(r.rating, Rating.good);
    expect(r.event.confidence, Confidence.knowWell,
        reason: 'the tapped confidence is still recorded');
  });

  test('two correct in a row recover the word; then Easy is allowed again',
      () async {
    await answer(false);
    await answer(false);
    expect((await answer(true, confidence: Confidence.knowWell)).rating,
        Rating.good);
    expect((await status()).struggling, isTrue, reason: 'streak 1 of 2');
    expect((await answer(true, confidence: Confidence.knowWell)).rating,
        Rating.good);
    expect((await status()).struggling, isFalse, reason: 'streak 2 of 2');
    expect((await answer(true, confidence: Confidence.knowWell)).rating,
        Rating.easy);
  });

  test('a mistake during recovery resets the streak', () async {
    await answer(false);
    await answer(false);
    await answer(true);
    await answer(false);
    final s = await status();
    expect(s.struggling, isTrue);
    expect(s.correctStreak, 0);
  });

  test('wrong answers stay Again whatever the confidence', () async {
    await answer(false);
    await answer(false);
    final r = await answer(false, confidence: Confidence.knowWell);
    expect(r.rating, Rating.again);
  });

  test('extra practice mistakes count too', () async {
    await answer(true);
    await answer(false, voluntary: true);
    await answer(false, voluntary: true);
    expect((await status()).struggling, isTrue);
  });

  test('an undone mistake (mis-tap) does not count', () async {
    await answer(false);
    final r = await answer(false);
    final undo = await svc.undoLast(r.event.sessionId);
    expect(undo.undone, isTrue);
    final s = await status();
    expect(s.recentMistakes, 1);
    expect(s.struggling, isFalse);
  });

  test('old mistakes slide out of the 5-attempt window', () async {
    await answer(false);
    await answer(false);
    for (var i = 0; i < 5; i++) {
      await answer(true);
    }
    final s = await status();
    expect(s.recentMistakes, 0);
    expect(s.struggling, isFalse);
  });

  test('strugglingCardIds lists struggling cards, most mistakes first',
      () async {
    await answer(false, cardId: other);
    await answer(false, cardId: other);
    await answer(false);
    await answer(false);
    await answer(false);
    final ids = strugglingCardIds({
      card: await store.eventsForCard(card),
      other: await store.eventsForCard(other),
      'voc_new|meaningRecall|itToSupport|v1': const [],
    });
    expect(ids, [card, other]);
  });
}
