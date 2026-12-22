import 'dart:convert';
import 'dart:io';

import 'pack_builder.dart';
import 'sha256.dart';

class SignLessonGroupSpec {
  const SignLessonGroupSpec({
    required this.order,
    required this.lessonId,
    required this.kind,
    required this.titleIt,
    required this.titleEn,
    required this.titleNe,
  });

  final int order;
  final String lessonId;
  final String kind;
  final String titleIt;
  final String titleEn;
  final String titleNe;
}

/// The 9 ordered road-sign lessons for the final Learn chapter
/// (`Chapter · Segnali stradali / Road signs`, `AG-011F`).
const signLessonGroupSpecs = <SignLessonGroupSpec>[
  SignLessonGroupSpec(
    order: 1,
    lessonId: 'sign_les_01_pericolo',
    kind: 'warning',
    titleIt: 'Segnali di pericolo',
    titleEn: 'Warning signs',
    titleNe: 'खतराका सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 2,
    lessonId: 'sign_les_02_precedenza',
    kind: 'priority',
    titleIt: 'Segnali di precedenza',
    titleEn: 'Priority signs',
    titleNe: 'प्राथमिकताका सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 3,
    lessonId: 'sign_les_03_divieto',
    kind: 'prohibitory',
    titleIt: 'Segnali di divieto',
    titleEn: 'Prohibitory signs',
    titleNe: 'निषेधका सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 4,
    lessonId: 'sign_les_04_obbligo',
    kind: 'mandatory',
    titleIt: 'Segnali di obbligo',
    titleEn: 'Mandatory signs',
    titleNe: 'अनिवार्य सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 5,
    lessonId: 'sign_les_05_indicazione',
    kind: 'direction',
    titleIt: 'Segnali di indicazione',
    titleEn: 'Direction & information signs',
    titleNe: 'दिशा तथा सूचना सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 6,
    lessonId: 'sign_les_06_pannelli',
    kind: 'additional',
    titleIt: 'Pannelli integrativi',
    titleEn: 'Supplementary panels',
    titleNe: 'थप सूचना पाटीहरू',
  ),
  SignLessonGroupSpec(
    order: 7,
    lessonId: 'sign_les_07_lavori',
    kind: 'temporary',
    titleIt: 'Segnali di lavori',
    titleEn: 'Roadworks & temporary signs',
    titleNe: 'सडक मर्मत र अस्थायी सङ्केतहरू',
  ),
  SignLessonGroupSpec(
    order: 8,
    lessonId: 'sign_les_08_orizzontale',
    kind: 'markings',
    titleIt: 'Segnaletica orizzontale',
    titleEn: 'Road markings',
    titleNe: 'सडकको रेखाङ्कन',
  ),
  SignLessonGroupSpec(
    order: 9,
    lessonId: 'sign_les_09_semafori',
    kind: 'lights',
    titleIt: 'Semafori',
    titleEn: 'Traffic lights',
    titleNe: 'ट्राफिक बत्तीहरू',
  ),
];

const signLessonStepTypes = {
  'discover',
  'pick_name',
  'pick_sign',
  'listen_pick',
  'official_tf',
};

/// Deterministically builds the 9 Road-signs chapter lessons from
/// `content/signs/signs.json` and `content/official/quiz_ab.json`.
///
/// Selects the most exam-relevant signs first (signs with the most linked
/// `quiz_ids`, up to [maxSignsPerLesson] = 10 per group), groups them in
/// spaced mini-batches of 4 (discover -> pick_name -> pick_sign -> listen_pick),
/// and finishes each lesson with [officialQuestionsPerLesson] (3) official
/// Vero/Falso questions linked to those signs.
Map<String, Object?> buildSignLessonsData({
  required List<Map<String, Object?>> signs,
  required Set<int> validQuizIds,
  int maxSignsPerLesson = 10,
  int officialQuestionsPerLesson = 3,
}) {
  final byKind = <String, List<Map<String, Object?>>>{};
  for (final s in signs) {
    final kind = (s['kind'] as String?)?.trim() ?? '';
    if (kind.isEmpty) continue;
    (byKind[kind] ??= []).add(s);
  }

  final lessons = <Map<String, Object?>>[];
  for (final spec in signLessonGroupSpecs) {
    final groupSigns = List<Map<String, Object?>>.from(
      byKind[spec.kind] ?? const [],
    );
    if (groupSigns.isEmpty) continue;

    // Sort by exam relevance: most valid linked quiz_ids first, tie-break by id.
    int validQuizCount(Map<String, Object?> s) {
      final raw = (s['quiz_ids'] as List?) ?? const [];
      return raw.whereType<int>().where(validQuizIds.contains).length;
    }

    groupSigns.sort((a, b) {
      final byQuiz = validQuizCount(b).compareTo(validQuizCount(a));
      if (byQuiz != 0) return byQuiz;
      return (a['id'] as String).compareTo(b['id'] as String);
    });

    final selected = groupSigns.take(maxSignsPerLesson).toList();
    final distractorPool = groupSigns.length >= 4 ? groupSigns : signs;

    List<String> buildOptionSignIds(
      Map<String, Object?> target,
      int salt,
    ) {
      final targetId = target['id'] as String;
      final targetName = (target['name_it'] as String).trim().toLowerCase();
      final seenNames = <String>{targetName};
      final distractors = <String>[];

      // Rotate deterministically over distractorPool so options vary across steps.
      final n = distractorPool.length;
      final start = (salt * 3 + 1) % n;
      for (var offset = 0; offset < n && distractors.length < 3; offset++) {
        final cand = distractorPool[(start + offset) % n];
        final cid = cand['id'] as String;
        final cname = (cand['name_it'] as String).trim().toLowerCase();
        if (cid == targetId || !seenNames.add(cname)) continue;
        distractors.add(cid);
      }
      // Fallback if duplicate names left fewer than 3 distractors.
      for (var offset = 0; offset < n && distractors.length < 3; offset++) {
        final cand = distractorPool[(start + offset) % n];
        final cid = cand['id'] as String;
        if (cid == targetId || distractors.contains(cid)) continue;
        distractors.add(cid);
      }
      final all = [targetId, ...distractors];
      // Deterministic permutation based on salt so correct answer isn't always first.
      final shift = salt % all.length;
      return [
        for (var k = 0; k < all.length; k++) all[(k + shift) % all.length],
      ];
    }

    final steps = <Map<String, Object?>>[];
    const batchSize = 4;
    var stepCounter = 0;

    for (var bStart = 0; bStart < selected.length; bStart += batchSize) {
      final batch = selected.sublist(
        bStart,
        bStart + batchSize > selected.length
            ? selected.length
            : bStart + batchSize,
      );

      for (final s in batch) {
        final sid = s['id'] as String;
        steps.add({
          'id': '${spec.lessonId}_s${++stepCounter}_discover',
          'type': 'discover',
          'sign_id': sid,
        });
      }
      for (var i = 0; i < batch.length; i++) {
        final s = batch[i];
        final sid = s['id'] as String;
        steps.add({
          'id': '${spec.lessonId}_s${++stepCounter}_pick_name',
          'type': 'pick_name',
          'sign_id': sid,
          'option_sign_ids': buildOptionSignIds(s, stepCounter + i),
        });
      }
      for (var i = 0; i < batch.length; i++) {
        final s = batch[i];
        final sid = s['id'] as String;
        steps.add({
          'id': '${spec.lessonId}_s${++stepCounter}_pick_sign',
          'type': 'pick_sign',
          'sign_id': sid,
          'option_sign_ids': buildOptionSignIds(s, stepCounter + i + 7),
        });
      }
      for (var i = 0; i < batch.length; i++) {
        final s = batch[i];
        final sid = s['id'] as String;
        steps.add({
          'id': '${spec.lessonId}_s${++stepCounter}_listen_pick',
          'type': 'listen_pick',
          'sign_id': sid,
          'option_sign_ids': buildOptionSignIds(s, stepCounter + i + 13),
        });
      }
    }

    // Pick 3 distinct official Vero/Falso questions linked to the lesson's signs
    // (round-robin across signs for variety).
    final chosenQuizSteps = <(String, int)>[];
    final seenQuizIds = <int>{};
    for (var round = 0;
        round < 10 && chosenQuizSteps.length < officialQuestionsPerLesson;
        round++) {
      for (final s in selected) {
        if (chosenQuizSteps.length >= officialQuestionsPerLesson) break;
        final sid = s['id'] as String;
        final qids = ((s['quiz_ids'] as List?) ?? const [])
            .whereType<int>()
            .where(validQuizIds.contains)
            .toList();
        if (round < qids.length && seenQuizIds.add(qids[round])) {
          chosenQuizSteps.add((sid, qids[round]));
        }
      }
    }

    for (final (sid, qid) in chosenQuizSteps) {
      steps.add({
        'id': '${spec.lessonId}_s${++stepCounter}_tf_$qid',
        'type': 'official_tf',
        'sign_id': sid,
        'question_id': qid,
      });
    }

    lessons.add({
      'id': spec.lessonId,
      'order': spec.order,
      'kind': spec.kind,
      'title': {
        'it': spec.titleIt,
        'en': spec.titleEn,
        'ne': spec.titleNe,
      },
      'sign_ids': [for (final s in selected) s['id'] as String],
      'steps': steps,
    });
  }

  return {
    'format': 1,
    'chapter': {
      'id': 'unit_road_signs',
      'title_it': 'Segnali stradali',
      'title_en': 'Road signs',
      'title_ne': 'सडक सङ्केतहरू',
    },
    'lessons': lessons,
  };
}

String encodeSignLessons(Map<String, Object?> doc) =>
    '${const JsonEncoder.withIndent('  ').convert(doc)}\n';

/// Builds and writes `content/signs/sign_lessons.json` and
/// `app/assets/signs/sign_lessons.json` from `content/signs/signs.json` and
/// `content/official/quiz_ab.json`.
Map<String, Object?> generateSignLessons(String repoRoot) {
  final signsDoc = jsonDecode(
    File('$repoRoot/content/signs/signs.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final signs =
      ((signsDoc['signs'] as List?) ?? const []).cast<Map<String, Object?>>();

  final quizDoc = jsonDecode(
    File('$repoRoot/content/official/quiz_ab.json').readAsStringSync(),
  ) as Map<String, Object?>;
  final validQuizIds = <int>{
    for (final raw in (quizDoc['questions'] as List?) ?? const [])
      if (raw is Map && raw['id'] is int) raw['id'] as int,
  };

  final built = buildSignLessonsData(
    signs: signs,
    validQuizIds: validQuizIds,
  );
  final encoded = encodeSignLessons(built);
  File('$repoRoot/content/signs/sign_lessons.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(encoded);
  syncSignLessonsAsset(repoRoot);
  return built;
}

void syncSignLessonsAsset(String repoRoot) {
  final src = File('$repoRoot/content/signs/sign_lessons.json');
  if (!src.existsSync()) return;
  File('$repoRoot/app/assets/signs/sign_lessons.json')
    ..createSync(recursive: true)
    ..writeAsBytesSync(src.readAsBytesSync());
}

ValidationReport validateSignLessonsData({
  required Map<String, Object?> doc,
  required Set<String> validSignIds,
  required Set<int> validQuizIds,
}) {
  final r = ValidationReport();
  final lessons = (doc['lessons'] as List?) ?? const [];
  if (lessons.length != signLessonGroupSpecs.length) {
    r.errors.add(
      'sign_lessons: expected ${signLessonGroupSpecs.length} lessons, '
      'found ${lessons.length}',
    );
  }
  final seenLessonIds = <String>{};
  for (final raw in lessons) {
    if (raw is! Map<String, Object?>) {
      r.errors.add('sign_lessons: lesson must be an object');
      continue;
    }
    final lid = raw['id'] as String? ?? '?';
    if (!seenLessonIds.add(lid)) {
      r.errors.add('sign_lessons $lid: duplicate lesson id');
    }
    final signIds = ((raw['sign_ids'] as List?) ?? const []).cast<String>();
    if (signIds.length < 8 || signIds.length > 12) {
      r.errors.add(
        'sign_lessons $lid: expected 8-12 signs, found ${signIds.length}',
      );
    }
    for (final sid in signIds) {
      if (!validSignIds.contains(sid)) {
        r.errors.add('sign_lessons $lid: unknown sign_id "$sid"');
      }
    }
    final steps = (raw['steps'] as List?) ?? const [];
    var tfCount = 0;
    for (final rawStep in steps) {
      if (rawStep is! Map<String, Object?>) {
        r.errors.add('sign_lessons $lid: step must be an object');
        continue;
      }
      final sid = rawStep['sign_id'] as String?;
      final type = rawStep['type'] as String?;
      if (type == null || !signLessonStepTypes.contains(type)) {
        r.errors.add('sign_lessons $lid: invalid step type "$type"');
        continue;
      }
      if (sid == null || !validSignIds.contains(sid)) {
        r.errors.add('sign_lessons $lid: unknown step sign_id "$sid"');
      }
      if (type == 'pick_name' || type == 'pick_sign' || type == 'listen_pick') {
        final opts =
            ((rawStep['option_sign_ids'] as List?) ?? const []).cast<String>();
        if (opts.length < 2 || opts.toSet().length != opts.length) {
          r.errors.add('sign_lessons $lid: $type needs unique options');
        }
        if (sid != null && !opts.contains(sid)) {
          r.errors.add(
            'sign_lessons $lid: $type target "$sid" missing from options',
          );
        }
        for (final opt in opts) {
          if (!validSignIds.contains(opt)) {
            r.errors.add('sign_lessons $lid: unknown option sign_id "$opt"');
          }
        }
      } else if (type == 'official_tf') {
        tfCount++;
        final qid = rawStep['question_id'];
        if (qid is! int || !validQuizIds.contains(qid)) {
          r.errors.add(
            'sign_lessons $lid: unknown official_tf question_id "$qid"',
          );
        }
      }
    }
    if (tfCount < 3) {
      r.errors.add(
        'sign_lessons $lid: expected at least 3 official_tf steps, found $tfCount',
      );
    }
  }
  return r;
}

ValidationReport validateSignLessons(
  String repoRoot, {
  bool checkBundledCopy = true,
}) {
  final r = ValidationReport();
  final lessonsFile = File('$repoRoot/content/signs/sign_lessons.json');
  if (!lessonsFile.existsSync()) {
    r.errors.add('sign_lessons: missing content/signs/sign_lessons.json');
    return r;
  }
  final signsFile = File('$repoRoot/content/signs/signs.json');
  final quizFile = File('$repoRoot/content/official/quiz_ab.json');
  if (!signsFile.existsSync() || !quizFile.existsSync()) {
    r.errors.add('sign_lessons: missing signs.json or quiz_ab.json');
    return r;
  }

  final doc =
      jsonDecode(lessonsFile.readAsStringSync()) as Map<String, Object?>;
  final signsDoc =
      jsonDecode(signsFile.readAsStringSync()) as Map<String, Object?>;
  final validSignIds = <String>{
    for (final s in (signsDoc['signs'] as List?) ?? const [])
      if (s is Map && s['id'] is String) s['id'] as String,
  };
  final quizDoc =
      jsonDecode(quizFile.readAsStringSync()) as Map<String, Object?>;
  final validQuizIds = <int>{
    for (final q in (quizDoc['questions'] as List?) ?? const [])
      if (q is Map && q['id'] is int) q['id'] as int,
  };

  final dataReport = validateSignLessonsData(
    doc: doc,
    validSignIds: validSignIds,
    validQuizIds: validQuizIds,
  );
  r.errors.addAll(dataReport.errors);
  r.warnings.addAll(dataReport.warnings);

  if (checkBundledCopy) {
    final bundled = File('$repoRoot/app/assets/signs/sign_lessons.json');
    if (!bundled.existsSync()) {
      r.errors.add(
        'sign_lessons: missing bundled app/assets/signs/sign_lessons.json',
      );
    } else if (sha256Hex(lessonsFile.readAsBytesSync()) !=
        sha256Hex(bundled.readAsBytesSync())) {
      r.errors.add(
        'sign_lessons: app/assets/signs/sign_lessons.json differs from content/signs/sign_lessons.json',
      );
    }
  }
  return r;
}
