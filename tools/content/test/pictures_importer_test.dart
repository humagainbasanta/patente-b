import 'dart:convert';
import 'dart:io';

import 'package:content_tools/pictures_importer.dart';
import 'package:test/test.dart';

void main() {
  test('normalizeLemmaKey strips leading Italian articles', () {
    expect(normalizeLemmaKey('il veicolo'), 'veicolo');
    expect(normalizeLemmaKey("l'autostrada"), 'autostrada');
    expect(normalizeLemmaKey('la strada'), 'strada');
    expect(normalizeLemmaKey('gli specchietti'), 'specchietti');
    expect(normalizeLemmaKey('svoltare'), 'svoltare');
  });

  test(
      'parseApprovedPictureIds respects current round from prompt_overrides and last-line-wins',
      () {
    const feedback = '''
{"id": "img_a", "round": 0, "decision": "approve"}
{"id": "img_b", "round": 0, "decision": "approve"}
{"id": "img_b", "round": 0, "decision": "reject"}
{"id": "img_c", "round": 0, "decision": "approve"}
{"id": "img_c", "round": 1, "decision": "reject"}
{"id": "img_d", "round": 0, "decision": "reject"}
{"id": "img_d", "round": 1, "decision": "approve"}
''';
    final overrides = <String, Object?>{
      'img_c': {'round': 1},
      'img_d': {'round': 1},
    };
    expect(
      parseApprovedPictureIds(
        feedbackJsonl: feedback,
        promptOverrides: overrides,
      ),
      {'img_a', 'img_d'},
    );
  });

  test(
      'importPictures copies approved matched PNGs, sets vocabulary image, preserves lesson1 media, and lists unmatched',
      () {
    final tmp = Directory.systemTemp.createTempSync('pictures_import_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final genDir = Directory('${tmp.path}/generated')..createSync();
    File('${genDir.path}/img_noun_veicolo.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 1, 2, 3, 4]);
    File('${genDir.path}/img_noun_ruota.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 5, 6, 7, 8]);

    final imageList = File('${tmp.path}/image_list.json')
      ..writeAsStringSync(jsonEncode({
        'images': [
          {
            'id': 'img_noun_veicolo',
            'lemma': 'il veicolo',
            'pos': 'noun',
            'meaning_en': 'vehicle',
            'file': 'img_noun_veicolo.png',
          },
          {
            'id': 'img_noun_ruota',
            'lemma': 'ruota',
            'pos': 'noun',
            'meaning_en': 'wheel',
            'file': 'img_noun_ruota.png',
          },
        ],
      }));
    final feedback = File('${tmp.path}/feedback.jsonl')
      ..writeAsStringSync(
        '{"id":"img_noun_veicolo","round":0,"decision":"approve"}\n'
        '{"id":"img_noun_ruota","round":0,"decision":"approve"}\n',
      );
    final overrides = File('${tmp.path}/prompt_overrides.json')
      ..writeAsStringSync('{}');

    final repo = Directory('${tmp.path}/repo')..createSync();
    File('${repo.path}/content/seed/vocabulary.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode([
        {
          'id': 'voc_veicolo',
          'lemma_it': 'veicolo',
          'pos': 'noun',
          'article_it': 'il',
          'meaning_en': 'vehicle',
          'meaning_ne': 'सवारी साधन',
          'definition_it': 'Mezzo di trasporto.',
          'example_it': 'Il veicolo è fermo.',
        },
      ]));
    File('${repo.path}/content/media/manifest.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({
        'images': [
          {
            'id': 'img_voc_strada',
            'concept_id': 'voc_strada',
            'file': 'media/lesson1/strada.webp',
          },
        ],
      }));

    final res = importPictures(
      repoRoot: repo.path,
      generatedDir: genDir.path,
      imageListPath: imageList.path,
      feedbackPath: feedback.path,
      promptOverridesPath: overrides.path,
      resizeWithSips: false,
    );

    expect(res.matched.map((m) => m.conceptId).toList(), ['voc_veicolo']);
    expect(res.unmatched.map((u) => u.imageId).toList(), ['img_noun_ruota']);
    expect(
      File('${repo.path}/app/assets/media/words/img_noun_veicolo.png')
          .existsSync(),
      isTrue,
    );
    expect(
      File('${repo.path}/app/assets/media/words/img_noun_ruota.png')
          .existsSync(),
      isFalse,
    );

    final updatedVocab = jsonDecode(
      File('${repo.path}/content/seed/vocabulary.json').readAsStringSync(),
    ) as List<dynamic>;
    expect(
      (updatedVocab.single as Map<String, dynamic>)['image'],
      'img_noun_veicolo',
    );

    final updatedManifest = jsonDecode(
      File('${repo.path}/content/media/manifest.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final ids = (updatedManifest['images'] as List<dynamic>)
        .cast<Map<String, dynamic>>()
        .map((m) => m['id'])
        .toList();
    expect(ids, ['img_voc_strada', 'img_noun_veicolo']);

    expect(
      File('${repo.path}/docs/content/PICTURES.md').readAsStringSync(),
      contains('FLUX.2 klein 4B'),
    );
  });
}
