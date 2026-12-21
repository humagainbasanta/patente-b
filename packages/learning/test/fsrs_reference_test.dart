// Reference-parity checks for the pinned `fsrs` 2.0.1 package (ADR 0002).
//
// Vectors in the first group are taken from the package's own test suite
// (open-spaced-repetition/dart-fsrs, MIT), which ports py-fsrs. They pin the
// FSRS-6 default weights and step semantics we depend on: if a dependency
// upgrade changes scheduling, these fail before any learner data is affected.
//
// The second group checks qualitative properties required by
// docs/LEARNING_ENGINE.md without hard-coding product intervals.
import 'dart:math' as math;

import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:learning/learning.dart' show fsrs6DefaultWeightsV1;
import 'package:test/test.dart';

final _t0 = DateTime.utc(2022, 11, 29, 12, 30);

/// A card built explicitly, never via `Card.create()` or default `due`
/// (ADR 0002 rules 1 and 2: no hidden wall-clock reads).
fsrs.Card _newCard({int id = 1, DateTime? due}) =>
    fsrs.Card(cardId: id, due: due ?? _t0);

fsrs.Card _review(
  fsrs.Scheduler s,
  fsrs.Card c,
  fsrs.Rating r,
  DateTime at,
) =>
    s.reviewCard(c, r, reviewDateTime: at).card;

void main() {
  group('fsrs 2.0.1 upstream reference vectors', () {
    test('interval history for a fixed rating sequence (fuzzing off)', () {
      final s = fsrs.Scheduler(enableFuzzing: false);
      const g = fsrs.Rating.good, a = fsrs.Rating.again;
      const ratings = [g, g, g, g, g, g, a, a, g, g, g, g, g];

      var card = _newCard();
      var at = _t0;
      final ivl = <int>[];
      for (final r in ratings) {
        card = _review(s, card, r, at);
        ivl.add(card.due.difference(card.lastReview!).inDays);
        at = card.due;
      }

      expect(ivl, [0, 4, 14, 45, 135, 372, 0, 0, 2, 5, 10, 20, 40]);
    });

    test('memory state after again + six goods', () {
      final s = fsrs.Scheduler(enableFuzzing: false);
      const ratings = [
        fsrs.Rating.again,
        fsrs.Rating.good,
        fsrs.Rating.good,
        fsrs.Rating.good,
        fsrs.Rating.good,
        fsrs.Rating.good,
      ];
      const gaps = [0, 0, 1, 3, 8, 21];

      var card = _newCard();
      var at = _t0;
      for (var i = 0; i < ratings.length; i++) {
        at = at.add(Duration(days: gaps[i]));
        card = _review(s, card, ratings[i], at);
      }
      card = _review(s, card, fsrs.Rating.good, at);

      expect(card.stability, closeTo(49.4472, 0.0001));
      expect(card.difficulty, closeTo(6.8271, 0.0001));
    });

    test('ten immediate Easy ratings clamp difficulty to 1.0', () {
      final s = fsrs.Scheduler(enableFuzzing: false);
      var card = _newCard();
      for (var i = 0; i < 10; i++) {
        card = _review(
            s, card, fsrs.Rating.easy, _t0.add(Duration(milliseconds: i)));
      }
      expect(card.difficulty, 1.0);
    });

    test('defaults match ADR 0002 configuration', () {
      final s = fsrs.Scheduler();
      expect(s.desiredRetention, 0.9);
      expect(
          s.learningSteps, const [Duration(minutes: 1), Duration(minutes: 10)]);
      expect(s.relearningSteps, const [Duration(minutes: 10)]);
      expect(fsrs.defaultParameters, hasLength(21));
      expect(fsrs6DefaultWeightsV1, fsrs.defaultParameters,
          reason: 'frozen weight set must match the pinned library');
    });
  });

  group('properties required by LEARNING_ENGINE.md', () {
    final s = fsrs.Scheduler(enableFuzzing: false);

    test('from the same state, Again <= Hard <= Good <= Easy for due date', () {
      // Graduate a card to Review first so all four ratings are meaningful.
      var base = _newCard();
      var at = _t0;
      for (var i = 0; i < 3; i++) {
        base = _review(s, base, fsrs.Rating.good, at);
        at = base.due;
      }
      expect(base.state, fsrs.State.review);

      final dues = {
        for (final r in fsrs.Rating.values)
          r: _review(s, base.copyWith(), r, at).due,
      };
      expect(
          dues[fsrs.Rating.again]!.isAfter(dues[fsrs.Rating.hard]!), isFalse);
      expect(dues[fsrs.Rating.hard]!.isAfter(dues[fsrs.Rating.good]!), isFalse);
      expect(dues[fsrs.Rating.good]!.isAfter(dues[fsrs.Rating.easy]!), isFalse);
      expect(
          dues[fsrs.Rating.again]!.isBefore(dues[fsrs.Rating.easy]!), isTrue);
    });

    test('Again on a review card moves it to relearning', () {
      var c = _newCard();
      var at = _t0;
      for (var i = 0; i < 3; i++) {
        c = _review(s, c, fsrs.Rating.good, at);
        at = c.due;
      }
      c = _review(s, c, fsrs.Rating.again, at);
      expect(c.state, fsrs.State.relearning);
    });

    test('repeated Easy at each due date strictly increases the interval', () {
      var c = _newCard();
      var at = _t0;
      final intervals = <Duration>[];
      for (var i = 0; i < 5; i++) {
        c = _review(s, c, fsrs.Rating.easy, at);
        intervals.add(c.due.difference(at));
        at = c.due;
      }
      for (var i = 1; i < intervals.length; i++) {
        expect(intervals[i] > intervals[i - 1], isTrue,
            reason: 'interval $i: ${intervals[i]} vs ${intervals[i - 1]}');
      }
    });

    test('repeated lapses lower stability and predicted recall', () {
      var c = _newCard();
      var at = _t0;
      for (var i = 0; i < 4; i++) {
        c = _review(s, c, fsrs.Rating.good, at);
        at = c.due;
      }
      final probe = at.add(const Duration(days: 7));
      final stableS = c.stability!;
      final stableR = s.getCardRetrievability(c, currentDateTime: probe);

      for (var i = 0; i < 2; i++) {
        c = _review(s, c, fsrs.Rating.again, at);
        at = at.add(const Duration(days: 1));
      }
      expect(c.stability!, lessThan(stableS));
      expect(
          s.getCardRetrievability(c,
              currentDateTime: probe.add(const Duration(days: 2))),
          lessThan(stableR));
    });

    test('scheduling is deterministic with an injected clock and seeded RNG',
        () {
      List<DateTime> run() {
        final seeded = fsrs.Scheduler.customRandom(math.Random(42));
        var c = _newCard();
        var at = _t0;
        final out = <DateTime>[];
        for (var i = 0; i < 8; i++) {
          c = _review(seeded, c, fsrs.Rating.good, at);
          out.add(c.due);
          at = c.due;
        }
        return out;
      }

      expect(run(), run());
    });

    test('outputs stay in UTC', () {
      final c = _review(s, _newCard(), fsrs.Rating.good, _t0);
      expect(c.due.isUtc, isTrue);
      expect(c.lastReview!.isUtc, isTrue);
    });
  });
}
