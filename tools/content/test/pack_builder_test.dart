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
}
