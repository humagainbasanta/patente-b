import 'dart:convert';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/core/db/learner_progress_transfer.dart';
import 'package:patente_italiano/core/db/review_event_codec.dart';

void main() {
  setUpAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = true);
  tearDownAll(() => driftRuntimeOptions.dontWarnAboutMultipleDatabases = false);
  const cardId = 'voc_strada|meaningRecall|itToSupport|v1';
  final at = DateTime.utc(2026, 12, 21, 9);

  test('JSON export/import round trips cards, events and sessions', () async {
    final firstDb = LearnerDatabase(NativeDatabase.memory());
    final secondDb = LearnerDatabase(NativeDatabase.memory());
    addTearDown(firstDb.close);
    addTearDown(secondDb.close);
    final firstStore = DriftLearnerStore(firstDb);
    final secondStore = DriftLearnerStore(secondDb);
    final service = LearningService(firstStore, FakeClock(at));
    final command = AttemptCommand(
      attemptId: 'attempt-1',
      sessionId: 'lesson:les_strada_01',
      cardId: cardId,
      mode: AttemptMode.retrieval,
      response: ChoiceResponse(
        ChoiceKey(optionIds: {'road', 'lane'}, correctOptionId: 'road'),
        'road',
      ),
      contentVersion: 'core-1.0.0-draft',
    );
    final result = await service.recordAttempt(command);
    final original = await LearnerProgressTransfer(firstDb).exportJson();
    await LearnerProgressTransfer(secondDb).importJson(original);

    expect(await secondStore.card(cardId), result.after);
    expect(
      encodeReviewEvent((await secondStore.event('attempt-1'))!),
      encodeReviewEvent(result.event),
    );
    final restoredSession = await secondStore.session('lesson:les_strada_01');
    expect(restoredSession?.cursor, 1);
    expect(restoredSession?.lastEventId, 'attempt-1');
    expect(
      jsonDecode(await LearnerProgressTransfer(secondDb).exportJson()),
      jsonDecode(original),
    );

    final duplicate = jsonDecode(original) as Map<String, dynamic>;
    final events = duplicate['events'] as List<dynamic>;
    events.add(events.first);
    await expectLater(
      LearnerProgressTransfer(secondDb).importJson(jsonEncode(duplicate)),
      throwsA(isA<Exception>()),
    );
    expect(
      encodeReviewEvent((await secondStore.event('attempt-1'))!),
      encodeReviewEvent(result.event),
    );
    expect(await secondStore.card(cardId), result.after);
  });
}
