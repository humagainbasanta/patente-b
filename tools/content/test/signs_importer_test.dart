import 'dart:convert';
import 'dart:io';

import 'package:content_tools/signs_importer.dart';
import 'package:test/test.dart';

void main() {
  test('cleanSignNameIt strips Wikimedia prefixes, Fig. numbers and extensions',
      () {
    expect(
      cleanSignNameIt('Italian traffic signs - curva a destra.svg'),
      'curva a destra',
    );
    expect(
      cleanSignNameIt('Italian traffic sign - fermata autobus.svg'),
      'fermata autobus',
    );
    expect(
      cleanSignNameIt('Fig. 45a - Limitazione di velocità.svg'),
      'Limitazione di velocità',
    );
    expect(
      cleanSignNameIt(
        'Italian traffic sign - autocarri in rallentamento (modello II 6-l).svg',
      ),
      'autocarri in rallentamento',
    );
  });

  test(
      'isOldSign filters historic 1959/1989/old signs while keeping modern ones',
      () {
    expect(
      isOldSign({
        'file': 'old.png',
        'title': 'Fig. 45a - Limitazione di velocità - 1959.svg',
      }),
      isTrue,
    );
    expect(
      isOldSign({
        'file': 'a.png',
        'title': 'Italian traffic sign - 1989 - inizio area pedonale.svg',
      }),
      isTrue,
    );
    expect(
      isOldSign({
        'file': 'curva_destra.png',
        'title': 'Italian traffic signs - curva a destra.svg',
        'description': 'Segnale di curva pericolosa a destra',
      }),
      isFalse,
    );
  });

  test(
      'parseSignFeedback applies last-line-wins per file (approve/reject/clear)',
      () {
    const jsonl = '''
{"file": "a.png", "decision": "approve"}
{"file": "b.png", "decision": "approve"}
{"file": "a.png", "decision": "reject"}
{"file": "c.png", "decision": "approve"}
{"file": "c.png", "decision": "clear"}
{"file": "d.png", "decision": "reject"}
{"file": "d.png", "decision": "approve"}
''';
    expect(parseSignFeedback(jsonl), {'b.png', 'd.png'});
  });

  test('matchSignQuizIds matches accent- and case-insensitively and caps at 30',
      () {
    final questions = [
      for (var i = 1; i <= 40; i++)
        {
          'id': 100 + i,
          'text':
              'Il segnale di limite massimo di velocita vale per tutti ($i).',
        },
      {'id': 999, 'text': 'Una domanda diversa senza quel nome.'},
    ];
    final ids = matchSignQuizIds('Limite massimo di velocità', questions);
    expect(ids.length, 30);
    expect(ids.first, 101);
    expect(ids.last, 130);
    expect(ids.contains(999), isFalse);
  });

  test(
      'importSigns imports only approved non-old signs, removes stale PNGs, and passes validation',
      () {
    final tmp = Directory.systemTemp.createTempSync('signs_import_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));

    final signsDir = Directory('${tmp.path}/source_signs')..createSync();
    Directory('${signsDir.path}/png').createSync();
    File('${signsDir.path}/png/curva_destra.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 1, 2, 3]);
    File('${signsDir.path}/png/old_1959.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 4, 5, 6]);
    File('${signsDir.path}/png/rejected.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 7, 8, 9]);

    File('${signsDir.path}/signs.json').writeAsStringSync(jsonEncode([
      {
        'file': 'curva_destra.png',
        'title': 'Italian traffic signs - curva a destra.svg',
        'kind': 'warning',
        'license': 'CC BY-SA 4.0',
        'author': 'Gigillo83',
        'source':
            'https://commons.wikimedia.org/wiki/File:Italian_traffic_signs_-_curva_a_destra.svg',
        'description': 'Curva a destra',
      },
      {
        'file': 'old_1959.png',
        'title': 'Fig. 104a - Pannello segnaletico - 1959.svg',
        'kind': 'warning',
        'license': 'Public domain',
        'author': 'MIT',
        'source': 'https://commons.wikimedia.org/wiki/File:old.svg',
      },
      {
        'file': 'rejected.png',
        'title': 'Italian traffic signs - dosso.svg',
        'kind': 'warning',
        'license': 'Public domain',
        'author': 'MIT',
        'source': 'https://commons.wikimedia.org/wiki/File:dosso.svg',
      },
    ]));

    final feedbackFile = File('${tmp.path}/feedback.jsonl')
      ..writeAsStringSync(
        '{"file":"curva_destra.png","decision":"approve"}\n'
        '{"file":"old_1959.png","decision":"approve"}\n'
        '{"file":"rejected.png","decision":"approve"}\n'
        '{"file":"rejected.png","decision":"reject"}\n',
      );

    final repo = Directory('${tmp.path}/repo')..createSync();
    File('${repo.path}/content/official/quiz_ab.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({
        'questions': [
          {
            'id': 42,
            'text':
                'Il segnale raffigurato preannuncia una curva a destra pericolosa.',
            'answer': true,
          },
        ],
      }));
    // Stale asset that should be cleaned up on re-run.
    File('${repo.path}/app/assets/signs/stale.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync([1, 2, 3]);

    final res = importSigns(
      repoRoot: repo.path,
      signsDir: signsDir.path,
      feedbackPath: feedbackFile.path,
      resizeWithSips: false,
    );

    expect(res.approvedCount, 1);
    expect(res.skippedOldCount, 1);
    expect(File('${repo.path}/app/assets/signs/curva_destra.png').existsSync(),
        isTrue);
    expect(
        File('${repo.path}/app/assets/signs/stale.png').existsSync(), isFalse);
    expect(res.signs.single['name_it'], 'curva a destra');
    expect(res.signs.single['quiz_ids'], [42]);
    expect(res.signs.single['license_url'],
        'https://creativecommons.org/licenses/by-sa/4.0/');
    expect(res.signs.single['review'], 'draft');

    final report = validateSigns(repo.path);
    expect(report.ok, isTrue, reason: 'Errors: ${report.errors}');
    expect(File('${repo.path}/docs/content/SIGNS.md').readAsStringSync(),
        contains('https://creativecommons.org/licenses/by-sa/4.0/'));
  });

  test(
      'validateSignsData rejects missing assets, invalid kind, and missing attribution',
      () {
    final report = validateSignsData(
      signsDoc: {
        'signs': [
          {
            'id': 'sig_bad',
            'file': 'missing.png',
            'kind': 'bogus_kind',
            'name_it': '',
            'license': '',
            'author': '',
            'source': '',
            'quiz_ids': [999],
          },
        ],
      },
      availableAssets: const {},
      officialQuestionIds: const {1, 2},
    );
    expect(report.ok, isFalse);
    expect(report.errors, anyElement(contains('name_it')));
    expect(report.errors, anyElement(contains('invalid kind')));
    expect(report.errors, anyElement(contains('missing asset')));
    expect(report.errors, anyElement(contains('missing license')));
    expect(report.errors, anyElement(contains('missing author')));
    expect(report.errors, anyElement(contains('missing source')));
    expect(report.errors, anyElement(contains('unknown official quiz_id')));
  });

  test(
      'importSigns prefers curated name_it and meanings from the source record',
      () {
    final tmp = Directory.systemTemp.createTempSync('signs_curated_test_');
    addTearDown(() => tmp.deleteSync(recursive: true));
    final signsDir = Directory('${tmp.path}/src')..createSync();
    Directory('${signsDir.path}/png').createSync();
    File('${signsDir.path}/png/stop.png')
        .writeAsBytesSync([0x89, 0x50, 0x4E, 0x47, 1]);
    File('${signsDir.path}/signs.json').writeAsStringSync(jsonEncode([
      {
        'file': 'stop.png',
        'title': 'Segnale stradale italiano - fermarsi e dare precedenza.svg',
        'kind': 'priority',
        'name_it': 'fermarsi e dare precedenza - stop',
        'meaning_en': 'STOP and give way',
        'meaning_ne': 'रोक्नुहोस् र बाटो दिनुहोस्',
        'license': 'Public domain',
        'author': 'MIT',
        'source': 'https://commons.wikimedia.org/wiki/File:stop.svg',
      },
    ]));
    final feedback = File('${tmp.path}/fb.jsonl')
      ..writeAsStringSync('{"file":"stop.png","decision":"approve"}\n');
    final repo = Directory('${tmp.path}/repo')..createSync();
    File('${repo.path}/content/official/quiz_ab.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({'questions': []}));

    final res = importSigns(
      repoRoot: repo.path,
      signsDir: signsDir.path,
      feedbackPath: feedback.path,
      resizeWithSips: false,
    );

    final sign = res.signs.single;
    expect(sign['name_it'], 'fermarsi e dare precedenza - stop');
    expect(sign['meaning_en'], 'STOP and give way');
    expect(sign['meaning_ne'], 'रोक्नुहोस् र बाटो दिनुहोस्');
  });

  test('extractOfficialRef normalizes DPR 495/1992 fig/modello/art references',
      () {
    expect(
      extractOfficialRef({
        'description':
            'Segnale di curva a destra (fig. II.35 art. 84 DPR 495/1992)',
      }),
      'Fig. II.35, Art. 84',
    );
    expect(
      extractOfficialRef({
        'description':
            "Pannello integrativo modello II 6/l dell'articolo 83 del Regolamento",
      }),
      'Mod. II.6/l, Art. 83',
    );
    expect(
      extractOfficialRef({
        'description': 'Segnale previsto come figura II 352',
      }),
      'Fig. II.352',
    );
    expect(
      extractOfficialRef({
        'description': 'Senso unico (Art. 135)',
      }),
      'Art. 135',
    );
    expect(
      extractOfficialRef({
        'description': 'Segnale generico senza riferimento normativo.',
      }),
      isNull,
    );
  });

  test(
      'validateSignsData accepts valid official_ref and rejects malformed values',
      () {
    final okReport = validateSignsData(
      signsDoc: {
        'signs': [
          {
            'id': 'sig_ok',
            'file': 'ok.png',
            'kind': 'warning',
            'name_it': 'Curva a destra',
            'license': 'Public domain',
            'author': 'MIT',
            'source': 'https://commons.wikimedia.org/',
            'official_ref': 'Fig. II.35, Art. 84',
            'quiz_ids': <int>[],
          },
        ],
      },
      availableAssets: const {'ok.png'},
    );
    expect(okReport.ok, isTrue, reason: '${okReport.errors}');

    final badReport = validateSignsData(
      signsDoc: {
        'signs': [
          {
            'id': 'sig_bad_ref',
            'file': 'ok.png',
            'kind': 'warning',
            'name_it': 'Curva a destra',
            'license': 'Public domain',
            'author': 'MIT',
            'source': 'https://commons.wikimedia.org/',
            'official_ref': 'fig 35 invalid',
            'quiz_ids': <int>[],
          },
        ],
      },
      availableAssets: const {'ok.png'},
    );
    expect(badReport.ok, isFalse);
    expect(badReport.errors, anyElement(contains('invalid official_ref')));
  });

  test(
      'matchSignQuizIds matches Patente B synonyms and temporary variants accent-insensitively',
      () {
    final questions = [
      {
        'id': 10,
        'chapter': 'Segnali di pericolo',
        'text':
            'Il segnale raffigurato preannuncia una curva pericolosa a destra.',
      },
      {
        'id': 20,
        'chapter': 'Segnali complementari; segnali temporanei e di cantiere',
        'text':
            'Il segnale di altri pericoli con fondo giallo riguarda un cantiere.',
      },
      {
        'id': 30,
        'chapter': 'Segnali di divieto',
        'text': 'Vieta il transito ai veicoli a trazione animale.',
      },
    ];
    expect(
      matchSignQuizIds('curva a destra', questions, kind: 'warning'),
      [10],
    );
    expect(
      matchSignQuizIds(
        'altri pericoli - provvisorio',
        questions,
        kind: 'temporary',
      ),
      [20],
    );
    expect(
      matchSignQuizIds(
        'divieto di transito alla trazione animale',
        questions,
        kind: 'prohibitory',
      ),
      [30],
    );
  });
}
