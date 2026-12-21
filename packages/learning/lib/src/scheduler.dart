import 'package:fsrs/fsrs.dart' as fsrs;
import 'package:meta/meta.dart';

import 'fsrs_adapter.dart';
import 'model.dart';
import 'rating.dart';

/// FSRS-6 default weights shipped with fsrs 2.0.1, frozen here so a library
/// upgrade cannot silently change scheduling (ADR 0002).
const fsrs6DefaultWeightsV1 = <double>[
  0.2172, 1.1771, 3.2602, 16.1507, 7.0114, 0.57, 2.0966, 0.0069, 1.5261, //
  0.112, 1.0178, 1.849, 0.1133, 0.3127, 2.2934, 0.2191, 3.0004, 0.7536,
  0.3332, 0.1437, 0.2,
];

@immutable
class SchedulerConfig {
  const SchedulerConfig({
    this.desiredRetention = 0.90,
    this.enableFuzzing = false,
    this.learningSteps = const [Duration(minutes: 1), Duration(minutes: 10)],
    this.relearningSteps = const [Duration(minutes: 10)],
  });

  final double desiredRetention;
  final bool enableFuzzing;
  final List<Duration> learningSteps;
  final List<Duration> relearningSteps;

  /// Stored on every card and event so history can be replayed.
  String get id => 'fsrs-2.0.1/fsrs6-default-v1/'
      'r${desiredRetention.toStringAsFixed(2)}/'
      '${enableFuzzing ? 'fuzz' : 'nofuzz'}';
}

/// Domain wrapper over the pinned fsrs package. Fuzzing is off by default:
/// fsrs 2.0.1 only allows an injected RNG in tests, and unseeded fuzz would
/// make replay non-deterministic (ADR 0002 amendment).
class Scheduler {
  const Scheduler([this.config = const SchedulerConfig()]);

  final SchedulerConfig config;

  CardState review(
    CardState before,
    Rating rating,
    DateTime nowUtc,
  ) {
    if (!nowUtc.isUtc) throw ArgumentError.value(nowUtc, 'nowUtc', 'not UTC');
    if (before.status == CardStatus.suspended) {
      throw StateError('Cannot review a suspended card: ${before.cardId}');
    }
    final s = fsrs.Scheduler(
      parameters: fsrs6DefaultWeightsV1,
      desiredRetention: config.desiredRetention,
      learningSteps: config.learningSteps,
      relearningSteps: config.relearningSteps,
      enableFuzzing: config.enableFuzzing,
    );
    final reviewed = s.reviewCard(_toFsrs(before, nowUtc), toFsrsRating(rating),
        reviewDateTime: nowUtc);
    final c = reviewed.card;
    return CardState(
      cardId: before.cardId,
      status: switch (c.state) {
        fsrs.State.learning => CardStatus.learning,
        fsrs.State.review => CardStatus.review,
        fsrs.State.relearning => CardStatus.relearning,
      },
      schedulerConfig: config.id,
      stability: c.stability,
      difficulty: c.difficulty,
      step: c.step,
      due: c.due.toUtc(),
      lastReview: c.lastReview?.toUtc(),
      reps: before.reps + 1,
      lapses: before.lapses +
          (rating == Rating.again && before.status == CardStatus.review
              ? 1
              : 0),
    );
  }

  /// Predicted probability of recall at [nowUtc]; null for unscheduled cards.
  double? predictRecall(CardState state, DateTime nowUtc) {
    if (state.stability == null || state.lastReview == null) return null;
    final s = fsrs.Scheduler(
        parameters: fsrs6DefaultWeightsV1,
        desiredRetention: config.desiredRetention);
    return s.getCardRetrievability(_toFsrs(state, nowUtc),
        currentDateTime: nowUtc);
  }

  static fsrs.Card _toFsrs(CardState s, DateTime nowUtc) {
    if (s.status == CardStatus.newCard) {
      return fsrs.Card(cardId: 0, due: nowUtc);
    }
    return fsrs.Card(
      cardId: 0,
      state: switch (s.status) {
        CardStatus.review => fsrs.State.review,
        CardStatus.relearning => fsrs.State.relearning,
        _ => fsrs.State.learning,
      },
      step: s.step,
      stability: s.stability,
      difficulty: s.difficulty,
      due: s.due ?? nowUtc,
      lastReview: s.lastReview,
    );
  }
}
