import 'dart:convert';

import 'package:learning/learning.dart';

/// Keeps the immutable event snapshot intact while query keys stay indexed in
/// separate Drift columns. The JSON is stored only on-device.
String encodeReviewEvent(ReviewEvent event) => jsonEncode({
  'eventId': event.eventId,
  'sessionId': event.sessionId,
  'cardId': event.cardId,
  'kind': event.kind.name,
  'at': event.at.toUtc().toIso8601String(),
  'rating': event.rating?.name,
  'grade': event.grade.name,
  'errors': event.errors.map((error) => error.name).toList(),
  'confidence': event.confidence?.name,
  'hintUsed': event.hintUsed,
  'revealedBeforeRecall': event.revealedBeforeRecall,
  'independentCorrect': event.independentCorrect,
  'assistedSuccess': event.assistedSuccess,
  'highConfidenceError': event.highConfidenceError,
  'latencyMs': event.latencyMs,
  'before': _encodeCard(event.before),
  'after': _encodeCard(event.after),
  'contentVersion': event.contentVersion,
  'compensatesEventId': event.compensatesEventId,
});

ReviewEvent decodeReviewEvent(String source) {
  final json = jsonDecode(source) as Map<String, dynamic>;
  return ReviewEvent(
    eventId: json['eventId'] as String,
    sessionId: json['sessionId'] as String,
    cardId: json['cardId'] as String,
    kind: EventKind.values.byName(json['kind'] as String),
    at: DateTime.parse(json['at'] as String).toUtc(),
    rating: _optionalEnum(json['rating'], Rating.values),
    grade: Grade.values.byName(json['grade'] as String),
    errors: (json['errors'] as List<dynamic>)
        .map((value) => ErrorCategory.values.byName(value as String))
        .toSet(),
    confidence: _optionalEnum(json['confidence'], Confidence.values),
    hintUsed: json['hintUsed'] as bool,
    revealedBeforeRecall: json['revealedBeforeRecall'] as bool,
    independentCorrect: json['independentCorrect'] as bool,
    assistedSuccess: json['assistedSuccess'] as bool,
    highConfidenceError: json['highConfidenceError'] as bool,
    latencyMs: json['latencyMs'] as int?,
    before: _decodeCard(json['before'] as Map<String, dynamic>),
    after: _decodeCard(json['after'] as Map<String, dynamic>),
    contentVersion: json['contentVersion'] as String,
    compensatesEventId: json['compensatesEventId'] as String?,
  );
}

T? _optionalEnum<T extends Enum>(Object? name, List<T> values) =>
    name == null ? null : values.byName(name as String);

Map<String, dynamic> _encodeCard(CardState card) => {
  'cardId': card.cardId,
  'status': card.status.name,
  'stability': card.stability,
  'difficulty': card.difficulty,
  'step': card.step,
  'due': card.due?.toUtc().toIso8601String(),
  'lastReview': card.lastReview?.toUtc().toIso8601String(),
  'reps': card.reps,
  'lapses': card.lapses,
  'schedulerConfig': card.schedulerConfig,
};

CardState _decodeCard(Map<String, dynamic> json) => CardState(
  cardId: json['cardId'] as String,
  status: CardStatus.values.byName(json['status'] as String),
  stability: (json['stability'] as num?)?.toDouble(),
  difficulty: (json['difficulty'] as num?)?.toDouble(),
  step: json['step'] as int?,
  due: _optionalUtc(json['due']),
  lastReview: _optionalUtc(json['lastReview']),
  reps: json['reps'] as int,
  lapses: json['lapses'] as int,
  schedulerConfig: json['schedulerConfig'] as String,
);

DateTime? _optionalUtc(Object? value) =>
    value == null ? null : DateTime.parse(value as String).toUtc();
