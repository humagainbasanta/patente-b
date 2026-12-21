// Deterministic grading rules from docs/LEARNING_ENGINE.md ("Objective
// grading"). No LLM, no edit-distance auto-pass.
import 'package:learning/learning.dart';
import 'package:test/test.dart';

GradeResult typed(
  String response,
  String expected, {
  List<String> aliases = const [],
  bool forgiveAccents = false,
  bool forgiveArticles = false,
  bool caseSensitive = false,
}) =>
    gradeTyped(
      TypedAnswerKey(
        accepted: [expected, ...aliases],
        policy: TypedPolicy(
          forgiveAccents: forgiveAccents,
          forgiveArticles: forgiveArticles,
          caseSensitive: caseSensitive,
        ),
      ),
      response,
    );

void main() {
  group('normaliseItalian', () {
    test('trims and collapses whitespace, including no-break spaces', () {
      expect(normaliseItalian('  la  strada \t'), 'la strada');
    });

    test('composes decomposed accents (NFC) for Italian vowels', () {
      expect(normaliseItalian('perché'), 'perché');
      expect(normaliseItalian('città'), 'città');
      expect(normaliseItalian('È'), 'è');
    });

    test('normalises apostrophe variants and space after apostrophe', () {
      for (final a in ['’', '‘', 'ʼ', '`', '´', '′']) {
        expect(normaliseItalian('l${a}auto'), "l'auto", reason: a);
      }
      expect(normaliseItalian("l' auto"), "l'auto");
    });

    test('case-folds unless case-sensitive', () {
      expect(normaliseItalian('La Strada'), 'la strada');
      expect(normaliseItalian('La Strada', caseSensitive: true), 'La Strada');
    });

    test('drops terminal sentence punctuation only', () {
      expect(normaliseItalian('Vero.'), 'vero');
      expect(normaliseItalian('a destra!'), 'a destra');
      expect(normaliseItalian("l'auto"), "l'auto");
    });
  });

  group('typed answers', () {
    test('exact match after normalisation is correct', () {
      final r = typed('  La  STRADA ', 'la strada');
      expect(r.grade, Grade.correct);
      expect(r.errors, isEmpty);
      expect(r.matchedAnswer, 'la strada');
    });

    test('explicit aliases are accepted', () {
      final r = typed("l'automobile", "l'auto", aliases: ["l'automobile"]);
      expect(r.grade, Grade.correct);
      expect(r.matchedAnswer, "l'automobile");
    });

    test('empty or whitespace response is skipped', () {
      expect(typed('', 'strada').grade, Grade.skipped);
      expect(typed('   ', 'strada').grade, Grade.skipped);
    });

    group('accents', () {
      test('missing accent is wrong by default and identified', () {
        final r = typed('citta', 'città');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.accent});
      });

      test('wrong accent direction is identified', () {
        final r = typed('perchè', 'perché');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.accent});
      });

      test('forgiven only where policy says so, still flagged', () {
        final r = typed('citta', 'città', forgiveAccents: true);
        expect(r.grade, Grade.correct);
        expect(r.errors, {ErrorCategory.accent});
      });

      test('never forgiven when it changes a protected word (e vs è)', () {
        final r = typed('la strada e libera', 'la strada è libera',
            forgiveAccents: true);
        expect(r.grade, Grade.incorrect);
        expect(r.errors, contains(ErrorCategory.accent));
      });
    });

    group('articles', () {
      test('wrong article is wrong by default and identified', () {
        final r = typed('il strada', 'la strada');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.article});
      });

      test('missing article is identified', () {
        final r = typed('strada', 'la strada');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.article});
      });

      test("elided article l' is handled", () {
        final r = typed('la auto', "l'auto");
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.article});
      });

      test('forgiven only where policy says so, still flagged', () {
        final r = typed('strada', 'la strada', forgiveArticles: true);
        expect(r.grade, Grade.correct);
        expect(r.errors, {ErrorCategory.article});
      });

      test('article and accent errors together', () {
        final r = typed('citta', 'la città',
            forgiveAccents: true, forgiveArticles: true);
        expect(r.grade, Grade.correct);
        expect(r.errors, {ErrorCategory.article, ErrorCategory.accent});
        expect(typed('citta', 'la città').grade, Grade.incorrect);
      });
    });

    group('negation and safety terms', () {
      test('dropping a negation is wrong and tagged, even when lenient', () {
        final r = typed(
            'è consentito il sorpasso', 'non è consentito il sorpasso',
            forgiveAccents: true, forgiveArticles: true);
        expect(r.grade, Grade.incorrect);
        expect(r.errors, contains(ErrorCategory.negation));
      });

      test('adding a negation is wrong and tagged', () {
        final r = typed('non è obbligatorio', 'è obbligatorio');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, contains(ErrorCategory.negation));
      });

      test('one-letter typo in a safety term never passes', () {
        final r = typed('vietat', 'vietato');
        expect(r.grade, Grade.incorrect);
        expect(r.errors, {ErrorCategory.spelling});
      });
    });

    test('a one-edit typo is diagnosed as spelling but never auto-passed', () {
      final r = typed('stada', 'strada');
      expect(r.grade, Grade.incorrect);
      expect(r.errors, {ErrorCategory.spelling});
    });

    test('an unrelated answer has no specific diagnosis', () {
      final r = typed('semaforo', 'strada');
      expect(r.grade, Grade.incorrect);
      expect(r.errors, {ErrorCategory.other});
      expect(r.matchedAnswer, isNull);
    });

    test('case-sensitive keys reject wrong case', () {
      expect(typed('roma', 'Roma', caseSensitive: true).grade, Grade.incorrect);
      expect(typed('Roma', 'Roma', caseSensitive: true).grade, Grade.correct);
    });

    test('a key with no accepted answers is rejected', () {
      expect(() => TypedAnswerKey(accepted: const []), throwsArgumentError);
    });
  });

  group('choice and true/false', () {
    final key =
        ChoiceKey(optionIds: const {'a', 'b', 'c'}, correctOptionId: 'b');

    test('exact option id', () {
      expect(gradeChoice(key, 'b').grade, Grade.correct);
      expect(gradeChoice(key, 'a').grade, Grade.incorrect);
      expect(gradeChoice(key, null).grade, Grade.skipped);
    });

    test('an option id outside the item is a programming error', () {
      expect(() => gradeChoice(key, 'z'), throwsArgumentError);
    });

    test('a key whose answer is not one of its options is rejected', () {
      expect(() => ChoiceKey(optionIds: const {'a'}, correctOptionId: 'b'),
          throwsArgumentError);
    });

    test('true/false compares booleans; unanswered is skipped', () {
      expect(gradeTrueFalse(true, true).grade, Grade.correct);
      expect(gradeTrueFalse(false, true).grade, Grade.incorrect);
      expect(gradeTrueFalse(false, null).grade, Grade.skipped);
    });
  });

  group('sentence order', () {
    final key = OrderKey(accepted: const [
      ['il', 'conducente', 'deve', 'fermarsi'],
      ['deve', 'fermarsi', 'il', 'conducente'],
    ]);

    test('any reviewed sequence is correct', () {
      expect(
          gradeOrder(key, const ['il', 'conducente', 'deve', 'fermarsi']).grade,
          Grade.correct);
      expect(
          gradeOrder(key, const ['deve', 'fermarsi', 'il', 'conducente']).grade,
          Grade.correct);
    });

    test('an unlisted permutation is wrong but flagged for content review', () {
      final r = gradeOrder(key, const ['il', 'conducente', 'fermarsi', 'deve']);
      expect(r.grade, Grade.incorrect);
      expect(r.errors, {ErrorCategory.wordOrder});
      expect(r.needsContentReview, isTrue);
    });

    test('different tokens are wrong and not flagged for review', () {
      final r = gradeOrder(key, const ['il', 'conducente', 'deve']);
      expect(r.grade, Grade.incorrect);
      expect(r.needsContentReview, isFalse);
    });

    test('empty response is skipped', () {
      expect(gradeOrder(key, const []).grade, Grade.skipped);
    });
  });
}
