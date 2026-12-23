import 'dart:convert';
import 'dart:io';

import 'package:content_tools/pack_builder.dart';
import 'package:test/test.dart';

final repo = Directory.current.parent.parent.path;

Map<String, Object?> clone(Map<String, Object?> m) =>
    jsonDecode(jsonEncode(m)) as Map<String, Object?>;

void main() {
  late Map<String, Object?> pack;
  setUp(() => pack = buildPack(repo, version: 'test'));

  test('the real Lesson 1 pack validates with no errors', () {
    final r = validatePack(pack);
    expect(r.errors, isEmpty, reason: r.errors.join('\n'));
    final lesson = (pack['lessons'] as List).first as Map;
    expect(lesson['id'], 'les_road_01');
    expect((lesson['concept_ids'] as List), hasLength(8));
  });

  test('draft content is reported, never silently approved', () {
    expect(pack['content_status'], 'draft');
    expect(validatePack(pack).warnings.any((w) => w.contains('status draft')),
        isTrue);
  });

  test('Lesson 1 images are present, hashed and used', () {
    final images = (pack['images'] as List).cast<Map<String, Object?>>();
    final lesson1Images = images
        .where((i) => (i['file'] as String).startsWith('media/lesson1/'))
        .toList();
    expect(lesson1Images, hasLength(8));
    expect(images.length, greaterThanOrEqualTo(8));
    final lesson1 = (pack['lessons'] as List).first as Map<String, Object?>;
    final lesson1ConceptIds = (lesson1['concept_ids'] as List).toSet();
    final concepts = (pack['concepts'] as List).cast<Map<String, Object?>>();
    expect(
      concepts
          .where((c) => lesson1ConceptIds.contains(c['id']))
          .every((c) => c['image'] != null),
      isTrue,
    );
    final steps = (lesson1['steps'] as List).cast<Map<String, Object?>>();
    expect(steps.where((s) => s['type'] == 'image_choice'), hasLength(4));
  });

  test('a changed image file is caught by its checksum', () {
    final tmp = Directory.systemTemp.createTempSync('pack');
    addTearDown(() => tmp.deleteSync(recursive: true));
    for (final e in Directory('$repo/content').listSync(recursive: true)) {
      final rel = e.path.substring('$repo/content'.length);
      if (e is Directory) {
        Directory('${tmp.path}/content$rel').createSync(recursive: true);
      }
      if (e is File) {
        File('${tmp.path}/content$rel')
          ..createSync(recursive: true)
          ..writeAsBytesSync(e.readAsBytesSync());
      }
    }
    File('${tmp.path}/content/media/lesson1/strada.webp').writeAsBytesSync([0]);
    expect(() => buildPack(tmp.path, version: 't'), throwsStateError);
  });

  test('encoded pack is stable JSON', () {
    expect(encodePack(pack), encodePack(buildPack(repo, version: 'test')));
  });

  group('rejects', () {
    Map<String, Object?> step(Map<String, Object?> p, String id) =>
        ((p['lessons'] as List).first['steps'] as List)
            .cast<Map<String, Object?>>()
            .firstWhere((s) => s['id'] == id);

    test('duplicate concept ids', () {
      final p = clone(pack);
      (p['concepts'] as List).add((p['concepts'] as List).first);
      expect(validatePack(p).errors.join(), contains('duplicate id'));
    });

    test('orphan concept references', () {
      final p = clone(pack);
      step(p, 'ex_voc_strada_meaning')['concept_id'] = 'voc_missing';
      expect(validatePack(p).errors.join(), contains('unknown concept'));
    });

    test('answer not among options', () {
      final p = clone(pack);
      (step(p, 'ex_voc_strada_meaning')['answer'] as Map)['correct_option_id'] =
          'nope';
      expect(validatePack(p).errors.join(), contains('invalid answer'));
    });

    test('typed key that cannot grade as correct', () {
      final p = clone(pack);
      (step(p, 'ex_voc_strada_typed')['answer'] as Map)['accepted'] =
          <String>[];
      expect(validatePack(p).ok, isFalse);
    });

    test('order sequence with different tokens', () {
      final p = clone(pack);
      (step(p, 'ex_order_strada')['answer'] as Map)['accepted'] = [
        ['La', 'strada', 'è', 'corta']
      ];
      expect(validatePack(p).errors.join(), contains('different tokens'));
    });

    test('image choice with an option missing its image', () {
      final p = clone(pack);
      ((step(p, 'ex_voc_corsia_image')['options'] as List)[1] as Map)
          .remove('image');
      expect(validatePack(p).errors.join(), contains('every option needs'));
    });

    test('image without alt text', () {
      final p = clone(pack);
      ((p['images'] as List).first as Map)['alt_text'] = {'en': 'x'};
      expect(validatePack(p).errors.join(), contains('alt text'));
    });

    test('visual exercise without an image asset', () {
      final p = clone(pack);
      step(p, 'ex_voc_strada_meaning')['type'] = 'image_choice';
      expect(
          validatePack(p).errors.join(), contains('without an approved image'));
    });

    test('missing English feedback', () {
      final p = clone(pack);
      step(p, 'ex_tf_corsia').remove('feedback');
      expect(validatePack(p).errors.join(), contains('feedback needs en'));
    });
  });

  group('official_quiz validation', () {
    test('bundled official A/B bank validates with 0 errors', () {
      final r = validateOfficialQuiz(repo);
      expect(r.errors, isEmpty, reason: r.errors.join('\n'));
    });

    test('rejects missing figure, invalid answer, and wrong chapter count', () {
      final quiz = jsonDecode(
        File('$repo/content/official/quiz_ab.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final chapters = jsonDecode(
        File('$repo/content/official/chapters.json').readAsStringSync(),
      ) as Map<String, Object?>;
      final figs = {
        for (final f in Directory('$repo/app/assets/official/figures')
            .listSync()
            .whereType<File>())
          f.uri.pathSegments.last,
      };

      // Missing figure
      final missingFigQuiz = clone(quiz);
      ((missingFigQuiz['questions'] as List).first as Map)['figure'] =
          'does_not_exist';
      expect(
        validateOfficialQuizData(
          quiz: missingFigQuiz,
          chaptersMeta: chapters,
          availableFigures: figs,
        ).errors.join(),
        contains('missing figure file does_not_exist.jpg'),
      );

      // Invalid answer (not 0/1/bool)
      final badAnswerQuiz = clone(quiz);
      ((badAnswerQuiz['questions'] as List).first as Map)['answer'] = 2;
      expect(
        validateOfficialQuizData(
          quiz: badAnswerQuiz,
          chaptersMeta: chapters,
          availableFigures: figs,
        ).errors.join(),
        contains('answer must be 0, 1, or bool'),
      );

      // Wrong chapter count (!= 25)
      final badChapters = clone(chapters);
      (badChapters['chapters'] as List).removeLast();
      expect(
        validateOfficialQuizData(
          quiz: quiz,
          chaptersMeta: badChapters,
          availableFigures: figs,
        ).errors.join(),
        contains('expected 25 chapters'),
      );
    });
  });

  group('official_explanations validation', () {
    test('missing explanations.json is valid (optional file)', () {
      final tmp = Directory.systemTemp.createTempSync('expl_missing_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final r = validateOfficialExplanations(tmp.path);
      expect(r.ok, isTrue);
      expect(r.warnings, isEmpty);
    });

    test('accepts valid explanations and rejects unknown ids or empty strings',
        () {
      final validReport = validateOfficialExplanationsData(
        explanations: {
          '101': {
            'why_it': 'Il segnale indica una curva pericolosa a destra.',
            'why_en': 'The sign warns of a dangerous right bend.',
            'why_ne': 'यो सङ्केतले दायाँतिरको खतरनाक घुम्ती जनाउँछ।',
            'review': 'draft',
          },
        },
        validQuestionIds: {101, 102},
      );
      expect(validReport.ok, isTrue, reason: validReport.errors.join('\n'));
      expect(validReport.warnings, hasLength(1));

      final badIdReport = validateOfficialExplanationsData(
        explanations: {
          '999999': {
            'why_it': 'a',
            'why_en': 'b',
            'why_ne': 'c',
            'review': 'draft',
          },
        },
        validQuestionIds: {101},
      );
      expect(badIdReport.ok, isFalse);
      expect(badIdReport.errors.single, contains('unknown question id'));

      final emptyFieldReport = validateOfficialExplanationsData(
        explanations: {
          '101': {
            'why_it': 'ok',
            'why_en': '   ',
            'why_ne': 'ok',
            'review': 'draft',
          },
        },
        validQuestionIds: {101},
      );
      expect(emptyFieldReport.ok, isFalse);
      expect(emptyFieldReport.errors.single, contains('why_en'));
    });

    test('why_ne is optional and summarised as one warning', () {
      final r = validateOfficialExplanationsData(
        explanations: {
          '101': {'why_it': 'a', 'why_en': 'b', 'review': 'draft'},
          '102': {
            'why_it': 'c',
            'why_en': 'd',
            'why_ne': ' ',
            'review': 'draft',
          },
        },
        validQuestionIds: {101, 102},
      );
      expect(r.ok, isTrue, reason: r.errors.join('\n'));
      expect(r.warnings, hasLength(2));
      expect(r.warnings.first, contains('2 without why_ne'));
      expect(r.warnings.last, contains('2 in review draft'));
    });
  });

  test('validateGlossaryData accepts good data and flags bad entries', () {
    final ok = validateGlossaryData({
      'forms': {
        'raffigurato': ['raffigurare', 'verb', 'depicted', 'past participle'],
      },
      'lemmas': {
        'raffigurare': {'pos': 'verb', 'en': 'to depict'},
      },
      'phrases': {
        'dare la precedenza': ['to give way', ''],
      },
    });
    expect(ok.ok, isTrue);
    final bad = validateGlossaryData({
      'forms': {
        'x': ['x', 'thing', '', ''],
      },
      'lemmas': {
        'x': {'pos': 'noun'},
      },
      'phrases': {
        'solo': ['alone'],
      },
    });
    expect(bad.errors.length, 4);
  });
}
