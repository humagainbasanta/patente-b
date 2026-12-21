import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:test/test.dart';

const card = 'voc_strada|meaningRecall|itToSupport|v1';
final key = ChoiceKey(optionIds: const {'ok', 'no'}, correctOptionId: 'ok');
final t0 = DateTime.utc(2026, 12, 1, 9);

void main() {
  group('masteryOf', () {
    late InMemoryLearnerStore store;
    late FakeClock clock;
    late LearningService svc;
    var n = 0;

    setUp(() {
      store = InMemoryLearnerStore();
      clock = FakeClock(t0);
      svc = LearningService(store, clock);
    });

    Future<AttemptResult> answer(
            {bool right = true,
            bool hint = false,
            Confidence? c,
            AttemptMode mode = AttemptMode.retrieval}) =>
        svc.recordAttempt(AttemptCommand(
          attemptId: 'a${n++}',
          sessionId: 's',
          cardId: card,
          mode: mode,
          response: mode == AttemptMode.discovery
              ? const NoResponse()
              : ChoiceResponse(key, right ? 'ok' : 'no'),
          contentVersion: 'v',
          hintUsed: hint,
          confidence: c,
        ));

    Future<MasteryLabel> label() async => masteryOf((await store.card(card))!,
        await store.eventsForCard(card), clock.nowUtc(), svc.scheduler);

    /// Answers correctly at each due date until the card reaches Review.
    Future<void> graduate() async {
      var r = await answer();
      while (r.after.status != CardStatus.review) {
        clock.now = r.after.due!;
        r = await answer();
      }
    }

    test('new until first scored attempt; discovery does not count', () async {
      await answer(mode: AttemptMode.discovery, c: Confidence.knowWell);
      expect(await label(), MasteryLabel.newItem);
    });

    test('learning while in learning steps', () async {
      await answer();
      expect(await label(), MasteryLabel.learning);
    });

    test('same-day graduation is practising, not strong', () async {
      await graduate();
      expect(await label(), MasteryLabel.practising);
    });

    test('strong after spaced independent recall on separate days', () async {
      await graduate();
      for (var i = 0; i < 2; i++) {
        clock.now = (await store.card(card))!.due!;
        await answer();
      }
      expect(await label(), MasteryLabel.strong);
    });

    test('a lapse means needs review', () async {
      await graduate();
      clock.now = (await store.card(card))!.due!;
      await answer(right: false);
      expect(await label(), MasteryLabel.needsReview);
    });

    test('hinted answers never make a card strong', () async {
      await graduate();
      for (var i = 0; i < 3; i++) {
        clock.now = (await store.card(card))!.due!;
        await answer(hint: true);
      }
      expect(await label(), isNot(MasteryLabel.strong));
    });

    test('undone attempts are ignored', () async {
      await answer(right: false);
      await svc.undoLast('s');
      expect(await label(), MasteryLabel.newItem);
    });
  });

  group('scoreExam: 3-vs-4 error boundary', () {
    const p = ExamPolicy();
    final k = List<bool>.generate(30, (i) => i.isEven);

    List<bool?> withErrors(int wrong, {int unanswered = 0}) => [
          for (var i = 0; i < 30; i++)
            i < wrong
                ? !k[i]
                : i < wrong + unanswered
                    ? null
                    : k[i]
        ];

    test('0 errors passes',
        () => expect(scoreExam(p, k, withErrors(0)).passed, isTrue));
    test('3 errors passes', () {
      final s = scoreExam(p, k, withErrors(3));
      expect(s.errors, 3);
      expect(s.passed, isTrue);
    });
    test('4 errors fails', () {
      final s = scoreExam(p, k, withErrors(4));
      expect(s.errors, 4);
      expect(s.passed, isFalse);
    });
    test('unanswered counts as an error and is reported separately', () {
      final s = scoreExam(p, k, withErrors(3, unanswered: 1));
      expect(s.wrong, 3);
      expect(s.unanswered, 1);
      expect(s.errors, 4);
      expect(s.passed, isFalse);
    });
    test('policy can exclude unanswered', () {
      const lenient = ExamPolicy(id: 'x', unansweredCountsAsError: false);
      expect(
          scoreExam(lenient, k, withErrors(3, unanswered: 2)).passed, isTrue);
    });
    test('wrong number of questions is rejected', () {
      expect(
          () => scoreExam(
              p, k.take(29).toList(), withErrors(0).take(29).toList()),
          throwsArgumentError);
    });
  });

  group('ExamTimer', () {
    final start = DateTime.utc(2026, 12, 21, 10);
    final timer = ExamTimer.start(start, const ExamPolicy());

    test('counts down from 20 minutes and expires', () {
      expect(timer.remaining(start), const Duration(minutes: 20));
      expect(timer.remaining(start.add(const Duration(minutes: 5))),
          const Duration(minutes: 15));
      expect(timer.expired(start.add(const Duration(minutes: 20))), isTrue);
      expect(
          timer.remaining(start.add(const Duration(hours: 1))), Duration.zero);
    });

    test('restored after app kill keeps the same deadline', () {
      final restored = ExamTimer.restore(
          startedAt: timer.startedAt,
          deadline: timer.deadline,
          duration: timer.duration);
      final t = start.add(const Duration(minutes: 7));
      expect(restored.remaining(t), timer.remaining(t));
    });

    test('clock moved backwards cannot add time', () {
      expect(timer.remaining(start.subtract(const Duration(hours: 2))),
          const Duration(minutes: 20));
    });
  });

  test('readiness needs the last 5 mocks passed', () {
    ExamScore s(bool passed) => ExamScore(
        policyId: 'p',
        correct: 0,
        wrong: 0,
        unanswered: 0,
        errors: 0,
        passed: passed);
    expect(examReadiness([for (var i = 0; i < 5; i++) s(true)]), isTrue);
    expect(examReadiness([for (var i = 0; i < 4; i++) s(true)]), isFalse);
    expect(examReadiness([s(false), for (var i = 0; i < 5; i++) s(true)]),
        isFalse);
  });
}
