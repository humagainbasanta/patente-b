# AG-003 / Antigravity / 2026-12-21T15:55Z
Base SHA: 77da556 (branched from agent/antigravity-ag-002 / PR #17)
Branch / latest commit: agent/antigravity-ag-003
Status: review

Completed:
- **Lesson & Review Player** (`app/lib/features/lesson/lesson_player_screen.dart`, `app/lib/features/lesson/lesson_step_helpers.dart`):
  - Supports all 7 Lesson 1 exercise types from `app/assets/content/pack.json`: `discover` (bundled WebP image + audio + meaning + plural + definition + example), `choice`, `image_choice` (2×2 grid of bundled WebP pictures with localized `altText` semantics and `A–D` badges), `listen_choice` (hides Italian transcript until feedback + offers `"Skip listening step"` when offline Italian voice is unavailable), `typed` (with Italian quick-accent bar `à è é ì ò ù '` and optional article hint), `true_false` (`Vero` / `Falso`), and `order` (accessible tap token bank + answer tray + Clear).
  - Grades deterministically via `LearningService.recordAttempt` (no duplicate UI grader), persists atomic events and `SessionState` cursor for exit/resume, commits 3 explicit `Confidence` buttons (`ConfidenceRatingBar`) with scheduler-override transparency and Continue default, supports single-step `Undo` via `LearningService.undoLast`, re-inserts missed items in-session via `insertRepair`, saves local issue reports, and ends with a Session Recap screen.
- **Review Hub** (`app/lib/features/review/review_screen.dart`):
  - Tab 2 showing live due count, `"Start review session"` launching a `buildQueue`-driven due review session, voluntary extra practice (`voluntaryExtraPractice: true` — never inflates scheduling), and saved bookmarks link.
- **Localisation & Router**: Added EN/IT/NE ARB strings for Lesson & Review Player; wired `/lesson/:lessonId`, `/review`, and `/review-session` in `app/lib/app/app_router.dart`.
- **Tests** (`app/test/features/lesson_player_test.dart`):
  - Full 32-step Lesson 1 walkthrough verifying all 4 `image_choice` screens render 4 bundled images, all exercise types grade through `LearningService`, confidence ratings persist scored cards, `Undo` restores prior step and compensates event, and Review Hub launches due reviews.

Files owned/changed:
- `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`, `app/lib/ui/l10n/*`
- `app/lib/features/lesson/lesson_step_helpers.dart`
- `app/lib/features/lesson/lesson_player_screen.dart`
- `app/lib/features/review/review_screen.dart`
- `app/lib/app/app_router.dart`
- `app/test/features/lesson_player_test.dart`
- `docs/handoffs/antigravity-AG-003.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 73 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 0.8s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+68: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`6.2s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Proceed directly to AG-004 (`agent/antigravity-ag-004`) for Dictionary, Progress, Exam UI shell, and the end-to-end persistence/reopen test.

Known limitations / decisions needing approval:
- Branched from `agent/antigravity-ag-002` (PR #17); merge PRs #15, #16, #17 first.
- No new dependencies added.
