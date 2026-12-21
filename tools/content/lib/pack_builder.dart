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
          'image': imageByConcept[v['id']]?['id'],
        }
    ],
    'lessons': lessons,
  };
}

String encodePack(Map<String, Object?> pack) =>
    '${const JsonEncoder.withIndent('  ').convert(pack)}\n';
