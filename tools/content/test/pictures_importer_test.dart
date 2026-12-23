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
      'importPictures writes approved matched JPEGs, removes stale PNGs, sets vocabulary image, preserves lesson1 media, and lists unmatched',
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

    // Seed a stale old PNG to verify the importer removes it.
    File('${repo.path}/app/assets/media/words/img_noun_veicolo.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);
    File('${repo.path}/content/media/words/img_noun_veicolo.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);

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
      File('${repo.path}/app/assets/media/words/img_noun_veicolo.jpg')
          .existsSync(),
      isTrue,
    );
    expect(
      File('${repo.path}/app/assets/media/words/img_noun_veicolo.png')
          .existsSync(),
      isFalse,
    );
    expect(
      File('${repo.path}/content/media/words/img_noun_veicolo.png')
          .existsSync(),
      isFalse,
    );
    expect(
      File('${repo.path}/app/assets/media/words/img_noun_ruota.jpg')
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
    final entries = (updatedManifest['images'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    expect(
      entries.map((m) => m['id']).toList(),
      ['img_voc_strada', 'img_noun_veicolo'],
    );
    expect(entries.last['file'], 'media/words/img_noun_veicolo.jpg');
    expect(entries.last['mime'], 'image/jpeg');

    expect(
      File('${repo.path}/docs/content/PICTURES.md').readAsStringSync(),
      contains('FLUX.2 klein 4B'),
    );
  });

  test(
      'importPictures keeps one picture per concept, preferring the declared image',
      () {
    final tmp = Directory.systemTemp.createTempSync('pictures_dupe_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final genDir = Directory('${tmp.path}/generated')..createSync();
    for (final id in ['img_noun_veicolo', 'img_verb_veicolo']) {
      File('${genDir.path}/$id.png').writeAsBytesSync([1, 2, 3, id.length]);
    }
    final imageList = File('${tmp.path}/image_list.json')
      ..writeAsStringSync(jsonEncode({
        'images': [
          for (final id in ['img_noun_veicolo', 'img_verb_veicolo'])
            {
              'id': id,
              'lemma': 'veicolo',
              'pos': 'noun',
              'meaning_en': 'vehicle',
              'file': '$id.png',
            },
        ],
      }));
    final feedback = File('${tmp.path}/feedback.jsonl')
      ..writeAsStringSync(
        '{"id":"img_noun_veicolo","round":0,"decision":"approve"}\n'
        '{"id":"img_verb_veicolo","round":0,"decision":"approve"}\n',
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
          'meaning_en': 'vehicle',
          'image': 'img_noun_veicolo',
        },
      ]));
    File('${repo.path}/content/media/manifest.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'images': []}));

    final res = importPictures(
      repoRoot: repo.path,
      generatedDir: genDir.path,
      imageListPath: imageList.path,
      feedbackPath: feedback.path,
      promptOverridesPath: overrides.path,
      resizeWithSips: false,
    );

    expect(res.matched.map((m) => m.imageId).toList(), ['img_noun_veicolo']);
    expect(res.unmatched.map((u) => u.imageId).toList(), ['img_verb_veicolo']);
    final vocab = jsonDecode(
      File('${repo.path}/content/seed/vocabulary.json').readAsStringSync(),
    ) as List<dynamic>;
    expect((vocab.single as Map<String, dynamic>)['image'], 'img_noun_veicolo');
  });

  group('validateWordPictureSizes and validateWordPictures', () {
    test('accepts files within 150 KB each and 40 MB total', () {
      final report = validateWordPictureSizes({
        'a.jpg': 35 * 1024,
        'b.jpg': wordPictureMaxFileBytes,
      });
      expect(report.ok, isTrue, reason: report.errors.join('\n'));
    });

    test('rejects a single picture exceeding 150 KB', () {
      final report = validateWordPictureSizes({
        'ok.jpg': 40 * 1024,
        'too_big.jpg': wordPictureMaxFileBytes + 1,
      });
      expect(report.ok, isFalse);
      expect(report.errors.single, contains('too_big.jpg'));
      expect(report.errors.single, contains('150 KB'));
    });

    test('rejects total word pictures exceeding 40 MB', () {
      final files = <String, int>{
        for (var i = 0; i < 400; i++) 'img_$i.jpg': 110 * 1024,
      };
      final report = validateWordPictureSizes(files);
      expect(report.ok, isFalse);
      expect(report.errors.single, contains('40 MB'));
    });

    test('real repo bundled word pictures pass size and checksum checks', () {
      final repoRoot = Directory.current.parent.parent.path;
      final report = validateWordPictures(repoRoot, checkBundledCopies: true);
      expect(report.ok, isTrue, reason: report.errors.join('\n'));
    });

    test('flags leftover unreferenced PNG files in words directory', () {
      final tmp = Directory.systemTemp.createTempSync('pictures_validate_');
      addTearDown(() => tmp.deleteSync(recursive: true));
      File('${tmp.path}/content/media/manifest.json')
        ..createSync(recursive: true)
        ..writeAsStringSync(jsonEncode({'images': <Object?>[]}));
      File('${tmp.path}/app/assets/media/words/stale.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync([1, 2, 3]);

      final report = validateWordPictures(tmp.path, checkBundledCopies: true);
      expect(report.ok, isFalse);
      expect(
        report.errors.join('\n'),
        contains('unreferenced file app/assets/media/words/stale.png'),
      );
    });
  });
}
