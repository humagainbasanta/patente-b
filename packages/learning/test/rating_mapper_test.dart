// Rating table from docs/LEARNING_ENGINE.md ("Separate confidence from
// correctness"). Every row and the listed edge cases have a test.
import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:learning/learning.dart';
import 'package:test/test.dart';

RatingDecision map(
  Grade grade, {
  Confidence? confidence,
  bool hint = false,
  bool revealed = false,
  AttemptMode mode = AttemptMode.retrieval,
  GradeSource source = GradeSource.objective,
}) =>
    mapRating(RetrievalAttempt(
      mode: mode,
      grade: grade,
      gradeSource: source,
      substantialHintUsed: hint,
      revealedBeforeRecall: revealed,
      confidence: confidence,
    ));

void main() {
  group('table rows', () {
    for (final c in [null, ...Confidence.values]) {
      test('wrong + ${c?.name ?? 'no rating'} -> Again', () {
        expect(map(Grade.incorrect, confidence: c).rating, Rating.again);
      });
      test('skipped + ${c?.name ?? 'no rating'} -> Again', () {
        expect(map(Grade.skipped, confidence: c).rating, Rating.again);
      });
      test('revealed before recall + ${c?.name ?? 'no rating'} -> Again', () {
        expect(
          map(Grade.correct, confidence: c, revealed: true).rating,
          Rating.again,
        );
      });
    }

    test('correct with substantial hint -> Again, assisted success logged', () {
      final d = map(Grade.correct, confidence: Confidence.knowWell, hint: true);
      expect(d.rating, Rating.again);
      expect(d.assistedSuccess, isTrue);
      expect(d.independentCorrect, isFalse);
    });

    test('correct independently + need to learn well -> Hard', () {
      expect(map(Grade.correct, confidence: Confidence.needToLearn).rating,
          Rating.hard);
    });

    test('correct independently + I understand this -> Good', () {
      expect(map(Grade.correct, confidence: Confidence.understand).rating,
          Rating.good);
    });

    test('correct independently + I know this well -> Easy', () {
      expect(map(Grade.correct, confidence: Confidence.knowWell).rating,
          Rating.easy);
    });

    test('correct independently, no rating (Continue) -> Good', () {
      final d = map(Grade.correct);
      expect(d.rating, Rating.good);
      expect(d.independentCorrect, isTrue);
      expect(d.assistedSuccess, isFalse);
    });
  });

  group('edge cases', () {
    test('wrong + Easy is still Again and flags a misconception', () {
      final d = map(Grade.incorrect, confidence: Confidence.knowWell);
      expect(d.rating, Rating.again);
      expect(d.highConfidenceError, isTrue);
      expect(d.recordedConfidence, Confidence.knowWell,
          reason: 'confidence is recorded even when overridden');
    });

    test('wrong + lower confidence is not a high-confidence error', () {
      expect(
        map(Grade.incorrect, confidence: Confidence.understand)
            .highConfidenceError,
        isFalse,
      );
      expect(map(Grade.incorrect).highConfidenceError, isFalse);
    });

    test('skipped is never a high-confidence error', () {
      expect(
        map(Grade.skipped, confidence: Confidence.knowWell).highConfidenceError,
        isFalse,
      );
    });

    test(
        'revealed-then-correct + Easy is not independent and not a misconception',
        () {
      final d =
          map(Grade.correct, confidence: Confidence.knowWell, revealed: true);
      expect(d.independentCorrect, isFalse);
      expect(d.assistedSuccess, isFalse);
      expect(d.highConfidenceError, isFalse);
    });

    test('hint + wrong is Again without assisted success', () {
      final d = map(Grade.incorrect, hint: true);
      expect(d.rating, Rating.again);
      expect(d.assistedSuccess, isFalse);
    });

    test('preview / discovery mode is never scheduled', () {
      for (final g in Grade.values) {
        final d = map(g,
            mode: AttemptMode.discovery, confidence: Confidence.knowWell);
        expect(d.rating, isNull, reason: g.name);
        expect(d.scheduled, isFalse);
        expect(d.independentCorrect, isFalse,
            reason: 'answer was visible; cannot count towards mastery');
        expect(d.recordedConfidence, Confidence.knowWell,
            reason: 'familiarity is still recorded');
      }
    });

    test('self-reported "I forgot" maps to Again', () {
      expect(
        map(Grade.incorrect,
                source: GradeSource.selfReported,
                confidence: Confidence.knowWell)
            .rating,
        Rating.again,
      );
    });

    test('self-reported recall follows the same confidence mapping', () {
      expect(
        map(Grade.correct,
                source: GradeSource.selfReported,
                confidence: Confidence.needToLearn)
            .rating,
        Rating.hard,
      );
    });

    test('decision is a pure function of the attempt', () {
      final a = map(Grade.correct, confidence: Confidence.understand);
      final b = map(Grade.correct, confidence: Confidence.understand);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
    });
  });

  group('fsrs adapter', () {
    test('domain ratings map 1:1 to fsrs ratings by value', () {
      expect(toFsrsRating(Rating.again), fsrs.Rating.again);
      expect(toFsrsRating(Rating.hard), fsrs.Rating.hard);
      expect(toFsrsRating(Rating.good), fsrs.Rating.good);
      expect(toFsrsRating(Rating.easy), fsrs.Rating.easy);
      for (final r in Rating.values) {
        expect(toFsrsRating(r).value, r.value);
      }
    });
  });
}
