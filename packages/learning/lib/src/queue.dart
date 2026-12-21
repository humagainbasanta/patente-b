import 'package:meta/meta.dart';

import 'model.dart';
import 'scheduler.dart';

/// Why an item is in the queue (shown to the learner as a small label).
enum QueueReason { learningStep, misconception, review, newCard }

@immutable
class DueCandidate {
  const DueCandidate({
    required this.state,
    required this.conceptId,
    required this.topicId,
    this.importance = 0,
    this.unresolvedHighConfidenceError = false,
  });
  final CardState state;
  final String conceptId;
  final String topicId;

  /// Higher = more exam-critical (e.g. safety terms). Ties only.
  final int importance;
  final bool unresolvedHighConfidenceError;
}

@immutable
class NewCandidate {
  const NewCandidate({
    required this.cardId,
    required this.conceptId,
    required this.topicId,
    required this.curriculumOrder,
    this.prerequisitesMet = true,
  });
  final String cardId;
  final String conceptId;
  final String topicId;
  final int curriculumOrder;
  final bool prerequisitesMet;
}

@immutable
class QueueRequest {
  const QueueRequest({
    required this.nowUtc,
    required this.due,
    required this.fresh,
    this.size = 20,
    this.dailyReviewTarget = 50,
    this.newShare = 0.30,
    this.starvationShare = 0.20,
    this.allowNewDespiteBacklog = false,
    this.buriedConceptIds = const {},
  });

  final DateTime nowUtc;

  /// Candidates already due (the store's `dueCards`, joined with content).
  final List<DueCandidate> due;
  final List<NewCandidate> fresh;
  final int size;
  final int dailyReviewTarget;

  /// Target share of new cards when due work exists (pilot heuristic 70/30).
  final double newShare;

  /// Share of review slots reserved for the oldest due cards.
  final double starvationShare;

  /// Learner override for the backlog new-card limit.
  final bool allowNewDespiteBacklog;

  /// Concepts reviewed today in another skill: buried until tomorrow.
  final Set<String> buriedConceptIds;
}

@immutable
class QueueItem {
  const QueueItem(this.cardId, this.conceptId, this.reason);
  final String cardId;
  final String conceptId;
  final QueueReason reason;
  @override
  String toString() => 'QueueItem($cardId, $reason)';
}

/// Builds a session queue (docs/LEARNING_ENGINE.md, "Review selection").
/// Pure and deterministic. The percentages are product heuristics to pilot.
List<QueueItem> buildQueue(QueueRequest r, Scheduler scheduler) {
  final usedConcepts = <String>{...r.buriedConceptIds};
  final out = <QueueItem>[];

  bool take(String cardId, String conceptId, QueueReason reason) {
    if (out.length >= r.size || usedConcepts.contains(conceptId)) return false;
    usedConcepts.add(conceptId);
    out.add(QueueItem(cardId, conceptId, reason));
    return true;
  }

  final due = r.due.where((d) => d.state.isDueAt(r.nowUtc)).toList();
  int byDue(DueCandidate a, DueCandidate b) {
    final c = a.state.due!.compareTo(b.state.due!);
    return c != 0 ? c : a.state.cardId.compareTo(b.state.cardId);
  }

  // 1. Learning/relearning steps and unresolved high-confidence errors.
  final urgent = due
      .where((d) =>
          d.unresolvedHighConfidenceError ||
          d.state.status == CardStatus.learning ||
          d.state.status == CardStatus.relearning)
      .toList()
    ..sort(byDue);
  for (final d in urgent) {
    take(
        d.state.cardId,
        d.conceptId,
        d.unresolvedHighConfidenceError
            ? QueueReason.misconception
            : QueueReason.learningStep);
  }

  // 2–3. Review cards: starvation guard first, then urgency, mixed by topic.
  final reviews = due.where((d) => !urgent.contains(d)).toList();
  final hasFresh = r.fresh.any((f) => f.prerequisitesMet);
  final reviewBudget =
      hasFresh ? (r.size * (1 - r.newShare)).round().clamp(0, r.size) : r.size;
  final reviewSlots = (reviewBudget - out.length).clamp(0, r.size);

  final oldest = [...reviews]..sort(byDue);
  final reserved = (reviewSlots * r.starvationShare).ceil();
  final selected = <DueCandidate>[];
  for (final d in oldest) {
    if (selected.length >= reserved) break;
    if (!usedConcepts.contains(d.conceptId)) selected.add(d);
  }

  double recall(DueCandidate d) =>
      scheduler.predictRecall(d.state, r.nowUtc) ?? 0;
  final byUrgency = reviews.where((d) => !selected.contains(d)).toList()
    ..sort((a, b) {
      final c = recall(a).compareTo(recall(b));
      if (c != 0) return c;
      final i = b.importance.compareTo(a.importance);
      return i != 0 ? i : byDue(a, b);
    });

  for (final d in [...selected, ..._interleaveByTopic(byUrgency)]) {
    if (out.length >= reviewBudget) break;
    take(d.state.cardId, d.conceptId, QueueReason.review);
  }

  // 4. New cards, unless the backlog is too large.
  final backlog = due.length > 2 * r.dailyReviewTarget;
  if (!backlog || r.allowNewDespiteBacklog) {
    final fresh = r.fresh.where((f) => f.prerequisitesMet).toList()
      ..sort((a, b) => a.curriculumOrder.compareTo(b.curriculumOrder));
    for (final f in fresh) {
      take(f.cardId, f.conceptId, QueueReason.newCard);
    }
  }

  // Backfill remaining slots with further reviews (if new cards ran out).
  for (final d in byUrgency) {
    take(d.state.cardId, d.conceptId, QueueReason.review);
  }
  return _mix(out);
}

List<DueCandidate> _interleaveByTopic(List<DueCandidate> ordered) {
  final byTopic = <String, List<DueCandidate>>{};
  for (final d in ordered) {
    (byTopic[d.topicId] ??= []).add(d);
  }
  final lists = byTopic.values.toList();
  final out = <DueCandidate>[];
  for (var i = 0; out.length < ordered.length; i++) {
    for (final l in lists) {
      if (i < l.length) out.add(l[i]);
    }
  }
  return out;
}

/// Urgent items first, then reviews with a new card after every two.
List<QueueItem> _mix(List<QueueItem> items) {
  final urgent = items
      .where((i) =>
          i.reason == QueueReason.learningStep ||
          i.reason == QueueReason.misconception)
      .toList();
  final reviews = items.where((i) => i.reason == QueueReason.review).toList();
  final fresh = items.where((i) => i.reason == QueueReason.newCard).toList();
  final out = [...urgent];
  var ri = 0, fi = 0;
  while (ri < reviews.length || fi < fresh.length) {
    for (var k = 0; k < 2 && ri < reviews.length; k++) {
      out.add(reviews[ri++]);
    }
    if (fi < fresh.length) out.add(fresh[fi++]);
  }
  return out;
}

/// Re-inserts a missed item so the learner sees it again after [gap] other
/// items (2–5 recommended), or at the end of a short queue.
List<QueueItem> insertRepair(
  List<QueueItem> queue,
  int currentIndex,
  QueueItem missed, {
  int gap = 3,
}) {
  if (gap < 1) throw ArgumentError.value(gap, 'gap', 'must be >= 1');
  final at = (currentIndex + 1 + gap).clamp(0, queue.length);
  return [...queue]..insert(at, missed);
}
