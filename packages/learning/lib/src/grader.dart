/// Deterministic grader (docs/LEARNING_ENGINE.md, "Objective grading").
/// No LLM and no edit-distance auto-pass: near misses are diagnosed for
/// feedback but never marked correct.
library;

import 'package:meta/meta.dart';

import 'normalise.dart';
import 'rating.dart';

/// Diagnosed error categories the grader can identify on its own. Content
/// tags such as gender, plural or rule misconception come from reviewed
/// distractor metadata, not from the grader.
enum ErrorCategory { article, accent, spelling, negation, wordOrder, other }

@immutable
class GradeResult {
  const GradeResult(
    this.grade, {
    this.errors = const {},
    this.matchedAnswer,
    this.needsContentReview = false,
  });

  final Grade grade;

  /// Diagnosis. May be non-empty for a correct answer when the item's
  /// policy forgave an accent or article error, so feedback can still show it.
  final Set<ErrorCategory> errors;

  /// The normalised accepted answer the response matched, if correct.
  final String? matchedAnswer;

  /// The response may be a valid alternative the content does not list yet.
  final bool needsContentReview;

  @override
  String toString() => 'GradeResult($grade, errors: $errors, '
      'matched: $matchedAnswer, review: $needsContentReview)';
}

// ---------------------------------------------------------------- choice

@immutable
class ChoiceKey {
  ChoiceKey({required this.optionIds, required this.correctOptionId}) {
    if (!optionIds.contains(correctOptionId)) {
      throw ArgumentError.value(
          correctOptionId, 'correctOptionId', 'is not one of optionIds');
    }
  }

  final Set<String> optionIds;
  final String correctOptionId;
}

/// Exact option ID comparison. `null` means unanswered.
GradeResult gradeChoice(ChoiceKey key, String? selectedOptionId) {
  if (selectedOptionId == null) return const GradeResult(Grade.skipped);
  if (!key.optionIds.contains(selectedOptionId)) {
    throw ArgumentError.value(
        selectedOptionId, 'selectedOptionId', 'is not an option of this item');
  }
  return selectedOptionId == key.correctOptionId
      ? GradeResult(Grade.correct, matchedAnswer: key.correctOptionId)
      : const GradeResult(Grade.incorrect, errors: {ErrorCategory.other});
}

/// Vero/Falso. `null` means unanswered; whether unanswered counts as wrong
/// in an exam is scoring policy (LRN-006), not grading.
GradeResult gradeTrueFalse(bool expected, bool? response) {
  if (response == null) return const GradeResult(Grade.skipped);
  return response == expected
      ? GradeResult(Grade.correct, matchedAnswer: '$expected')
      : const GradeResult(Grade.incorrect, errors: {ErrorCategory.other});
}

// ----------------------------------------------------------------- typed

/// Leniency is opt-in per item. If the item targets the article or the
/// spelling, leave the matching flag false.
@immutable
class TypedPolicy {
  const TypedPolicy({
    this.forgiveAccents = false,
    this.forgiveArticles = false,
    this.caseSensitive = false,
  });

  final bool forgiveAccents;
  final bool forgiveArticles;
  final bool caseSensitive;
}

@immutable
class TypedAnswerKey {
  TypedAnswerKey({required this.accepted, this.policy = const TypedPolicy()}) {
    if (accepted.isEmpty) {
      throw ArgumentError.value(accepted, 'accepted', 'must not be empty');
    }
  }

  /// Canonical answer first, then reviewed aliases.
  final List<String> accepted;
  final TypedPolicy policy;
}

const _articles = {'il', 'lo', 'la', 'i', 'gli', 'le', 'un', 'uno', 'una'};
const _elidedArticles = ["l'", "un'"];

/// Negation and prohibition words: adding or removing one flips meaning.
const _negations = {
  'non', 'né', 'mai', 'nessuno', 'nessuna', 'nessun', 'niente', 'nulla', //
  'senza',
};

/// Words whose accent alone changes meaning (è/e, sì/si, là/la ...).
/// An accent error on one of them is never forgiven.
const _accentSensitive = {'è', 'é', 'sì', 'là', 'lì', 'dà', 'né', 'sé', 'tè'};

({String? article, String rest}) _splitArticle(String s) {
  final space = s.indexOf(' ');
  if (space > 0 && _articles.contains(s.substring(0, space))) {
    return (article: s.substring(0, space), rest: s.substring(space + 1));
  }
  for (final e in _elidedArticles) {
    if (s.startsWith(e) && s.length > e.length) {
      return (article: e, rest: s.substring(e.length));
    }
  }
  return (article: null, rest: s);
}

Map<String, int> _negationCounts(String s) {
  final counts = <String, int>{};
  for (final t in s.split(' ')) {
    if (_negations.contains(t)) counts[t] = (counts[t] ?? 0) + 1;
  }
  return counts;
}

bool _sameCounts(Map<String, int> a, Map<String, int> b) =>
    a.length == b.length && a.entries.every((e) => b[e.key] == e.value);

bool _touchesAccentSensitiveWord(String a, String b) {
  final ta = a.split(' '), tb = b.split(' ');
  if (ta.length != tb.length) return true;
  for (var i = 0; i < ta.length; i++) {
    if (ta[i] != tb[i] &&
        (_accentSensitive.contains(ta[i]) ||
            _accentSensitive.contains(tb[i]))) {
      return true;
    }
  }
  return false;
}

int _levenshtein(String a, String b) {
  final x = a.split(''), y = b.split('');
  var prev = List<int>.generate(y.length + 1, (j) => j);
  for (var i = 1; i <= x.length; i++) {
    final cur = List<int>.filled(y.length + 1, 0)..[0] = i;
    for (var j = 1; j <= y.length; j++) {
      final cost = x[i - 1] == y[j - 1] ? 0 : 1;
      cur[j] = [prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + cost]
          .reduce((m, v) => v < m ? v : m);
    }
    prev = cur;
  }
  return prev[y.length];
}

GradeResult _gradeAgainst(String response, String accepted, TypedPolicy p) {
  if (response == accepted) {
    return GradeResult(Grade.correct, matchedAnswer: accepted);
  }

  final r = _splitArticle(response), a = _splitArticle(accepted);
  if (stripAccents(r.rest) == stripAccents(a.rest)) {
    final articleError = r.article != a.article;
    final accentError = r.rest != a.rest;
    final errors = {
      if (articleError) ErrorCategory.article,
      if (accentError) ErrorCategory.accent,
    };
    final forgiven = (!articleError || p.forgiveArticles) &&
        (!accentError ||
            (p.forgiveAccents && !_touchesAccentSensitiveWord(r.rest, a.rest)));
    return forgiven
        ? GradeResult(Grade.correct, errors: errors, matchedAnswer: accepted)
        : GradeResult(Grade.incorrect, errors: errors);
  }

  if (!_sameCounts(_negationCounts(response), _negationCounts(accepted))) {
    return const GradeResult(Grade.incorrect, errors: {ErrorCategory.negation});
  }
  if (_levenshtein(response, accepted) == 1) {
    return const GradeResult(Grade.incorrect, errors: {ErrorCategory.spelling});
  }
  return const GradeResult(Grade.incorrect, errors: {ErrorCategory.other});
}

/// Grades a typed answer against every accepted form. The first correct
/// match wins; otherwise the most specific diagnosis is returned.
GradeResult gradeTyped(TypedAnswerKey key, String response) {
  final p = key.policy;
  final r = normaliseItalian(response, caseSensitive: p.caseSensitive);
  if (r.isEmpty) return const GradeResult(Grade.skipped);

  GradeResult? best;
  for (final raw in key.accepted) {
    final result = _gradeAgainst(
        r, normaliseItalian(raw, caseSensitive: p.caseSensitive), p);
    if (result.grade == Grade.correct) return result;
    final specific = !result.errors.contains(ErrorCategory.other);
    if (best == null ||
        (specific && best.errors.contains(ErrorCategory.other))) {
      best = result;
    }
  }
  return best!;
}

// ----------------------------------------------------------------- order

@immutable
class OrderKey {
  OrderKey({required this.accepted}) {
    if (accepted.isEmpty || accepted.any((s) => s.isEmpty)) {
      throw ArgumentError.value(
          accepted, 'accepted', 'needs at least one non-empty sequence');
    }
  }

  /// Reviewed token sequences. Every listed order is correct.
  final List<List<String>> accepted;
}

bool _sameSequence(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

bool _sameMultiset(List<String> a, List<String> b) =>
    a.length == b.length && _sameSequence([...a]..sort(), [...b]..sort());

/// Compares token IDs to reviewed sequences. An unlisted permutation of the
/// right tokens is wrong but flagged, because it may be a valid alternative.
GradeResult gradeOrder(OrderKey key, List<String> tokens) {
  if (tokens.isEmpty) return const GradeResult(Grade.skipped);
  for (final seq in key.accepted) {
    if (_sameSequence(tokens, seq)) {
      return GradeResult(Grade.correct, matchedAnswer: seq.join(' '));
    }
  }
  if (key.accepted.any((seq) => _sameMultiset(tokens, seq))) {
    return const GradeResult(Grade.incorrect,
        errors: {ErrorCategory.wordOrder}, needsContentReview: true);
  }
  return const GradeResult(Grade.incorrect, errors: {ErrorCategory.other});
}
