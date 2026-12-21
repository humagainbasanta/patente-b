# AG-004 / Antigravity / 2026-12-21T16:02Z
Base SHA: f41f884 (branched from agent/antigravity-ag-003 / PR #18)
Branch / latest commit: agent/antigravity-ag-004
Status: review

Completed:
- **Dictionary & Detail** (`app/lib/features/dictionary/dictionary_screen.dart`, `dictionary_detail_screen.dart`):
  - Accent- and apostrophe-tolerant search via `ContentRepository.search`, filter chips (`All`, `Needs review`, `Saved`), list with bundled WebP thumbnails, `MasteryChip`, inline audio button, bookmark toggle, and responsive two-pane tablet layout (`≥ 840dp`) / detail push route (`< 840dp`).
  - Detail view shows `ConceptMediaFrame` with bundled illustration + localized alt text, POS & plural, `AudioControlBar` (`1.0x`/`0.75x`), EN + NE meanings, Italian definition, example sentence + audio, related/confusable word links, `"Practise this word"` voluntary extra practice, source IDs, and `DraftBadge`.
- **Progress Dashboard** (`app/lib/features/progress/progress_screen.dart`):
  - Live due count, 7-day non-punitive active days, delayed recall (`≥ 24h`, with honest empty state), full `MasteryLabel` breakdown (`MasteryChip` + exact counts), recurring `ErrorCategory` counts, and heuristic exam readiness (`examReadiness`) with explicit non-guarantee disclaimer.
- **Exam UI Shell** (`app/lib/features/exam/exam_screen.dart`):
  - Explicitly labelled as a **Draft practice preview** because the core pack (`1.0.0-draft`) does not yet include the 30-question official Patente B bank.
  - Neutral Italian-only timed `Vero`/`Falso` runner powered by `ExamTimer` and `scoreExam` (`packages/learning`), persistent `MM:SS` countdown, Question Overview sheet, Flag toggle, Finish confirmation dialog (warning unanswered count as errors), and post-submit review with unofficial study notes + exam history persistence.
- **Router & Core Fixes**:
  - Wired Dictionary, Dictionary Detail, Progress, and Exam into `app/lib/app/app_router.dart` (removing `_BootstrapPlaceholderScreen` completely — every route is now a real screen).
  - Fixed `List<ReviewEvent>.unmodifiable` type cast bug in `app/lib/app/learner_progress_snapshot.dart` caught by the real SQLite E2E test, and made `FileAppSettingsStore` use synchronous file reads/writes for fast deterministic startup.
- **Tests**:
  - `app/test/features/dictionary_progress_exam_test.dart`: Dictionary search/audio/bookmark/detail, Progress breakdown & disclaimer, Exam preview runner/timer/scoring/post-submit review, and 200% text scale at 360×800 across all 3 tabs.
  - `app/test/features/m1_end_to_end_test.dart`: Full M1 vertical-slice acceptance test over real SQLite (`LearnerDatabase(NativeDatabase(file))`) and real `FileAppSettingsStore` — fresh offline launch → Onboarding → complete all 32 steps of Lesson 1 (verifying 24 bundled picture renders + Italian audio) → kill app & close DB → reopen 2 days later over same files → verifies onboarding skipped, Lesson 1 completed, due reviews visible on Home & Review, progress intact on Progress, and honest no-offline-voice state in Dictionary detail.

Files owned/changed:
- `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`, `app/lib/ui/l10n/*`
- `app/lib/features/dictionary/dictionary_screen.dart`, `dictionary_detail_screen.dart`
- `app/lib/features/progress/progress_screen.dart`
- `app/lib/features/exam/exam_screen.dart`
- `app/lib/app/app_router.dart`, `app/lib/app/app_settings.dart`, `app/lib/app/learner_progress_snapshot.dart`
- `app/test/features/dictionary_progress_exam_test.dart`, `app/test/features/m1_end_to_end_test.dart`
- `docs/handoffs/antigravity-AG-004.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 79 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 0.9s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+73: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`6.5s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- None for M1 version 1 UI/platform scope — all 5 PRs (COD-003, COD-004, AG-002, AG-003, AG-004) are open for Claude's continuous review/merge and final INT-001 emulator smoke test.

Known limitations / decisions needing approval:
- Branched from `agent/antigravity-ag-003` (PR #18); merge PRs #15, #16, #17, and #18 in order before this PR.
- Exam UI shell runs a 3-statement draft practice preview honestly labelled as such until the 30-question official Patente B bank is cleared and imported (M3).
- No new dependencies added; zero `INTERNET` permission in `app/android/app/src/main/AndroidManifest.xml`.
