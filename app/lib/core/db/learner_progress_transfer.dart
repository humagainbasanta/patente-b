import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/services.dart';
import 'package:learning/learning.dart';

import 'learner_database.dart';
import 'review_event_codec.dart';

/// Portable learner cards, review history and session cursors.
/// Import replaces these three tables in one transaction after validation.
class LearnerProgressTransfer {
  LearnerProgressTransfer(this.database, {MethodChannel? fileChannel})
    : _fileChannel =
          fileChannel ??
          const MethodChannel('com.patenteitaliano.app/progress_file');

  final LearnerDatabase database;
  final MethodChannel _fileChannel;

  Future<String> exportJson() => database.transaction(() async {
    final cards = await database.select(database.learnerCards).get();
    final events = await (database.select(
      database.learnerEvents,
    )..orderBy([(table) => OrderingTerm.asc(table.sequence)])).get();
    final sessions = await database.select(database.learnerSessions).get();
    return jsonEncode({
      'format': 'patente-learner-progress',
      'schema_version': 1,
      'cards': [for (final row in cards) row.toJson()],
      'events': [for (final row in events) row.toJson()],
      'sessions': [for (final row in sessions) row.toJson()],
    });
  });

  /// Returns false if the learner cancels Android's document picker.
  Future<bool> exportToUserFile() async =>
      await _fileChannel.invokeMethod<bool>('exportJson', {
        'json': await exportJson(),
      }) ??
      false;

  /// Returns false on picker cancellation; invalid files throw and leave data intact.
  Future<bool> importFromUserFile() async {
    final source = await _fileChannel.invokeMethod<String>('importJson');
    if (source == null) return false;
    await importJson(source);
    return true;
  }

  Future<void> importJson(String source) async {
    final decoded = jsonDecode(source);
    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'patente-learner-progress' ||
        decoded['schema_version'] != 1) {
      throw const FormatException('Unsupported learner progress file');
    }
    final cards = _rows(decoded['cards'], LearnerCard.fromJson);
    final events = _rows(decoded['events'], LearnerEvent.fromJson);
    final sessions = _rows(decoded['sessions'], LearnerSession.fromJson);

    for (final card in cards) {
      CardStatus.values.byName(card.status);
    }
    for (final row in events) {
      final event = decodeReviewEvent(row.payload);
      if (event.eventId != row.eventId ||
          event.sessionId != row.sessionId ||
          event.cardId != row.cardId ||
          event.at.microsecondsSinceEpoch != row.atUtcUs) {
        throw const FormatException(
          'Review event columns do not match payload',
        );
      }
    }

    await database.transaction(() async {
      await database.delete(database.learnerEvents).go();
      await database.delete(database.learnerSessions).go();
      await database.delete(database.learnerCards).go();
      for (final card in cards) {
        await database.into(database.learnerCards).insert(card);
      }
      for (final event in events) {
        await database.into(database.learnerEvents).insert(event);
      }
      for (final session in sessions) {
        await database.into(database.learnerSessions).insert(session);
      }
    });
  }

  List<T> _rows<T>(Object? source, T Function(Map<String, dynamic>) parse) {
    if (source is! List) {
      throw const FormatException('Missing learner progress rows');
    }
    return [
      for (final value in source)
        if (value is Map<String, dynamic>)
          parse(value)
        else
          throw const FormatException('Invalid learner progress row'),
    ];
  }
}
