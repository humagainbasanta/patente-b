# ADR 0002 — FSRS scheduler library for `packages/learning`

**Status:** Owner-approved dependency (2026-12-21); integrator sign-off on workspace layout/SDK pin and reference-parity verification still pending · **Author:** Claude · **Date:** 2026-12-21
**Numbering:** `0001` is left for the shared schema/service contracts ADR (DELIVERY.md, M0). The integrator may renumber.

## Context
LEARNING_ENGINE.md requires a maintained Dart FSRS implementation, verified for licence, algorithm version, portability and reference parity, pinned with a fixed weight set, desired retention 0.90, an injectable clock and RNG, and library-supported learning/relearning steps. ARCHITECTURE.md fixes the domain contract `Scheduler.review(cardState, rating, nowUtc) -> CardState` and `predictRecall(cardState, nowUtc) -> double?`. SOURCES.md R15 lists three candidates.

## Candidates (checked on pub.dev on 2026-12-21)
| Package | Version / published | Algorithm | Implementation | Licence | Notes |
|---|---|---|---|---|---|
| `fsrs` | 2.0.1 · 2025-06-20 | FSRS-6 | Pure Dart, single file (~1,060 lines); only dependency `meta` | MIT (Open Spaced Repetition, 2022) | Official open-spaced-repetition org (github.com/open-spaced-repetition/dart-fsrs); pub score 160/160; all platforms incl. web |
| `fsrs_dart` | 0.3.0 · 2026-11-26 | FSRS-7 and FSRS-6 | FFI wrapper around Rust `fsrs-rs` | MIT | Pre-1.0; needs native Rust build per ABI, which complicates Android CI and rules out a pure-Dart package |
| `dart_srs` | 1.0.1 · 2026-05-24 | FSRS-6 | Pure Dart engine with sessions, adapters and storage interfaces | MIT | Third-party; brings its own session and storage abstractions that overlap with what we must own (`recordAttempt`, queue) |

## Decision (proposed)
Use **`fsrs` pinned to exactly `2.0.1`** (`fsrs: 2.0.1`, no caret), wrapped behind our own `Scheduler` interface in `packages/learning`. No other package depends on `fsrs` directly.

Why: it is pure Dart, so the learning package stays testable with `dart test` and no Flutter or native toolchain. It is the reference port maintained by the FSRS authors' organisation. It has no transitive dependencies beyond `meta`, and its API already accepts an explicit review time and a custom `Random`.

## Configuration
- `parameters`: the package's `defaultParameters` (FSRS-6, 21 weights), copied into our code as a named, versioned constant `fsrs6DefaultWeightsV1`, so a library upgrade cannot silently change weights.
- `desiredRetention`: 0.90. Range 0.85–0.95 later, behind an advanced setting only.
- `learningSteps`: [1 min, 10 min]; `relearningSteps`: [10 min] (library defaults). These match the spec's example, so no separate in-session repair queue is needed for scheduler semantics. The product's repair-spacing heuristic (2–5 intervening items) stays in the queue layer.
- `enableFuzzing`: true in production, using `Scheduler.customRandom` with a seeded RNG stored per session. Tests use `enableFuzzing: false` or a fixed seed.

## Integration rules
1. **Clock:** always pass `reviewDateTime` / `currentDateTime` explicitly in UTC. The wrapper never lets the library call `DateTime.now()`.
2. **Card construction:** never call `Card.create()` or rely on `Card()` defaults (they read `DateTime.now()` for `cardId` and `due`). Build `Card(cardId: …, due: …)` explicitly from stored state.
3. **IDs:** the library's `cardId` is an `int`. Our card IDs are stable strings `(concept, skill, direction, variant_group)`. Map through the persistence row ID. The library ID is never a domain identifier.
4. **"New" state:** the library has only learning / review / relearning. `new` is a domain state meaning "card exists, never scored". The first scored attempt creates the library card.
5. **Persistence:** store stability, difficulty, state, step, due and last_review, plus the scheduler config version, on every review event (before and after), so history can be replayed if the algorithm or weights change.
6. **Retrievability:** `predictRecall` delegates to `getCardRetrievability`. It returns `null` for `new` cards.
7. **Ratings:** only the domain rating mapper (LEARNING_ENGINE.md table) produces a `Rating`. UI confidence never reaches the scheduler directly.

## Verification required before "Accepted"
- Run the library's own reference-interval test (`test_review_card`: 13 ratings from 2022-11-29T12:30Z with fuzzing off) inside our package against the pinned version.
- Add our own matrix: Easy vs Hard vs Again from the same initial state, repeated spaced Easy increases interval, repeated lapses lower retrievability, no hard-coded durations.
- Cross-check 2–3 vectors against `py-fsrs` (same FSRS-6 weights) as an independent parity source. Record the exact versions.
- Dependency licence scan (MIT, transitive: `meta` BSD-3).

## Consequences
- FSRS-7 is not adopted now. Moving to `fsrs_dart` or a future `fsrs` major version is an ADR-level change, using event replay and migration tests.
- If the package goes unmaintained, the single MIT file can be vendored under `packages/learning/third_party/` with attribution, without changing the domain interface.

## Approval
- Owner: dependency `fsrs` 2.0.1 (MIT) **approved 2026-12-21** (in chat with Claude).
- Still pending: integrator (Codex): Dart SDK constraint for the workspace (the package needs `>=3.3.0`), and placing `packages/learning` as a pure Dart package in the workspace.

## Amendment 1 (2026-12-21, LRN-004)
`fsrs` 2.0.1 marks `Scheduler.customRandom` as `@visibleForTesting`, so production code cannot inject a seeded RNG. Fuzzing is therefore **off** by default (`SchedulerConfig.enableFuzzing = false`): scheduling is fully deterministic and replayable from events. The config ID stored on cards and events records `nofuzz`. Revisit only with a deterministic fuzz of our own, by ADR.
