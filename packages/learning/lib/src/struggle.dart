import 'package:meta/meta.dart';

import 'model.dart';
import 'rating.dart';

/// Owner rule (2026-12-22): a word the learner keeps getting wrong must come
/// back to practice even if they tap "I know this well" (or mis-tap it).
///
/// A card is struggling when, among its last [window] retrieval attempts
/// (undone attempts excluded), there are at least [minMistakes] wrong,
/// skipped, revealed or hinted attempts, or any high-confidence error —
/// and it has not since been answered independently correct
/// [recoveryStreak] times in a row.
@immutable
class StruggleRule {
  const StruggleRule({
    this.window = 5,
    this.minMistakes = 2,
    this.recoveryStreak = 2,
  });

  final int window;
  final int minMistakes;
  final int recoveryStreak;
}

@immutable
class StruggleStatus {
  const StruggleStatus({
    required this.struggling,
    required this.recentMistakes,
    required this.correctStreak,
    required this.highConfidenceError,
  });

  static const none = StruggleStatus(
    struggling: false,
    recentMistakes: 0,
    correctStreak: 0,
    highConfidenceError: false,
  );

  final bool struggling;

  /// Mistakes among the last `window` retrieval attempts.
  final int recentMistakes;

  /// Independent correct answers since the most recent mistake.
  final int correctStreak;

  /// A wrong answer given with "I know this well" is in the window.
  final bool highConfidenceError;

  @override
  bool operator ==(Object other) =>
      other is StruggleStatus &&
      other.struggling == struggling &&
      other.recentMistakes == recentMistakes &&
      other.correctStreak == correctStreak &&
      other.highConfidenceError == highConfidenceError;

  @override
  int get hashCode => Object.hash(
      struggling, recentMistakes, correctStreak, highConfidenceError);

  @override
  String toString() => 'StruggleStatus(struggling: $struggling, '
      'recentMistakes: $recentMistakes, correctStreak: $correctStreak, '
      'highConfidenceError: $highConfidenceError)';
}

/// Retrieval attempts of one card in time order, without undone attempts
/// or the undo events themselves. Discovery exposures are not attempts.
List<ReviewEvent> effectiveAttempts(Iterable<ReviewEvent> events) {
  final undone = {
    for (final e in events)
      if (e.kind == EventKind.undo && e.compensatesEventId != null)
        e.compensatesEventId!,
  };
  final attempts = [
    for (final e in events)
      if ((e.kind == EventKind.scored || e.kind == EventKind.extraPractice) &&
          !undone.contains(e.eventId))
        e,
  ]..sort((a, b) => a.at.compareTo(b.at));
  return attempts;
}

/// Computes [StruggleStatus] for one card from its events (any order).
StruggleStatus struggleStatus(
  Iterable<ReviewEvent> cardEvents, {
  StruggleRule rule = const StruggleRule(),
}) {
  final attempts = effectiveAttempts(cardEvents);
  if (attempts.isEmpty) return StruggleStatus.none;

  final recent = attempts.length > rule.window
      ? attempts.sublist(attempts.length - rule.window)
      : attempts;
  final mistakes = recent.where((e) => !e.independentCorrect).length;
  final hce = recent.any((e) => e.highConfidenceError);

  var streak = 0;
  for (final e in attempts.reversed) {
    if (!e.independentCorrect) break;
    streak++;
  }

  final flagged = mistakes >= rule.minMistakes || hce;
  final struggling = flagged && streak < rule.recoveryStreak;
  return StruggleStatus(
    struggling: struggling,
    recentMistakes: mistakes,
    correctStreak: streak,
    highConfidenceError: hce,
  );
}

/// While a card is struggling, "I know this well" may not push it out to an
/// Easy interval: Easy is capped at Good. Wrong answers are already Again.
Rating? capRatingForStruggle(Rating? rating, StruggleStatus status) =>
    status.struggling && rating == Rating.easy ? Rating.good : rating;

/// Card IDs that need practice, most mistakes first. [eventsByCard] maps a
/// card ID to that card's events.
List<String> strugglingCardIds(
  Map<String, Iterable<ReviewEvent>> eventsByCard, {
  StruggleRule rule = const StruggleRule(),
}) {
  final scored = <(String, StruggleStatus)>[
    for (final entry in eventsByCard.entries)
      (entry.key, struggleStatus(entry.value, rule: rule)),
  ].where((r) => r.$2.struggling).toList()
    ..sort((a, b) {
      final byMistakes = b.$2.recentMistakes.compareTo(a.$2.recentMistakes);
      return byMistakes != 0 ? byMistakes : a.$1.compareTo(b.$1);
    });
  return [for (final r in scored) r.$1];
}
