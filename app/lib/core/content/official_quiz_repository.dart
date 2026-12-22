import 'dart:convert';

import 'package:flutter/services.dart';

/// Metadata for one of the 25 official Ministry Patente A/B exam chapters.
class OfficialQuizChapter {
  const OfficialQuizChapter({
    required this.id,
    required this.order,
    required this.group,
    required this.sourceName,
    required this.titleIt,
    required this.titleEn,
    required this.titleNe,
    required this.review,
    required this.questionCount,
  });

  final String id;
  final int order;
  final String group;
  final String sourceName;
  final String titleIt;
  final String titleEn;
  final String titleNe;
  final String review;
  final int questionCount;

  bool get isSigns => group == 'signs';
  bool get isDraft => review != 'approved' && review != 'published';

  String title(String localeCode) => switch (localeCode) {
    'it' => titleIt,
    'ne' => titleNe.isNotEmpty ? titleNe : titleEn,
    _ => titleEn,
  };
}

/// One official Ministry Patente A/B Vero/Falso question (CC BY 3.0).
class OfficialQuizQuestion {
  const OfficialQuizQuestion({
    required this.id,
    required this.quesitoId,
    required this.chapterId,
    required this.chapterSourceName,
    required this.text,
    required this.answer,
    this.figure,
    this.page,
  });

  final int id;
  final int quesitoId;
  final String chapterId;
  final String chapterSourceName;
  final String text;
  final bool answer;
  final String? figure;
  final int? page;

  String get cardId => OfficialQuizRepository.cardIdForQuestion(id);

  String? get figureAssetPath =>
      figure == null ? null : OfficialQuizRepository.figureAssetPath(figure!);
}

/// Immutable in-memory view of the bundled official Ministry A/B quiz bank.
class OfficialQuizRepository {
  OfficialQuizRepository._(
    this._chaptersById,
    this._questionsById,
    this._questionsByChapter, {
    required this.source,
    required this.pdfSha256,
    required this.license,
    required this.attributionText,
    required this.chapters,
    required this.questions,
  });

  static const quizAssetKey = 'assets/official/quiz_ab.json';
  static const chaptersAssetKey = 'assets/official/chapters.json';
  static const attribution =
      'Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0';

  static String cardIdForQuestion(int questionId) => 'quiz_ab:$questionId';

  static int? questionIdFromCardId(String cardId) {
    if (!cardId.startsWith('quiz_ab:')) return null;
    return int.tryParse(cardId.substring('quiz_ab:'.length));
  }

  static String figureAssetPath(String figure) {
    final clean = figure.trim();
    if (clean.isEmpty ||
        clean.contains('/') ||
        clean.contains('..') ||
        !RegExp(r'^[a-zA-Z0-9_.-]+$').hasMatch(clean)) {
      throw FormatException('Unsafe official figure name: $figure');
    }
    final file = clean.endsWith('.jpg') ? clean : '$clean.jpg';
    return 'assets/official/figures/$file';
  }

  final String source;
  final String pdfSha256;
  final String license;
  final String attributionText;
  final List<OfficialQuizChapter> chapters;
  final List<OfficialQuizQuestion> questions;

  final Map<String, OfficialQuizChapter> _chaptersById;
  final Map<int, OfficialQuizQuestion> _questionsById;
  final Map<String, List<OfficialQuizQuestion>> _questionsByChapter;

  OfficialQuizChapter? getChapter(String id) => _chaptersById[id];
  OfficialQuizQuestion? getQuestion(int id) => _questionsById[id];
  List<OfficialQuizQuestion> questionsForChapter(String chapterId) =>
      _questionsByChapter[chapterId] ?? const [];

  static Future<OfficialQuizRepository> load({AssetBundle? bundle}) async {
    final b = bundle ?? rootBundle;
    final results = await Future.wait([
      b.loadString(quizAssetKey),
      b.loadString(chaptersAssetKey),
    ]);
    return fromJsonStrings(quizJson: results[0], chaptersJson: results[1]);
  }

  static OfficialQuizRepository fromJsonStrings({
    required String quizJson,
    required String chaptersJson,
  }) {
    final quizMap = Map<String, Object?>.from(jsonDecode(quizJson) as Map);
    final chaptersMap = Map<String, Object?>.from(
      jsonDecode(chaptersJson) as Map,
    );

    final rawChapters = (chaptersMap['chapters'] as List)
        .map((e) => Map<String, Object?>.from(e as Map))
        .toList();
    if (rawChapters.isEmpty) {
      throw const FormatException('Official quiz chapters cannot be empty');
    }

    final chapterMetaBySource = <String, Map<String, Object?>>{};
    for (final c in rawChapters) {
      final src = c['source_name'] as String?;
      if (src == null || src.isEmpty) {
        throw const FormatException('Official chapter missing source_name');
      }
      chapterMetaBySource[src] = c;
    }

    final rawQuestions = (quizMap['questions'] as List)
        .map((e) => Map<String, Object?>.from(e as Map))
        .toList();

    final questions = <OfficialQuizQuestion>[];
    final questionsById = <int, OfficialQuizQuestion>{};
    final questionsByChapter = <String, List<OfficialQuizQuestion>>{};

    for (final q in rawQuestions) {
      final id = q['id'] as int;
      final quesitoId = (q['quesito_id'] as int?) ?? 0;
      final sourceChapter = q['chapter'] as String;
      final chapterMeta = chapterMetaBySource[sourceChapter];
      if (chapterMeta == null) {
        throw FormatException('Unknown official chapter: $sourceChapter');
      }
      final chapterId = chapterMeta['id'] as String;
      final rawAnswer = q['answer'];
      final bool answer;
      if (rawAnswer is bool) {
        answer = rawAnswer;
      } else if (rawAnswer == 1) {
        answer = true;
      } else if (rawAnswer == 0) {
        answer = false;
      } else {
        throw FormatException('Invalid answer for question $id: $rawAnswer');
      }
      final figure = q['figure'] as String?;
      if (figure != null) {
        figureAssetPath(figure);
      }

      final question = OfficialQuizQuestion(
        id: id,
        quesitoId: quesitoId,
        chapterId: chapterId,
        chapterSourceName: sourceChapter,
        text: q['text'] as String,
        answer: answer,
        figure: figure,
        page: q['page'] as int?,
      );
      if (questionsById.containsKey(id)) {
        throw FormatException('Duplicate official question id $id');
      }
      questions.add(question);
      questionsById[id] = question;
      (questionsByChapter[chapterId] ??= []).add(question);
    }

    final chapters = <OfficialQuizChapter>[
      for (final c in rawChapters)
        OfficialQuizChapter(
          id: c['id'] as String,
          order: c['order'] as int,
          group: (c['group'] as String?) ?? 'rules',
          sourceName: c['source_name'] as String,
          titleIt: c['title_it'] as String,
          titleEn: c['title_en'] as String,
          titleNe: (c['title_ne'] as String?) ?? (c['title_en'] as String),
          review: (c['review'] as String?) ?? 'draft',
          questionCount:
              (questionsByChapter[c['id'] as String] ?? const []).length,
        ),
    ]..sort((a, b) => a.order.compareTo(b.order));

    final chaptersById = {for (final c in chapters) c.id: c};

    return OfficialQuizRepository._(
      Map.unmodifiable(chaptersById),
      Map.unmodifiable(questionsById),
      Map.unmodifiable(
        questionsByChapter.map(
          (k, v) => MapEntry(k, List<OfficialQuizQuestion>.unmodifiable(v)),
        ),
      ),
      source: (quizMap['source'] as String?) ?? 'MIT Patente A/B',
      pdfSha256: (quizMap['pdf_sha256'] as String?) ?? '',
      license: (chaptersMap['license'] as String?) ?? 'CC BY 3.0',
      attributionText: (chaptersMap['attribution'] as String?) ?? attribution,
      chapters: List.unmodifiable(chapters),
      questions: List.unmodifiable(questions),
    );
  }
}
