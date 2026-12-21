import 'package:meta/meta.dart';

/// Scheduler rating (FSRS standard values). Hard means successful but
/// difficult recall, never forgetting.
enum Rating {
  again(1),
  hard(2),
  good(3),
  easy(4);

  const Rating(this.value);
  final int value;
}

/// The learner's self-assessment after the answer is revealed.
/// Recorded even when the scheduler rating overrides it.
enum Confidence {
  /// "Need to learn well".
  needToLearn,

  /// "I understand this".
  understand,

  /// "I know this well".
  knowWell,
}

/// Discovery shows the answer (familiarity only, never scheduled);
/// retrieval hides it until the learner responds.
enum AttemptMode { discovery, retrieval }

/// Outcome of the learner's first response.
enum Grade { correct, incorrect, skipped }

/// Whether the grade came from the deterministic grader or, where no
/// objective grading is possible, from the learner's honest self-judgement
/// (including an explicit "I forgot", which is [Grade.incorrect]).
enum GradeSource { objective, selfReported }

/// Everything the mapper needs about one attempt.
@immutable
class RetrievalAttempt {
  const RetrievalAttempt({
    required this.mode,
    required this.grade,
    this.gradeSource = GradeSource.objective,
    this.substantialHintUsed = false,
    this.revealedBeforeRecall = false,
    this.confidence,
  });

  final AttemptMode mode;
  final Grade grade;
  final GradeSource gradeSource;
  final bool substantialHintUsed;
  final bool revealedBeforeRecall;

  /// Null when the learner tapped Continue without choosing.
  final Confidence? confidence;
}

/// Result of [mapRating].
@immutable
class RatingDecision {
  const RatingDecision({
    required this.rating,
    required this.independentCorrect,
    required this.assistedSuccess,
    required this.highConfidenceError,
    required this.recordedConfidence,
  });

  /// Rating to pass to the scheduler, or null when the attempt must not be
  /// scheduled (discovery / preview).
  final Rating? rating;

  /// Correct with no substantial hint and no early reveal. Only these
  /// attempts count as evidence towards mastery.
  final bool independentCorrect;

  /// Correct only with a substantial hint. Logged separately; scheduled as
  /// Again for independent recall.
  final bool assistedSuccess;

  /// Wrong answer given with [Confidence.knowWell]: a priority misconception.
  final bool highConfidenceError;

  /// The learner's confidence, kept even when overridden.
  final Confidence? recordedConfidence;

  bool get scheduled => rating != null;

  @override
  bool operator ==(Object other) =>
      other is RatingDecision &&
      other.rating == rating &&
      other.independentCorrect == independentCorrect &&
      other.assistedSuccess == assistedSuccess &&
      other.highConfidenceError == highConfidenceError &&
      other.recordedConfidence == recordedConfidence;

  @override
  int get hashCode => Object.hash(rating, independentCorrect, assistedSuccess,
      highConfidenceError, recordedConfidence);

  @override
  String toString() => 'RatingDecision(rating: $rating, '
      'independentCorrect: $independentCorrect, '
      'assistedSuccess: $assistedSuccess, '
      'highConfidenceError: $highConfidenceError, '
      'recordedConfidence: $recordedConfidence)';
}

/// Maps an attempt to a scheduler rating per the table in
/// docs/LEARNING_ENGINE.md. Confidence can lower a correct answer to Hard or
/// raise it to Easy, but can never rescue a wrong, skipped, revealed or
/// hinted attempt from Again.
RatingDecision mapRating(RetrievalAttempt a) {
  final confidence = a.confidence;

  if (a.mode == AttemptMode.discovery) {
    return RatingDecision(
      rating: null,
      independentCorrect: false,
      assistedSuccess: false,
      highConfidenceError: false,
      recordedConfidence: confidence,
    );
  }

  final correct = a.grade == Grade.correct;
  final independent =
      correct && !a.substantialHintUsed && !a.revealedBeforeRecall;

  if (!independent) {
    return RatingDecision(
      rating: Rating.again,
      independentCorrect: false,
      assistedSuccess:
          correct && a.substantialHintUsed && !a.revealedBeforeRecall,
      highConfidenceError:
          a.grade == Grade.incorrect && confidence == Confidence.knowWell,
      recordedConfidence: confidence,
    );
  }

  final rating = switch (confidence) {
    Confidence.needToLearn => Rating.hard,
    Confidence.understand || null => Rating.good,
    Confidence.knowWell => Rating.easy,
  };
  return RatingDecision(
    rating: rating,
    independentCorrect: true,
    assistedSuccess: false,
    highConfidenceError: false,
    recordedConfidence: confidence,
  );
}
