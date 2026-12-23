import 'dart:math';

import 'package:learning/learning.dart';

import '../../core/content/content_repository.dart';
import '../../core/content/official_quiz_repository.dart';

/// Progress summary for one official Ministry exam chapter.
class ChapterProgressStats {
  const ChapterProgressStats({
    required this.totalQuestions,
    required this.answeredCount,
    required this.correctCount,
  });

  final int totalQuestions;
  final int answeredCount;
  final int correctCount;

  /// Percentage of answered questions answered correctly on latest attempt
  /// (`0..100`), or `0` when none answered yet.
  int get correctPercent =>
      answeredCount == 0 ? 0 : ((correctCount * 100) / answeredCount).round();

  /// Fraction of chapter questions answered correctly (`0.0..1.0`).
  double get coverageFraction =>
      totalQuestions == 0 ? 0.0 : (correctCount / totalQuestions).clamp(0, 1);
}

/// Pure helpers for AG-010: matching Italian exam sentences against learned
/// vocabulary, soft "ready for questions" ranking, chapter stats, and balanced
/// 30-question exam sampling across the 25 Ministry chapters.
abstract final class ExamWordHelper {
  static final _wordSplit = RegExp(r"[^a-zàèéìòù]+");

  static String _norm(String raw) =>
      stripAccents(normaliseItalian(raw)).toLowerCase();

  /// Builds lookup variants for one [ContentConcept] (lemma, plural, and basic
  /// Italian adjective/noun inflection stems so e.g. `obbligatoria` matches
  /// `obbligatorio` and `veicoli` matches `veicolo`).
  static Set<String> _matchForms(ContentConcept concept) {
    final forms = <String>{};
    final lemma = _norm(concept.lemmaIt);
    if (lemma.isNotEmpty) forms.add(lemma);

    final plural = concept.pluralIt == null ? '' : _norm(concept.pluralIt!);
    if (plural.isNotEmpty) {
      // Strip leading plural article (`i `, `le `, `gli `).
      final parts = plural.split(' ');
      if (parts.length > 1 && {'i', 'le', 'gli'}.contains(parts.first)) {
        forms.add(parts.skip(1).join(' '));
      } else {
        forms.add(plural);
      }
    }

    // Adjective agreement variants (e.g. obbligatorio -> obbligatoria/i/e).
    if (concept.pos == 'adjective' &&
        !lemma.contains(' ') &&
        lemma.endsWith('o') &&
        lemma.length >= 4) {
      final stem = lemma.substring(0, lemma.length - 1);
      forms.addAll(['${stem}a', '${stem}i', '${stem}e']);
    }
    // Common single-word noun plural/gender fallback if pluralIt missing.
    if (concept.pos == 'noun' && !lemma.contains(' ') && lemma.length >= 4) {
      if (lemma.endsWith('o')) {
        forms.add('${lemma.substring(0, lemma.length - 1)}i');
      } else if (lemma.endsWith('a')) {
        forms.add('${lemma.substring(0, lemma.length - 1)}e');
      } else if (lemma.endsWith('e')) {
        forms.add('${lemma.substring(0, lemma.length - 1)}i');
      }
    }
    return forms;
  }

  /// Returns distinct vocabulary [ContentConcept]s appearing in [italianText],
  /// in order of first appearance in the sentence.
  static List<ContentConcept> findKnownWords(
    String italianText,
    Iterable<ContentConcept> vocabulary,
  ) {
    // Word help lists curated vocabulary only; glossary words are reached by
    // tapping them in the question itself.
    vocabulary = vocabulary.where((c) => !c.isFromGlossary);
    final normalizedText = _norm(italianText);
    if (normalizedText.isEmpty) return const [];
    final tokens = normalizedText
        .split(_wordSplit)
        .where((t) => t.isNotEmpty)
        .toList();
    final tokenSet = tokens.toSet();
    final paddedText = ' ${tokens.join(' ')} ';

    final matches = <(int, ContentConcept)>[];
    for (final concept in vocabulary) {
      int? firstPos;
      for (final form in _matchForms(concept)) {
        if (form.contains(' ')) {
          final idx = paddedText.indexOf(' $form ');
          if (idx >= 0 && (firstPos == null || idx < firstPos)) {
            firstPos = idx;
          }
        } else if (tokenSet.contains(form)) {
          final idx = paddedText.indexOf(' $form ');
          if (idx >= 0 && (firstPos == null || idx < firstPos)) {
            firstPos = idx;
          }
        }
      }
      if (firstPos != null) {
        matches.add((firstPos, concept));
      }
    }
    matches.sort((a, b) => a.$1.compareTo(b.$1));
    return [for (final m in matches) m.$2];
  }

  /// Soft "Ready for questions" ordering for chapter practice:
  /// 1. Prefers questions whose vocabulary words the learner has already studied
  ///    (highest count of studied words, then highest studied ratio).
  /// 2. Keeps unanswered questions ahead of already-mastered ones within the
  ///    same readiness bucket.
  /// 3. Questions with unknown words still remain in the returned list, just
  ///    placed later.
  static List<OfficialQuizQuestion> rankQuestionsByReadiness({
    required List<OfficialQuizQuestion> questions,
    required Iterable<ContentConcept> vocabulary,
    required Set<String> studiedConceptIds,
    Set<int> masteredQuestionIds = const {},
  }) {
    final vocabList = vocabulary.where((c) => !c.isFromGlossary).toList();
    final scored = <(OfficialQuizQuestion, int, double, int)>[];
    for (var i = 0; i < questions.length; i++) {
      final q = questions[i];
      final matched = findKnownWords(q.text, vocabList);
      final studiedMatches = matched
          .where((c) => studiedConceptIds.contains(c.id))
          .length;
      final tokenCount = _norm(q.text)
          .split(_wordSplit)
          .where((t) => t.length >= 3)
          .length;
      final ratio = tokenCount == 0 ? 0.0 : studiedMatches / tokenCount;
      final alreadyDone = masteredQuestionIds.contains(q.id) ? 1 : 0;
      scored.add((q, studiedMatches, ratio, alreadyDone));
    }

    scored.sort((a, b) {
      // Unmastered questions before mastered ones.
      final byDone = a.$4.compareTo(b.$4);
      if (byDone != 0) return byDone;
      // More studied vocabulary matches first (soft readiness gating).
      final byStudied = b.$2.compareTo(a.$2);
      if (byStudied != 0) return byStudied;
      // Higher ratio of known words next.
      final byRatio = b.$3.compareTo(a.$3);
      if (byRatio != 0) return byRatio;
      // Stable deterministic order by question ID.
      return a.$1.id.compareTo(b.$1.id);
    });
    return [for (final s in scored) s.$1];
  }

  /// Computes answered count and latest-attempt accuracy for [chapter].
  static ChapterProgressStats chapterStats({
    required OfficialQuizChapter chapter,
    required List<OfficialQuizQuestion> chapterQuestions,
    required Map<String, List<ReviewEvent>> eventsByCard,
  }) {
    var answered = 0;
    var correct = 0;
    for (final q in chapterQuestions) {
      final events = eventsByCard[q.cardId];
      if (events == null || events.isEmpty) continue;
      final attempts = effectiveAttempts(events);
      if (attempts.isEmpty) continue;
      answered++;
      if (attempts.last.independentCorrect) correct++;
    }
    return ChapterProgressStats(
      totalQuestions: chapter.questionCount,
      answeredCount: answered,
      correctCount: correct,
    );
  }

  /// Picks [count] (default 30) official questions spread evenly across all
  /// available chapters (at least 1 from each chapter when `count >= chapters`).
  static List<OfficialQuizQuestion> buildSimulationQuestions(
    OfficialQuizRepository repo, {
    int count = 30,
    Random? random,
  }) {
    final rng = random ?? Random();
    final buckets = <List<OfficialQuizQuestion>>[
      for (final ch in repo.chapters)
        if (repo.questionsForChapter(ch.id).isNotEmpty)
          (List<OfficialQuizQuestion>.from(repo.questionsForChapter(ch.id))
            ..shuffle(rng)),
    ]..shuffle(rng);

    final picked = <OfficialQuizQuestion>[];
    for (var round = 0; picked.length < count; round++) {
      var addedAny = false;
      for (final bucket in buckets) {
        if (round < bucket.length) {
          picked.add(bucket[round]);
          addedAny = true;
          if (picked.length >= count) break;
        }
      }
      if (!addedAny) break;
    }
    picked.shuffle(rng);
    return picked;
  }
}
