import 'model.dart';
import 'rating.dart';
import 'scheduler.dart';

/// Mastery label for one card (docs/LEARNING_ENGINE.md, "Mastery and exam
/// readiness"). Only scored, non-undone events count: previews, extra
/// practice and confidence alone never make a card Strong.
///
/// Strong = ≥3 independent correct scored attempts on ≥2 separate local
/// days, at least one of them ≥24 h after the previous event on the card,
/// no unresolved lapse, and predicted recall ≥ 0.90 now (when available).
MasteryLabel masteryOf(
  CardState state,
  List<ReviewEvent> events,
  DateTime nowUtc,
  Scheduler scheduler, {
  Duration localOffset = Duration.zero,
}) {
  final undone = {
    for (final e in events)
      if (e.kind == EventKind.undo) e.compensatesEventId,
  };
  final live = events
      .where((e) => e.kind != EventKind.undo && !undone.contains(e.eventId))
      .toList()
    ..sort((a, b) => a.at.compareTo(b.at));
  final scored = live.where((e) => e.kind == EventKind.scored).toList();

  if (state.status == CardStatus.newCard || scored.isEmpty) {
    return MasteryLabel.newItem;
  }
  if (state.status == CardStatus.relearning ||
      scored.last.rating == Rating.again) {
    return MasteryLabel.needsReview;
  }
  if (state.status == CardStatus.learning) return MasteryLabel.learning;

  final independent = scored.where((e) => e.independentCorrect).toList();
  DateTime day(DateTime t) {
    final l = t.add(localOffset);
    return DateTime.utc(l.year, l.month, l.day);
  }

  final days = independent.map((e) => day(e.at)).toSet();
  var spaced = false;
  for (final e in independent) {
    final i = live.indexOf(e);
    if (i > 0 && e.at.difference(live[i - 1].at) >= const Duration(hours: 24)) {
      spaced = true;
      break;
    }
  }
  final recall = scheduler.predictRecall(state, nowUtc);
  final strong = independent.length >= 3 &&
      days.length >= 2 &&
      spaced &&
      (recall == null || recall >= 0.90);
  return strong ? MasteryLabel.strong : MasteryLabel.practising;
}
