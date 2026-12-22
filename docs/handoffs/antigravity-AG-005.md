# AG-005 / Antigravity / 2026-12-21T23:56Z
Base SHA: 6e4ff21 (origin/main after M1)
Branch / latest commit: agent/antigravity-ag-005
Status: review

Completed:
- **ICU plurals across `en`, `it`, and `ne`** (`app/l10n/app_{en,it,ne}.arb`, regenerated `app/lib/ui/l10n/`):
  - Converted all count strings to proper ICU plural forms: `homeDueTitle` ("1 card due for review" / "2 cards due for review", "1 scheda da ripassare" / "2 schede da ripassare", "दोहोर्‍याउन बाँकी 1 कार्ड" / "दोहोर्‍याउन बाँकी 2 कार्डहरू"), `navDueBadgeSemantics`, `homeGoalSummary`, `homeConceptsPractised`, `lessonCompleteSummary`, `reviewBookmarkedTitle`, `examFinishDialogBody`, plus new pluralized `homeWeeklyDaysSemantics`, `examErrorCount`, and `progressMocksCompleted` replacing remaining hardcoded count strings in `home_screen.dart`, `exam_screen.dart`, and `progress_screen.dart`.
- **Primary action visible without scrolling on 360dp phones at 1.0× and 2.0× text** (`app/lib/features/lesson/lesson_player_screen.dart`):
  - Refactored feedback presentation into a docked bottom Feedback Sheet (`_buildDockedFeedbackSheet`) outside the exercise `SingleChildScrollView`, with its own scrollable body (verdict banner, error chips, explanation, audio bar, 3 confidence buttons, report) and a permanently pinned `"Continue"` primary button (`Key('feedback_continue_button')`) at the bottom edge.
  - Kept the pre-check action bar (`Check` / `Continue`) compactly pinned outside the exercise scroll view and tightened `image_choice` grid aspect ratio (`1.25`) so primary CTAs stay inside `0..800dp` on a `360×800dp` viewport at both `1.0x` and `2.0x` text scale with zero scrolling.
- **Settings "Reset progress" with confirmation dialog**:
  - Updated Settings reset CTA & confirmation dialog copy to `"Reset progress"` / `"Reset progress?"` (`en`/`it`/`ne`) and verified cancel-preserves-data and confirm-clears-SQLite behavior over real `DriftLearnerStore` + `FileAppSettingsStore`.
- **Tests** (`app/test/features/ag005_polish_test.dart`, updated `onboarding_home_settings_test.dart`):
  - Unit tests asserting singular/plural ICU outputs across `en`, `it`, and `ne`.
  - Geometry tests asserting `Check` and feedback sheet `Continue` rects stay strictly inside `360×800dp` without scrolling on `image_choice` at both `1.0x` and `2.0x` text scale.
  - Real SQLite `DriftLearnerStore` test confirming `"Reset progress"` cancel keeps due cards and confirm wipes cards, sessions, and bookmarks while keeping onboarding completed.

Files owned/changed:
- `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`, `app/lib/ui/l10n/*`
- `app/lib/features/lesson/lesson_player_screen.dart`
- `app/lib/features/home/home_screen.dart`, `app/lib/features/exam/exam_screen.dart`, `app/lib/features/progress/progress_screen.dart`
- `app/test/features/ag005_polish_test.dart`, `app/test/features/onboarding_home_settings_test.dart`
- `docs/handoffs/antigravity-AG-005.md`
- Stayed strictly out of `app/lib/core`, `app/android`, `app/assets`, and `.github/workflows/ci.yml`.

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 80 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 1.4s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --timeout 60s --exclude-tags golden)`: exit 0 (`+77: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --timeout 60s --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`13.0s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Proceed directly to AG-006 (`agent/antigravity-ag-006`) for multi-lesson path and full multi-lesson due review session.

Known limitations / decisions needing approval:
- No new dependencies added.
