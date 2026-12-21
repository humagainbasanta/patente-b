# LRN-004 / Claude / 2026-12-21 UTC
Base SHA: 4ed61b6 (main after ADR 0001)
Branch: agent/claude-lrn-004
Status: review

Completed:
- Domain model per ADR 0001: `Skill`, `Direction`, `CardStatus`, `MasteryLabel`, `EventKind`, `CardKey` (id `concept|skill|direction|variant`), `CardState` (incl. `newCard`), `ReviewEvent` (append-only, before/after snapshots, undo via `compensatesEventId`), `SessionState`, `AttemptCommand` with sealed `AttemptResponse` (NoResponse, Choice, TrueFalse, Typed, Order, SelfReport), `AttemptResult`, `UndoResult`.
- `Clock` / `SystemClock`; `LearnerStore` interface (atomic, serialised `transaction`).
- `Scheduler` wrapper over fsrs 2.0.1 with frozen `fsrs6DefaultWeightsV1` and `SchedulerConfig.id` stored on every card. Fuzzing off by default (ADR 0002 amendment 1: the library's seeded-RNG constructor is test-only).
- `LearningService.recordAttempt`: grades deterministically, maps rating, idempotent on attempt ID (rejects reuse for another card/session), discovery → exposure, not-due or voluntary → extra practice (no rescheduling), due/new → scored; atomic event + card + session cursor.
- `LearningService.undoLast`: single step, compensating event, refused if a later event touched the card, idempotent, atomic.
- `package:learning/testing.dart`: `FakeClock`, `InMemoryLearnerStore` with real rollback and `failNextWrite` crash simulation — for Codex (COD-002 parity tests) and Antigravity (UI fakes).

Tests (packages/learning, Dart 3.14.4): `dart format --set-exit-if-changed .` 0 changed; `dart analyze --fatal-infos` no issues; `dart test` +93 all passed (24 new service tests; reference test now also asserts frozen weights == pinned library defaults).

For Codex (COD-002): implement `LearnerStore` with Drift; run the same scenarios as test/service_test.dart against it (idempotency, rollback, undo, dueCards ordering).

Remaining: LRN-005 queue, LRN-006 mastery/exam scoring.
