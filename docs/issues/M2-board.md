# M2 board — testable pilot (owner priority: "at least a testable app")

M1 is done: main 6e4ff21 runs Lesson 1 offline end to end (emulator-verified 2026-12-21).
M2 order puts anything that helps the owner test on a real phone first.
Same rules as M1: ADR 0001 dependencies only, no INTERNET in the main manifest,
one PR per task, full gate + handoff in docs/handoffs/<agent>-<ID>.md, Claude reviews and merges.

| ID | Owner | Title | Depends on | Status |
|---|---|---|---|---|
| COD-005 | Codex | Small installable release APKs: `flutter build apk --release --split-per-abi`; release signing reads `android/key.properties` (gitignored, never committed) and falls back to the debug key when absent; R8/shrink on; CI builds release APKs and uploads the arm64 one as an artifact; document install steps in app/README.md | — | ready |
| COD-006 | Codex | Learner data safety: exclude the learner DB from Android auto-backup (data_extraction_rules + full_backup_content), plus local export/import of progress to a JSON file the user picks (no network), with round-trip test | — | ready |
| COD-007 | Codex | Content pack versioning: app detects a newer bundled pack on upgrade and keeps learner progress (stable card ids); upgrade test from pack v1 → v2 | COD-005 | after COD-005 |
| AG-005 | Antigravity | Polish from emulator smoke test: ICU plurals for counts ("1 card due" / "2 cards due") in en/it/ne; keep primary action (Check/Continue) visible without scrolling on 360dp at 1.0× and 2.0× text; Settings → "Reset progress" with confirmation | — | ready |
| AG-006 | Antigravity | Multi-lesson path: home/module list renders N lessons from the pack in `order`, shows locked/unlocked by prerequisite, resume per lesson; Review hub session over all due cards | AG-005 | after AG-005 |
| AG-007 | Antigravity | Practice quiz: run the draft exam UI on the pack's original practice true/false items (labelled draft practice, never "official"), with timer and score report | CNT-004 | after CNT-004 |
| CNT-003 | Claude | Lessons 2–4 (road users, signs-free rules vocabulary, basic verbs) ~24 terms, with image briefs for Codex | — | in progress |
| CNT-004 | Claude | Original practice true/false bank (draft, clearly not the official bank) tagged by topic | CNT-003 | |
| IMG-002 | Codex | Illustrations for CNT-003 terms from the brief Claude writes (same process as Lesson 1, outside the repo) | CNT-003 brief | after brief |

Not in M2: on-device image or text generation (that is M4, optional local AI, and gated on
device benchmarks); the official question bank (needs validated rights, M3).
