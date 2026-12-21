# LRN-001 / Claude / 2026-12-21 UTC
Base SHA: 0bf853b (main: "docs: establish product blueprint and agent contracts")
Branch / latest commit: agent/claude-learning (worktree ../patente-claude); see `git log`
Status: active. Owner approved `fsrs` 2.0.1 on 2026-12-21; blocked on the Dart SDK for code

Completed:
- Repository bootstrapped by Claude at owner's request: `git init -b main`, planning pack committed at root, worktrees created for codex, claude, antigravity and muse (`agent/<name>-<area>` from 0bf853b).
- Evaluated FSRS Dart candidates (pub.dev metadata + source of `fsrs` 2.0.1). Proposed ADR `docs/adr/0002-fsrs-scheduler-library.md`.

Files owned/changed: docs/adr/0002-fsrs-scheduler-library.md, docs/handoffs/claude-LRN-001.md

Tests run: none. The Dart SDK and Flutter are not installed on this machine (`which dart flutter` → not found), so no code was written.

Remaining work / proposed issue plan (Claude scope, `packages/learning`, pure Dart, test-first):
- LRN-001 ADR approval; reference-vector tests against pinned `fsrs 2.0.1` (blocked: Dart SDK, approval).
- LRN-002 Package scaffold, `Rating`/`Confidence` types and rating mapper (wrong+Easy → Again, hint → Again with assisted success logged, no rating → Good, preview → no scheduling).
- LRN-003 Deterministic grader: boolean/option ID, typed Italian normalisation (NFC, trim, case-fold, apostrophes, aliases; accent/article errors flagged, no edit-distance pass on negation or safety terms), token-order alternates.
- LRN-004 `recordAttempt` domain service against fake repositories: idempotent attempt ID, preview, extra practice, single-step undo via compensating event.
- LRN-005 Due-queue selection (priority tiers, starvation guard, 70/30 heuristic, sibling bury, backlog new-card limit).
- LRN-006 Mastery labels and exam scoring (30 questions, ≤3 errors passes, 4 fails; unanswered counts as wrong; configurable policy).
Dependencies: Codex for workspace layout and SDK pin; schemas/ADR 0001 for card and review-event shapes; Muse for sample exercise fixtures.

Known limitations / decisions needing approval:
- ~~Add `fsrs: 2.0.1` (MIT)~~: approved by owner 2026-12-21.
- Install the Dart SDK (or Flutter, which bundles it) on this machine.
- ~~Push~~: resolved 2026-12-21. Owner signed in with `gh`; `main` and all four agent branches pushed to github.com/humagainbasanta/patente-b.

Next agent instructions: after approval and an SDK being available, start LRN-002 in `packages/learning` with tests first; do not touch app/, schemas/ or CI without the integrator.
