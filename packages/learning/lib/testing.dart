/// Test doubles for other packages and the app (fakes, not mocks).
library;

import 'src/clock.dart';
import 'src/model.dart';
import 'src/store.dart';

/// Manually advanced UTC clock.
class FakeClock implements Clock {
  FakeClock(DateTime start) : _now = start.toUtc();
  DateTime _now;
  @override
  DateTime nowUtc() => _now;
  void advance(Duration d) => _now = _now.add(d);
  set now(DateTime t) => _now = t.toUtc();
}

/// In-memory [LearnerStore] with real transaction semantics: writes inside a
/// failed transaction are rolled back. Set [failNextWrite] to simulate a crash.
class InMemoryLearnerStore implements LearnerStore {
  Map<String, CardState> _cards = {};
  List<ReviewEvent> _events = [];
  Map<String, SessionState> _sessions = {};
  Future<void> _tail = Future.value();

  /// Throws on the next write (then resets), to test rollback.
  bool failNextWrite = false;

  List<ReviewEvent> get events => List.unmodifiable(_events);

  void _maybeFail() {
    if (failNextWrite) {
      failNextWrite = false;
      throw StateError('simulated write failure');
    }
  }

  @override
  Future<T> transaction<T>(Future<T> Function() body) {
    final run = _tail.then((_) async {
      final cards = Map.of(_cards);
      final events = List.of(_events);
      final sessions = Map.of(_sessions);
      try {
        return await body();
      } catch (_) {
        _cards = cards;
        _events = events;
        _sessions = sessions;
        rethrow;
      }
    });
    _tail = run.then((_) {}, onError: (_) {});
    return run;
  }

  @override
  Future<CardState?> card(String cardId) async => _cards[cardId];

  @override
  Future<void> putCard(CardState state) async {
    _maybeFail();
    _cards[state.cardId] = state;
  }

  @override
  Future<ReviewEvent?> event(String eventId) async {
    for (final e in _events) {
      if (e.eventId == eventId) return e;
    }
    return null;
  }

  @override
  Future<void> appendEvent(ReviewEvent event) async {
    _maybeFail();
    if (_events.any((e) => e.eventId == event.eventId)) {
      throw StateError('duplicate event ${event.eventId}');
    }
    _events.add(event);
  }

  @override
  Future<ReviewEvent?> lastEventInSession(String sessionId) async {
    for (var i = _events.length - 1; i >= 0; i--) {
      if (_events[i].sessionId == sessionId) return _events[i];
    }
    return null;
  }

  @override
  Future<List<ReviewEvent>> eventsForCard(String cardId) async =>
      _events.where((e) => e.cardId == cardId).toList();

  @override
  Future<List<CardState>> dueCards(DateTime nowUtc, {int limit = 1000}) async {
    final due = _cards.values.where((c) => c.isDueAt(nowUtc)).toList()
      ..sort((a, b) => a.due!.compareTo(b.due!));
    return due.take(limit).toList();
  }

  @override
  Future<SessionState?> session(String sessionId) async => _sessions[sessionId];

  @override
  Future<void> putSession(SessionState state) async {
    _maybeFail();
    _sessions[state.sessionId] = state;
  }
}
