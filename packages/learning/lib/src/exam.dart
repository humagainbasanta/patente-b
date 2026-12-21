import 'package:meta/meta.dart';

/// Versioned exam settings. Defaults: Patente B theory test, 30 true/false
/// questions in 20 minutes, at most 3 errors [R1]. Verify before release.
@immutable
class ExamPolicy {
  const ExamPolicy({
    this.id = 'patente-b-2026-v1',
    this.questionCount = 30,
    this.maxErrors = 3,
    this.duration = const Duration(minutes: 20),
    this.unansweredCountsAsError = true,
  });

  final String id;
  final int questionCount;
  final int maxErrors;
  final Duration duration;

  /// Local simulation rule; verify official semantics before public release.
  final bool unansweredCountsAsError;
}

@immutable
class ExamScore {
  const ExamScore({
    required this.policyId,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.errors,
    required this.passed,
  });
  final String policyId;
  final int correct;
  final int wrong;
  final int unanswered;
  final int errors;
  final bool passed;
}

/// Scores a submitted mock exam. `answers[i]` is null when unanswered.
ExamScore scoreExam(ExamPolicy p, List<bool> key, List<bool?> answers) {
  if (key.length != p.questionCount || answers.length != p.questionCount) {
    throw ArgumentError('expected ${p.questionCount} questions, got '
        'key=${key.length}, answers=${answers.length}');
  }
  var correct = 0, wrong = 0, unanswered = 0;
  for (var i = 0; i < key.length; i++) {
    final a = answers[i];
    if (a == null) {
      unanswered++;
    } else if (a == key[i]) {
      correct++;
    } else {
      wrong++;
    }
  }
  final errors = wrong + (p.unansweredCountsAsError ? unanswered : 0);
  return ExamScore(
    policyId: p.id,
    correct: correct,
    wrong: wrong,
    unanswered: unanswered,
    errors: errors,
    passed: errors <= p.maxErrors,
  );
}

/// Exam countdown from a persisted UTC deadline. No pause. Survives app
/// kill and backgrounding; a clock moved backwards cannot add time beyond
/// the policy duration.
@immutable
class ExamTimer {
  ExamTimer.start(DateTime startedAtUtc, ExamPolicy policy)
      : startedAt = startedAtUtc,
        deadline = startedAtUtc.add(policy.duration),
        duration = policy.duration;

  const ExamTimer.restore({
    required this.startedAt,
    required this.deadline,
    required this.duration,
  });

  final DateTime startedAt;
  final DateTime deadline;
  final Duration duration;

  Duration remaining(DateTime nowUtc) {
    final r = deadline.difference(nowUtc);
    if (r.isNegative) return Duration.zero;
    return r > duration ? duration : r;
  }

  bool expired(DateTime nowUtc) => remaining(nowUtc) == Duration.zero;
}

/// Heuristic readiness (not a guarantee): the last [window] full timed mocks
/// were all passed. Coverage and weak-topic checks are added by the caller.
bool examReadiness(List<ExamScore> recentNewestFirst, {int window = 5}) =>
    recentNewestFirst.length >= window &&
    recentNewestFirst.take(window).every((s) => s.passed);
