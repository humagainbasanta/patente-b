# LRN-002 / Claude / 2026-12-21 UTC
Base SHA: 34444a0 (agent/claude-learning)
Branch / latest commit: agent/claude-learning; see `git log`
Status: review

Completed:
- Dart SDK 3.14.4 (stable, macos_arm64) installed at `~/.local/dart-sdk` from the official archive (storage.googleapis.com/dart-archive), SHA-256 verified. Homebrew install was refused (it demands Xcode 27; machine has 26.1.1). `~/.local/dart-sdk/bin` is not on PATH; use the full path or add it. Dart analytics disabled.
- `packages/learning` scaffolded as a pure Dart package: `fsrs: 2.0.1` (exact, owner-approved), `meta: ^1.15.0` (already a transitive dependency of fsrs; declared because we import it), dev: `test ^1.25.0`, `lints ^6.1.0`. Lockfile committed. Resolved: fsrs 2.0.1, meta 1.19.0, test 1.34.0, lints 6.1.0.
- LRN-001 verification (partial): `test/fsrs_reference_test.dart` reproduces the upstream reference vectors (13-rating interval history, memory state S=49.4472 / D=6.8271, Easy clamp) against the pinned version, checks the ADR 0002 defaults, and checks the LEARNING_ENGINE.md properties (Again<=Hard<=Good<=Easy due order, review lapse -> relearning, repeated spaced Easy grows the interval, lapses lower stability and recall, determinism with a seeded RNG and injected clock, UTC output).
- LRN-002: `mapRating` implements the LEARNING_ENGINE.md rating table, test-first (`test/rating_mapper_test.dart`). `toFsrsRating` is the single domain -> fsrs conversion.

Decisions made (please review):
- "High-confidence error" = Grade.incorrect with Confidence.knowWell only ("I understand this" is not treated as high confidence; skipped is never one).
- Revealed-before-recall is never "assisted success", even if hinted too; only a hinted correct answer without reveal is.
- Discovery mode returns `rating: null` for every grade; confidence is still recorded as familiarity.

Files owned/changed: packages/learning/** (pubspec.yaml, pubspec.lock, analysis_options.yaml, README.md, lib/learning.dart, lib/src/rating.dart, lib/src/fsrs_adapter.dart, test/fsrs_reference_test.dart, test/rating_mapper_test.dart), docs/handoffs/claude-LRN-002.md

Tests run (in packages/learning, dart = ~/.local/dart-sdk/bin/dart):
- `dart format --set-exit-if-changed .` -> 0 changed
- `dart analyze --fatal-infos` -> No issues found
- `dart test` -> +37: All tests passed (10 fsrs reference/property, 27 rating mapper)

Remaining work:
- LRN-001: cross-check 2–3 vectors against py-fsrs independently (not done: no Python fsrs installed); integrator sign-off on SDK constraint and workspace layout.
- `Scheduler` domain wrapper (`review`, `predictRecall`) waits for ADR 0001 card-state / review-event shapes so it does not fork persistence contracts.
- LRN-003 grader, LRN-004 recordAttempt with fakes, LRN-005 due queue, LRN-006 mastery and exam scoring (see claude-LRN-001.md).

Known limitations: nothing pushed (no GitHub credentials on this machine). No CI yet (Codex).

Next agent instructions: run the four commands above in packages/learning before changing anything. Start LRN-003 (deterministic grader) test-first; it has no dependency on ADR 0001.
