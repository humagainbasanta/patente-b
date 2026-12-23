/// Content pack builder and validator (ADR 0001 "Content contract").
/// Validation errors block the build; warnings are reported (e.g. missing
/// Nepali text, which the app shows as a marked English fallback).
library;

import 'dart:convert';
import 'dart:io';

import 'package:learning/learning.dart';

import 'sha256.dart';

const packFormat = 1;
const exerciseTypes = {
  'discover',
  'choice',
  'image_choice',
  'listen_choice',
  'typed',
  'true_false',
  'order',
};
final _skills = {for (final s in Skill.values) s.name};
final _directions = {for (final d in Direction.values) d.name};

class ValidationReport {
  final errors = <String>[];
  final warnings = <String>[];
  bool get ok => errors.isEmpty;
}

Map<String, Object?> _obj(Object? v, String where, ValidationReport r) {
  if (v is Map<String, Object?>) return v;
  r.errors.add('$where: expected an object');
  return const {};
}

/// Validates a pack map in memory. Also proves every answer key is
/// self-consistent by grading it with the app's own deterministic grader.
ValidationReport validatePack(Map<String, Object?> pack) {
  final r = ValidationReport();
  final concepts = (pack['concepts'] as List?) ?? const [];
  final lessons = (pack['lessons'] as List?) ?? const [];
  final images = {
    for (final i in (pack['images'] as List?) ?? const [])
      (i as Map)['id'] as String: i
  };
  for (final i in images.values) {
    final m = i.cast<String, Object?>();
    final at = 'image ${m['id']}';
    final alt = (m['alt_text'] as Map?) ?? const {};
    if (alt['it'] == null || alt['en'] == null) {
      r.errors.add('$at: needs Italian and English alt text');
    }
    if (alt['ne'] == null) r.warnings.add('$at: alt text missing ne');
    for (final f in ['file', 'sha256', 'license', 'origin']) {
      if (m[f] == null) r.errors.add('$at: missing $f');
    }
    if (m['review_status'] != 'approved') {
      r.warnings.add('$at: review_status ${m['review_status']}');
    }
  }
  if (concepts.isEmpty) r.errors.add('pack: no concepts');
  if (lessons.isEmpty) r.errors.add('pack: no lessons');

  final conceptIds = <String>{};
  for (final c in concepts) {
    final m = _obj(c, 'concept', r);
    final id = m['id'];
    if (id is! String || !RegExp(r'^voc_[a-z0-9_]+$').hasMatch(id)) {
      r.errors.add('concept: bad id $id');
      continue;
    }
    if (!conceptIds.add(id)) r.errors.add('concept $id: duplicate id');
    for (final f in ['lemma_it', 'meaning_en', 'definition_it', 'example_it']) {
      if ((m[f] as String?)?.trim().isEmpty ?? true) {
        r.errors.add('concept $id: missing $f');
      }
    }
    if ((m['meaning_ne'] as String?)?.trim().isEmpty ?? true) {
      r.warnings.add('concept $id: missing meaning_ne');
    }
    final img = m['image'];
    if (img != null && !images.containsKey(img)) {
      r.errors.add('concept $id: image $img not in media manifest');
    }
    if (m['status'] != 'approved' && m['status'] != 'published') {
      r.warnings.add('concept $id: status ${m['status']} (shown as draft)');
    }
  }

  final exerciseIds = <String>{};
  final lessonIds = <String>{};
  for (final l in lessons) {
    final lm = _obj(l, 'lesson', r);
    final lid = lm['id'] as String? ?? '?';
    if (!lessonIds.add(lid)) r.errors.add('lesson $lid: duplicate id');
    final title = _obj(lm['title'], 'lesson $lid title', r);
    if (title['it'] == null || title['en'] == null) {
      r.errors.add('lesson $lid: title needs it and en');
    }
    for (final cid in (lm['concept_ids'] as List?) ?? const []) {
      if (!conceptIds.contains(cid)) {
        r.errors.add('lesson $lid: unknown concept $cid');
      }
    }
    for (final s in (lm['steps'] as List?) ?? const []) {
      _validateExercise(
          _obj(s, 'step', r), lid, conceptIds, images, exerciseIds, r);
    }
  }
  return r;
}

void _validateExercise(
  Map<String, Object?> e,
  String lid,
  Set<String> conceptIds,
  Map<String, Object?> images,
  Set<String> exerciseIds,
  ValidationReport r,
) {
  final id = e['id'] as String? ?? '?';
  final at = '$lid/$id';
  if (!exerciseIds.add(id)) r.errors.add('$at: duplicate exercise id');
  final type = e['type'];
  if (!exerciseTypes.contains(type)) {
    r.errors.add('$at: unknown type $type');
    return;
  }
  if (!conceptIds.contains(e['concept_id'])) {
    r.errors.add('$at: unknown concept ${e['concept_id']}');
  }
  if (!_skills.contains(e['skill'])) r.errors.add('$at: bad skill');
  if (!_directions.contains(e['direction'])) r.errors.add('$at: bad direction');
  final prompt = _obj(e['prompt'], '$at prompt', r);
  if (type != 'discover' &&
      type != 'order' &&
      type != 'typed' &&
      prompt['it'] == null &&
      prompt['audio_text_it'] == null &&
      prompt['image'] == null) {
    r.errors.add('$at: prompt has no Italian text, audio or image');
  }
  if (type != 'discover' && prompt['en'] == null) {
    r.errors.add('$at: prompt needs English instructions');
  }
  if (type != 'discover' && prompt['ne'] == null) {
    r.warnings.add('$at: prompt missing ne');
  }
  if (prompt['image'] != null && !images.containsKey(prompt['image'])) {
    r.errors.add('$at: visual exercise without an approved image asset');
  }
  if (type == 'image_choice') {
    final opts = (e['options'] as List?) ?? const [];
    if (opts.isEmpty ||
        opts.any((o) => !images.containsKey((o as Map)['image']))) {
      r.errors.add('$at: visual exercise without an approved image asset '
          '(every option needs one)');
    }
  }
  if (type != 'discover') {
    final fb = e['feedback'] as Map?;
    if (fb?['en'] == null) r.errors.add('$at: feedback needs en');
    if (fb?['ne'] == null) r.warnings.add('$at: feedback missing ne');
  }

  final answer = (e['answer'] as Map?)?.cast<String, Object?>() ?? const {};
  try {
    switch (type) {
      case 'choice' || 'listen_choice' || 'image_choice':
        final opts = ((e['options'] as List?) ?? const [])
            .map((o) => (o as Map)['id'] as String)
            .toList();
        if (opts.length < 2) r.errors.add('$at: needs ≥2 options');
        if (opts.toSet().length != opts.length) {
          r.errors.add('$at: duplicate option ids');
        }
        final key = ChoiceKey(
            optionIds: opts.toSet(),
            correctOptionId: answer['correct_option_id'] as String);
        if (gradeChoice(key, key.correctOptionId).grade != Grade.correct) {
          r.errors.add('$at: key does not grade as correct');
        }
      case 'typed':
        final accepted = (answer['accepted'] as List).cast<String>();
        final p = (e['policy'] as Map?) ?? const {};
        final key = TypedAnswerKey(
            accepted: accepted,
            policy: TypedPolicy(
              forgiveAccents: p['forgive_accents'] == true,
              forgiveArticles: p['forgive_articles'] == true,
            ));
        for (final a in accepted) {
          if (gradeTyped(key, a).grade != Grade.correct) {
            r.errors.add('$at: accepted "$a" does not grade as correct');
          }
        }
      case 'true_false':
        if (answer['value'] is! bool) r.errors.add('$at: value must be bool');
      case 'order':
        final tokens = ((e['tokens'] as List?) ?? const []).cast<String>();
        final seqs = (answer['accepted'] as List)
            .map((s) => (s as List).cast<String>())
            .toList();
        final key = OrderKey(accepted: seqs);
        for (final s in seqs) {
          if (([...s]..sort()).join('\u0000') !=
              ([...tokens]..sort()).join('\u0000')) {
            r.errors.add('$at: accepted sequence uses different tokens');
          }
          if (gradeOrder(key, s).grade != Grade.correct) {
            r.errors.add('$at: sequence does not grade as correct');
          }
        }
      case 'discover':
        break;
    }
  } on Object catch (err) {
    r.errors.add('$at: invalid answer ($err)');
  }
}

/// Reads sources under [repoRoot]/content and returns the pack map.
Map<String, Object?> buildPack(String repoRoot, {required String version}) {
  Object? read(String p) =>
      jsonDecode(File('$repoRoot/content/$p').readAsStringSync());
  final vocab =
      (read('seed/vocabulary.json') as List).cast<Map<String, Object?>>();
  final media = read('media/manifest.json') as Map<String, Object?>;
  final images = ((media['images'] as List?) ?? const [])
      .cast<Map<String, Object?>>()
      .where((i) =>
          i['review_status'] == 'approved' || i['review_status'] == 'draft')
      .toList();
  for (final i in images) {
    final f = File('$repoRoot/content/${i['file']}');
    if (!f.existsSync()) {
      throw StateError('image ${i['id']}: file ${i['file']} not found');
    }
    final digest = sha256Hex(f.readAsBytesSync());
    if (digest != i['sha256']) {
      throw StateError('image ${i['id']}: sha256 mismatch for ${i['file']}');
    }
  }
  final imageByConcept = {for (final i in images) i['concept_id']: i};
  final lessonFiles = Directory('$repoRoot/content/lessons')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.json'))
      .toList()
    ..sort((a, b) => a.path.compareTo(b.path));
  final lessons = [
    for (final f in lessonFiles)
      jsonDecode(f.readAsStringSync()) as Map<String, Object?>
  ]..sort((a, b) => (a['order'] as int).compareTo(b['order'] as int));

  return {
    'pack_id': 'core',
    'format': packFormat,
    'version': version,
    'content_status': 'draft',
    'locales': ['it', 'en', 'ne'],
    'images': images,
    'concepts': [
      for (final v in vocab)
        {
          ...v,
          'article_it': (v['article_it'] as String?)?.trim(),
          'image': v['image'] ?? imageByConcept[v['id']]?['id'],
        }
    ],
    'lessons': lessons,
  };
}

String encodePack(Map<String, Object?> pack) =>
    '${const JsonEncoder.withIndent('  ').convert(pack)}\n';

const officialChapterCount = 25;

/// Validates the official Ministry A/B quiz bank data in memory.
/// Checks:
/// - exactly [officialChapterCount] (25) chapters in both chapters and quiz;
/// - every question has unique int id, non-empty text, answer in {0, 1, bool};
/// - every non-null figure exists in [availableFigures];
/// - every chapter has it/en/ne titles and review status.
ValidationReport validateOfficialQuizData({
  required Map<String, Object?> quiz,
  required Map<String, Object?> chaptersMeta,
  required Set<String> availableFigures,
}) {
  final r = ValidationReport();
  final chaptersList = (chaptersMeta['chapters'] as List?) ?? const [];
  if (chaptersList.length != officialChapterCount) {
    r.errors.add(
      'official_quiz: expected $officialChapterCount chapters in chapters.json, '
      'found ${chaptersList.length}',
    );
  }

  final chapterBySource = <String, Map<String, Object?>>{};
  final chapterIds = <String>{};
  for (final raw in chaptersList) {
    final c = _obj(raw, 'official_quiz chapter', r);
    final id = c['id'] as String?;
    final source = c['source_name'] as String?;
    if (id == null || id.trim().isEmpty) {
      r.errors.add('official_quiz chapter: missing id');
    } else if (!chapterIds.add(id)) {
      r.errors.add('official_quiz chapter $id: duplicate id');
    }
    if (source == null || source.trim().isEmpty) {
      r.errors.add('official_quiz chapter $id: missing source_name');
    } else if (chapterBySource.containsKey(source)) {
      r.errors.add('official_quiz chapter: duplicate source_name "$source"');
    } else {
      chapterBySource[source] = c;
    }
    for (final f in ['title_it', 'title_en', 'title_ne']) {
      if ((c[f] as String?)?.trim().isEmpty ?? true) {
        r.errors.add('official_quiz chapter $id: missing $f');
      }
    }
    if (c['review'] == 'draft') {
      r.warnings.add('official_quiz chapter $id: ne title review draft');
    }
  }

  final questions = (quiz['questions'] as List?) ?? const [];
  if (questions.isEmpty) {
    r.errors.add('official_quiz: no questions');
    return r;
  }

  final seenQuestionIds = <int>{};
  final seenChapters = <String>{};
  for (var i = 0; i < questions.length; i++) {
    final q = _obj(questions[i], 'official_quiz question[$i]', r);
    final id = q['id'];
    if (id is! int) {
      r.errors.add('official_quiz question[$i]: id must be int');
    } else if (!seenQuestionIds.add(id)) {
      r.errors.add('official_quiz question $id: duplicate id');
    }
    final at = 'official_quiz question ${id ?? i}';
    final text = q['text'];
    if (text is! String || text.trim().isEmpty) {
      r.errors.add('$at: missing text');
    }
    final answer = q['answer'];
    final validAnswer = answer is bool || answer == 0 || answer == 1;
    if (!validAnswer) {
      r.errors.add('$at: answer must be 0, 1, or bool (got $answer)');
    }
    final chapter = q['chapter'];
    if (chapter is! String || !chapterBySource.containsKey(chapter)) {
      r.errors.add('$at: unknown chapter "$chapter"');
    } else {
      seenChapters.add(chapter);
    }
    final figure = q['figure'];
    if (figure != null) {
      if (figure is! String || figure.trim().isEmpty) {
        r.errors.add('$at: invalid figure "$figure"');
      } else {
        final stem = figure.endsWith('.jpg')
            ? figure.substring(0, figure.length - 4)
            : figure;
        if (!availableFigures.contains('$stem.jpg')) {
          r.errors.add('$at: missing figure file $stem.jpg');
        }
      }
    }
  }

  if (seenChapters.length != officialChapterCount) {
    r.errors.add(
      'official_quiz: expected $officialChapterCount chapters in quiz_ab.json, '
      'found ${seenChapters.length}',
    );
  }
  return r;
}

/// Validates `content/official/{quiz_ab,chapters}.json`, all bundled figures in
/// `app/assets/official/figures/`, and byte-identity of bundled JSON assets.
ValidationReport validateOfficialQuiz(String repoRoot,
    {bool checkBundledCopies = true}) {
  final quizFile = File('$repoRoot/content/official/quiz_ab.json');
  final chaptersFile = File('$repoRoot/content/official/chapters.json');
  final figuresDir = Directory('$repoRoot/app/assets/official/figures');
  final r = ValidationReport();
  if (!quizFile.existsSync()) {
    r.errors.add('official_quiz: missing content/official/quiz_ab.json');
  }
  if (!chaptersFile.existsSync()) {
    r.errors.add('official_quiz: missing content/official/chapters.json');
  }
  if (!figuresDir.existsSync()) {
    r.errors.add('official_quiz: missing app/assets/official/figures/');
  }
  if (!r.ok) return r;

  final availableFigures = {
    for (final f in figuresDir.listSync().whereType<File>())
      f.uri.pathSegments.last,
  };
  final quiz = jsonDecode(quizFile.readAsStringSync()) as Map<String, Object?>;
  final chaptersMeta =
      jsonDecode(chaptersFile.readAsStringSync()) as Map<String, Object?>;

  final dataReport = validateOfficialQuizData(
    quiz: quiz,
    chaptersMeta: chaptersMeta,
    availableFigures: availableFigures,
  );
  r.errors.addAll(dataReport.errors);
  r.warnings.addAll(dataReport.warnings);

  if (checkBundledCopies) {
    for (final name in ['quiz_ab.json', 'chapters.json']) {
      final src = File('$repoRoot/content/official/$name');
      final dst = File('$repoRoot/app/assets/official/$name');
      if (!dst.existsSync()) {
        r.errors
            .add('official_quiz: missing bundled app/assets/official/$name');
      } else if (sha256Hex(src.readAsBytesSync()) !=
          sha256Hex(dst.readAsBytesSync())) {
        r.errors.add(
          'official_quiz: app/assets/official/$name differs from content/official/$name',
        );
      }
    }
  }
  return r;
}

void syncOfficialQuizAssets(String repoRoot) {
  for (final name in ['quiz_ab.json', 'chapters.json']) {
    final src = File('$repoRoot/content/official/$name');
    final dst = File('$repoRoot/app/assets/official/$name');
    dst
      ..createSync(recursive: true)
      ..writeAsBytesSync(src.readAsBytesSync());
  }
  for (final name in ['glossary.json']) {
    final src = File('$repoRoot/content/official/$name');
    if (!src.existsSync()) continue;
    File('$repoRoot/app/assets/official/$name')
      ..createSync(recursive: true)
      ..writeAsBytesSync(src.readAsBytesSync());
  }
  final explSrc = File('$repoRoot/content/official/explanations.json');
  if (explSrc.existsSync()) {
    final explDst = File('$repoRoot/app/assets/official/explanations.json');
    explDst
      ..createSync(recursive: true)
      ..writeAsBytesSync(explSrc.readAsBytesSync());
  }
}

/// Validates optional `content/official/explanations.json` in memory:
/// - every key must parse as an integer question id present in [validQuestionIds];
/// - every entry must be a JSON object with non-empty `why_it` and `why_en`;
/// - `why_ne` is optional (the app falls back to English); entries without it
///   and entries still in `review: draft` are reported as one summary warning
///   each, so a full set of drafts does not flood the report.
ValidationReport validateOfficialExplanationsData({
  required Map<String, Object?> explanations,
  required Set<int> validQuestionIds,
}) {
  final r = ValidationReport();
  var missingNepali = 0;
  var drafts = 0;
  for (final entry in explanations.entries) {
    final rawKey = entry.key;
    final qid = int.tryParse(rawKey);
    if (qid == null || !validQuestionIds.contains(qid)) {
      r.errors.add('official_explanations: unknown question id "$rawKey"');
      continue;
    }
    final value = entry.value;
    if (value is! Map<String, Object?>) {
      r.errors.add('official_explanations $rawKey: expected an object');
      continue;
    }
    for (final field in ['why_it', 'why_en']) {
      final text = value[field];
      if (text is! String || text.trim().isEmpty) {
        r.errors.add(
          'official_explanations $rawKey: missing or empty "$field"',
        );
      }
    }
    final ne = value['why_ne'];
    if (ne != null && ne is! String) {
      r.errors.add('official_explanations $rawKey: "why_ne" must be a string');
    } else if (ne == null || (ne as String).trim().isEmpty) {
      missingNepali++;
    }
    if (value['review'] == 'draft') drafts++;
  }
  if (missingNepali > 0) {
    r.warnings.add(
      'official_explanations: $missingNepali without why_ne (English shown)',
    );
  }
  if (drafts > 0) {
    r.warnings.add('official_explanations: $drafts in review draft');
  }
  return r;
}

/// Validates optional `content/official/explanations.json` when present.
/// Missing file is valid (returns 0 errors, 0 warnings).
ValidationReport validateOfficialExplanations(
  String repoRoot, {
  bool checkBundledCopy = true,
}) {
  final explFile = File('$repoRoot/content/official/explanations.json');
  final r = ValidationReport();
  if (!explFile.existsSync()) return r;

  final quizFile = File('$repoRoot/content/official/quiz_ab.json');
  if (!quizFile.existsSync()) {
    r.errors
        .add('official_explanations: missing content/official/quiz_ab.json');
    return r;
  }

  final decoded = jsonDecode(explFile.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    r.errors.add(
      'official_explanations: top-level JSON must be an object keyed by question id',
    );
    return r;
  }

  final quiz = jsonDecode(quizFile.readAsStringSync()) as Map<String, Object?>;
  final validIds = <int>{
    for (final raw in (quiz['questions'] as List?) ?? const [])
      if (raw is Map && raw['id'] is int) raw['id'] as int,
  };

  final dataReport = validateOfficialExplanationsData(
    explanations: decoded,
    validQuestionIds: validIds,
  );
  r.errors.addAll(dataReport.errors);
  r.warnings.addAll(dataReport.warnings);

  if (checkBundledCopy) {
    final bundled = File('$repoRoot/app/assets/official/explanations.json');
    if (!bundled.existsSync()) {
      r.errors.add(
        'official_explanations: missing bundled app/assets/official/explanations.json',
      );
    } else if (sha256Hex(explFile.readAsBytesSync()) !=
        sha256Hex(bundled.readAsBytesSync())) {
      r.errors.add(
        'official_explanations: app/assets/official/explanations.json differs from content/official/explanations.json',
      );
    }
  }
  return r;
}

const _glossaryPos = {
  'noun',
  'verb',
  'adjective',
  'adverb',
  'prep',
  'art',
  'pron',
  'conj',
  'num',
  'other',
};

/// Validates the tap-a-word glossary data in memory: every form is
/// `[lemma, pos, meaning_en, note]` with a known word type and a non-empty
/// meaning, every lemma entry has a meaning, and every phrase has at least
/// two words and a meaning.
ValidationReport validateGlossaryData(Map<String, Object?> glossary) {
  final r = ValidationReport();
  final forms = glossary['forms'];
  if (forms is! Map || forms.isEmpty) {
    r.errors.add('glossary: forms must be a non-empty object');
    return r;
  }
  for (final e in forms.entries) {
    final v = e.value;
    if (v is! List || v.length != 4 || v.any((x) => x is! String)) {
      r.errors.add('glossary: form "${e.key}" must be [lemma, pos, en, note]');
      continue;
    }
    if ((v[0] as String).trim().isEmpty || (v[2] as String).trim().isEmpty) {
      r.errors.add('glossary: form "${e.key}" needs a lemma and meaning');
    }
    if (!_glossaryPos.contains(v[1])) {
      r.errors.add('glossary: form "${e.key}" has unknown pos "${v[1]}"');
    }
  }
  final lemmas = glossary['lemmas'];
  if (lemmas is! Map) {
    r.errors.add('glossary: lemmas must be an object');
  } else {
    for (final e in lemmas.entries) {
      final v = e.value;
      if (v is! Map || (v['en'] as String?)?.trim().isEmpty != false) {
        r.errors.add('glossary: lemma "${e.key}" needs an English meaning');
      }
    }
  }
  final phrases = glossary['phrases'];
  if (phrases is Map) {
    for (final e in phrases.entries) {
      final v = e.value;
      if (!e.key.toString().contains(' ') ||
          v is! List ||
          v.isEmpty ||
          (v.first as String?)?.trim().isEmpty != false) {
        r.errors
            .add('glossary: phrase "${e.key}" needs 2+ words and a meaning');
      }
    }
  }
  return r;
}

/// Validates optional `content/official/glossary.json` and its bundled copy.
ValidationReport validateGlossary(String repoRoot,
    {bool checkBundledCopy = true}) {
  final src = File('$repoRoot/content/official/glossary.json');
  final r = ValidationReport();
  if (!src.existsSync()) return r;
  final decoded = jsonDecode(src.readAsStringSync());
  if (decoded is! Map<String, Object?>) {
    r.errors.add('glossary: top-level JSON must be an object');
    return r;
  }
  final data = validateGlossaryData(decoded);
  r.errors.addAll(data.errors);
  r.warnings.addAll(data.warnings);
  if (checkBundledCopy) {
    final bundled = File('$repoRoot/app/assets/official/glossary.json');
    if (!bundled.existsSync() ||
        sha256Hex(src.readAsBytesSync()) !=
            sha256Hex(bundled.readAsBytesSync())) {
      r.errors.add(
        'glossary: app/assets/official/glossary.json missing or differs from content/official/glossary.json',
      );
    }
  }
  return r;
}
