import 'model.dart';

/// Learner persistence. Codex implements it with Drift (COD-002);
/// `package:learning/testing.dart` provides an in-memory implementation.
///
/// Contract: [transaction] is atomic (all writes in `body` commit or none
/// do) and serialised. Events are append-only; [lastEventInSession] returns
/// the most recently appended event of that session, undo events included.
abstract interface class LearnerStore {
  Future<T> transaction<T>(Future<T> Function() body);
  Future<CardState?> card(String cardId);
  Future<void> putCard(CardState state);
  Future<ReviewEvent?> event(String eventId);
  Future<void> appendEvent(ReviewEvent event);
  Future<ReviewEvent?> lastEventInSession(String sessionId);
  Future<List<ReviewEvent>> eventsForCard(String cardId);

  /// Non-suspended, already-scheduled cards with `due <= nowUtc`, oldest due first.
  Future<List<CardState>> dueCards(DateTime nowUtc, {int limit = 1000});
  Future<SessionState?> session(String sessionId);
  Future<void> putSession(SessionState state);
}
