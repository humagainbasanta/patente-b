import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:learning/learning.dart';

import 'glossary_repository.dart';

/// The selected support text and whether English was used as a fallback.
class LocalizedText {
  const LocalizedText(this.text, {this.usedEnglishFallback = false});

  final String text;
  final bool usedEnglishFallback;
}

LocalizedText _localized(Map<String, String?> values, String locale) {
  final requested = values[locale]?.trim();
  if (requested != null && requested.isNotEmpty) {
    return LocalizedText(requested);
  }
  final english = values['en']?.trim();
  if (english != null && english.isNotEmpty) {
    return LocalizedText(english, usedEnglishFallback: locale != 'en');
  }
  throw FormatException('Missing English fallback for locale $locale');
}

class ContentConcept {
  ContentConcept._(Map<String, Object?> data)
    : id = _string(data, 'id'),
      lemmaIt = _string(data, 'lemma_it'),
      pos = _string(data, 'pos'),
      articleIt = data['article_it'] as String?,
      pluralIt = data['plural_it'] as String?,
      definitionIt = _string(data, 'definition_it'),
      exampleIt = _string(data, 'example_it'),
      exampleEn = data['example_en'] as String?,
      sourceIds = List.unmodifiable(
        _stringList(data['source_ids'], 'concept source_ids'),
      ),
      imageId = data['image'] as String?,
      status = _string(data, 'status'),
      _meanings = {
        'en': _string(data, 'meaning_en'),
        'ne': data['meaning_ne'] as String?,
      };

  /// Dictionary entry built from the official-question glossary (no lesson,
  /// picture or Italian definition; meaning and example come from the
  /// glossary).
  ContentConcept.glossary({
    required this.id,
    required this.lemmaIt,
    required this.pos,
    required String meaningEn,
    String? exampleIt,
  }) : articleIt = null,
       pluralIt = null,
       definitionIt = '',
       exampleIt = exampleIt ?? '',
       exampleEn = null,
       sourceIds = const ['official_question_glossary'],
       imageId = null,
       status = 'draft',
       _meanings = {'en': meaningEn, 'ne': null};

  final String id;
  final String lemmaIt;
  final String pos;
  final String? articleIt;
  final String? pluralIt;
  final String definitionIt;
  final String exampleIt;
  final String? exampleEn;
  final List<String> sourceIds;
  final String? imageId;
  final String status;
  final Map<String, String?> _meanings;

  /// Canonical Italian display string with article when present (e.g.
  /// `la strada`, `l'incrocio`).
  String get displayIt {
    final article = articleIt?.trim();
    if (article == null || article.isEmpty) return lemmaIt;
    if (article.endsWith("'") || article.endsWith('’')) {
      return '$article$lemmaIt';
    }
    return '$article $lemmaIt';
  }

  bool get isDraft => status != 'approved' && status != 'published';
  bool get isFromGlossary => sourceIds.contains('official_question_glossary');

  /// Word-type group used by the Dictionary filters and practice setup.
  WordCategory get category => switch (pos) {
    'noun' => WordCategory.noun,
    'verb' => WordCategory.verb,
    'adjective' || 'adj' => WordCategory.adjective,
    _ => WordCategory.other,
  };

  LocalizedText meaning(String supportLocale) =>
      _localized(_meanings, supportLocale);
}

/// Grammar groups learners can filter and practise by.
enum WordCategory { noun, verb, adjective, other }

class ContentImage {
  ContentImage._(Map<String, Object?> data)
    : id = _string(data, 'id'),
      conceptId = _string(data, 'concept_id'),
      assetPath = _assetPath(_string(data, 'file')),
      status = _string(data, 'review_status'),
      license = _string(data, 'license'),
      origin = _string(data, 'origin'),
      _altText = _strings(_object(data['alt_text'], 'image alt_text'));

  final String id;
  final String conceptId;
  final String assetPath;
  final String status;
  final String license;
  final String origin;
  final Map<String, String?> _altText;

  bool get isDraft => status != 'approved';
  LocalizedText altText(String supportLocale) =>
      _localized(_altText, supportLocale);
}

class ContentExercise {
  ContentExercise._(Map<String, Object?> data)
    : id = _string(data, 'id'),
      type = _string(data, 'type'),
      conceptId = _string(data, 'concept_id'),
      skill = _string(data, 'skill'),
      direction = _string(data, 'direction'),
      prompt = Map.unmodifiable(_object(data['prompt'], 'exercise prompt')),
      options = List<Map<String, Object?>>.unmodifiable(
        _objects(
          data['options'] ?? [],
          'exercise options',
        ).map((option) => Map<String, Object?>.unmodifiable(option)),
      ),
      answer = Map.unmodifiable(
        _object(data['answer'] ?? {}, 'exercise answer'),
      ),
      policy = Map.unmodifiable(
        _object(data['policy'] ?? {}, 'exercise policy'),
      ),
      tokens = List.unmodifiable(
        _stringList(data['tokens'] ?? [], 'exercise tokens'),
      ),
      _feedback = _strings(
        _object(data['feedback'] ?? {}, 'exercise feedback'),
      );

  final String id;
  final String type;
  final String conceptId;
  final String skill;
  final String direction;
  final Map<String, Object?> prompt;
  final List<Map<String, Object?>> options;
  final Map<String, Object?> answer;
  final Map<String, Object?> policy;
  final List<String> tokens;
  final Map<String, String?> _feedback;

  LocalizedText feedback(String supportLocale) =>
      _localized(_feedback, supportLocale);
}

class ContentLesson {
  ContentLesson._(Map<String, Object?> data)
    : id = _string(data, 'id'),
      order = (data['order'] as int?) ?? 0,
      topicId = data['topic_id'] as String?,
      status = _string(data, 'status'),
      conceptIds = List.unmodifiable(
        _stringList(data['concept_ids'], 'lesson concept_ids'),
      ),
      steps = List.unmodifiable(
        _objects(data['steps'], 'lesson steps').map(ContentExercise._),
      ),
      _titles = _strings(_object(data['title'], 'lesson title'));

  final String id;
  final int order;
  final String? topicId;
  final String status;
  final List<String> conceptIds;
  final List<ContentExercise> steps;
  final Map<String, String?> _titles;

  bool get isDraft => status != 'approved' && status != 'published';
  LocalizedText title(String supportLocale) =>
      _localized(_titles, supportLocale);
}

/// Immutable in-memory view of the bundled, validated content pack.
class ContentRepository {
  ContentRepository._(
    this.packId,
    this.version,
    this.contentStatus,
    this._concepts,
    this._lessons,
    this._images,
  );

  static const assetKey = 'assets/content/pack.json';

  final String packId;
  final String version;
  final String contentStatus;
  final Map<String, ContentConcept> _concepts;
  final Map<String, ContentLesson> _lessons;
  final Map<String, ContentImage> _images;

  bool get isDraft =>
      contentStatus != 'approved' && contentStatus != 'published';
  Iterable<ContentConcept> get concepts => _concepts.values;
  Iterable<ContentLesson> get lessons => _lessons.values;
  Iterable<ContentImage> get images => _images.values;

  static Future<ContentRepository> load({AssetBundle? bundle}) async {
    final source = await (bundle ?? rootBundle).loadString(assetKey);
    return fromJson(source);
  }

  static ContentRepository fromJson(String source) {
    final pack = _object(jsonDecode(source), 'pack');
    if (pack['format'] != 1) {
      throw FormatException(
        'Unsupported content pack format: ${pack['format']}',
      );
    }
    final status = _string(pack, 'content_status');
    if (!{'draft', 'approved', 'published'}.contains(status)) {
      throw FormatException('Unknown content status: $status');
    }
    final concepts = <String, ContentConcept>{};
    for (final data in _objects(pack['concepts'], 'concepts')) {
      final concept = ContentConcept._(data);
      if (concepts.containsKey(concept.id)) {
        throw FormatException('Duplicate concept ${concept.id}');
      }
      concepts[concept.id] = concept;
    }
    final images = <String, ContentImage>{};
    for (final data in _objects(pack['images'], 'images')) {
      final image = ContentImage._(data);
      if (images.containsKey(image.id)) {
        throw FormatException('Duplicate image ${image.id}');
      }
      images[image.id] = image;
    }
    final lessons = <String, ContentLesson>{};
    for (final data in _objects(pack['lessons'], 'lessons')) {
      final lesson = ContentLesson._(data);
      if (lessons.containsKey(lesson.id)) {
        throw FormatException('Duplicate lesson ${lesson.id}');
      }
      for (final id in lesson.conceptIds) {
        if (!concepts.containsKey(id)) {
          throw FormatException('Lesson ${lesson.id}: unknown concept $id');
        }
      }
      for (final step in lesson.steps) {
        if (!concepts.containsKey(step.conceptId)) {
          throw FormatException(
            'Exercise ${step.id}: unknown concept ${step.conceptId}',
          );
        }
      }
      lessons[lesson.id] = lesson;
    }
    for (final concept in concepts.values) {
      if (concept.imageId != null && !images.containsKey(concept.imageId)) {
        throw FormatException(
          'Concept ${concept.id}: unknown image ${concept.imageId}',
        );
      }
    }
    if (concepts.isEmpty || lessons.isEmpty) {
      throw const FormatException('Content pack needs concepts and lessons');
    }
    return ContentRepository._(
      _string(pack, 'pack_id'),
      _string(pack, 'version'),
      status,
      Map.unmodifiable(concepts),
      Map.unmodifiable(lessons),
      Map.unmodifiable(images),
    );
  }

  /// Returns a copy that also lists every base word of the official-question
  /// glossary not already covered by a curated concept (same lemma). Proper
  /// names, numbers, articles and single letters are left out.
  ContentRepository withGlossaryWords(Iterable<GlossaryLemma> lemmas) {
    final known = <String>{
      for (final c in _concepts.values)
        stripAccents(normaliseItalian(c.lemmaIt)),
    };
    final merged = Map<String, ContentConcept>.of(_concepts);
    for (final g in lemmas) {
      if (g.lemma.length < 2 || g.meaningEn.isEmpty) continue;
      if (const {'other', 'num', 'art'}.contains(g.pos)) continue;
      final key = stripAccents(normaliseItalian(g.lemma));
      if (!known.add(key)) continue;
      final id = 'gl_${key.replaceAll(RegExp('[^a-z0-9]+'), '_')}';
      if (merged.containsKey(id)) continue;
      merged[id] = ContentConcept.glossary(
        id: id,
        lemmaIt: g.lemma,
        pos: g.pos,
        meaningEn: g.meaningEn,
        exampleIt: g.exampleIt,
      );
    }
    return ContentRepository._(
      packId,
      version,
      contentStatus,
      Map.unmodifiable(merged),
      _lessons,
      _images,
    );
  }

  /// Finds the Dictionary entry for an Italian base word (curated concept
  /// first, then glossary entry).
  ContentConcept? conceptForLemma(String lemma) {
    final key = stripAccents(normaliseItalian(lemma));
    _lemmaIndex ??= {
      for (final c in _concepts.values.toList().reversed)
        stripAccents(normaliseItalian(c.lemmaIt)): c,
    };
    return _lemmaIndex![key];
  }

  Map<String, ContentConcept>? _lemmaIndex;

  ContentConcept? getConcept(String id) => _concepts[id];
  ContentLesson? getLesson(String id) => _lessons[id];
  ContentImage? getImage(String id) => _images[id];

  List<ContentConcept> search(String query, {String supportLocale = 'en'}) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return List.unmodifiable(_concepts.values);
    final rawNeedle = trimmed.toLowerCase();
    final normalisedNeedle = stripAccents(normaliseItalian(trimmed));
    return List.unmodifiable(
      _concepts.values.where((concept) {
        final itLemma = stripAccents(normaliseItalian(concept.lemmaIt));
        final itDisplay = stripAccents(normaliseItalian(concept.displayIt));
        final support = concept.meaning(supportLocale).text.toLowerCase();
        final english = concept.meaning('en').text.toLowerCase();
        return itLemma.contains(normalisedNeedle) ||
            itDisplay.contains(normalisedNeedle) ||
            support.contains(rawNeedle) ||
            english.contains(rawNeedle);
      }),
    );
  }
}

String _string(Map<String, Object?> object, String key) {
  final value = object[key];
  if (value is! String || value.trim().isEmpty) {
    throw FormatException('Missing $key');
  }
  return value;
}

Map<String, Object?> _object(Object? value, String where) {
  if (value is! Map) throw FormatException('$where must be an object');
  return Map<String, Object?>.from(value);
}

List<Map<String, Object?>> _objects(Object? value, String where) {
  if (value is! List) throw FormatException('$where must be a list');
  return value.map((item) => _object(item, where)).toList();
}

List<String> _stringList(Object? value, String where) {
  if (value is! List || value.any((item) => item is! String)) {
    throw FormatException('$where must be a list of strings');
  }
  return value.cast<String>();
}

Map<String, String?> _strings(Map<String, Object?> value) {
  return value.map((key, item) {
    if (item != null && item is! String) {
      throw FormatException('$key must be text');
    }
    return MapEntry(key, item as String?);
  });
}

String _assetPath(String path) {
  final parts = path.split('/');
  if (parts.first != 'media' ||
      parts.length < 3 ||
      parts.any((part) => part.isEmpty || part == '.' || part == '..') ||
      !RegExp(r'^[a-zA-Z0-9_./-]+$').hasMatch(path)) {
    throw FormatException('Unsafe image path: $path');
  }
  return 'assets/$path';
}
