# AG-008 / antigravity / 2026-12-22T01:17:00Z
Base SHA: 391525d (origin/main — includes PR #26 LRN-007 strugglingCardIds)
Branch / latest commit: agent/antigravity-ag-008
Status: review

Completed:
- **Learner progress read model (`app/lib/app/learner_progress_snapshot.dart`)**:
  - Exposed `strugglingCards` on `LearnerProgressSnapshot`, computed directly via `strugglingCardIds(eventsByCard)` from `package:learning` (cards missed ≥2 times in the last 5 tries or missed with `"I know this well"`, until cleared by 2 independent correct recalls in a row).
- **Review Hub "Needs practice" section (`app/lib/features/review/review_screen.dart`)**:
  - Added a dedicated **"Needs practice"** card (`Key('review_needs_practice_card')`) shown whenever `progress.strugglingCards.isNotEmpty`, even when no scheduled cards are due yet.
  - Displays non-colour-only priority icon + localized heading, ICU-plural struggling card count (`reviewNeedsPracticeCount`), clear explanation of how cards clear, Italian word chips (`Key('review_struggling_concept_${concept.id}')`), and CTA button (`Key('review_start_struggling_button')`) launching `/review-session?struggling=true`.
- **Struggling practice session (`app/lib/app/app_router.dart`, `app/lib/features/lesson/lesson_player_screen.dart`)**:
  - Wired `struggling=true` query parameter on `AppRoutes.reviewSession` into `LessonPlayerScreen(reviewMode: true, strugglingPractice: true)`.
  - Loads live `strugglingCardIds(eventsByCard)` across all lessons, maps each struggling `cardId` to its exercise with `QueueReason.misconception` (`Priority review` chip), inserts in-session repair on a miss, and records attempts through `LearningService` (scoring due cards with `capRatingForStruggle` and recording not-yet-due cards as `extraPractice` so 2 independent correct recalls in a row clear them cleanly without inflating FSRS intervals).
- **Localization (`app/l10n/app_{en,it,ne}.arb` + regenerated `app/lib/ui/l10n/`)**:
  - Added `reviewNeedsPracticeTitle`, `reviewNeedsPracticeCount` (ICU plural), `reviewNeedsPracticeDesc`, and `reviewStartNeedsPractice` in `en`, `it`, and `ne`.
- **Tests (`app/test/features/ag008_needs_practice_test.dart`)**:
  - Verifies `en`/`it`/`ne` ICU plurals, hidden state when nothing is struggling, full end-to-end Needs Practice flow for both trigger rules (2 misses in last 5 + high-confidence error) including 2-pass recovery clearing `review_needs_practice_card`, and 200% text scale on `360x800dp` with zero overflow.

Files owned/changed:
- `app/l10n/app_en.arb`
- `app/l10n/app_it.arb`
- `app/l10n/app_ne.arb`
- `app/lib/ui/l10n/app_localizations.dart`
- `app/lib/ui/l10n/app_localizations_en.dart`
- `app/lib/ui/l10n/app_localizations_it.dart`
- `app/lib/ui/l10n/app_localizations_ne.dart`
- `app/lib/app/app_router.dart`
- `app/lib/app/learner_progress_snapshot.dart`
- `app/lib/features/review/review_screen.dart`
- `app/lib/features/lesson/lesson_player_screen.dart`
- `app/test/features/ag008_needs_practice_test.dart`
- `docs/handoffs/antigravity-AG-008.md`

No edits to `app/lib/core`, `app/android`, `app/assets`, `packages/learning`, or CI; no new dependencies; no `INTERNET` permission.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (91 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+90)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter build apk --debug)`: PASSED (`app-debug.apk` built in 6.6s)

Remaining work:
- Continue M2 lessons (`CNT-005` `les_places_03` onward) as soon as PR #28 (`CNT-003`) merges into `origin/main`.

Known limitations / decisions needing approval:
- None.

Next agent instructions:
- Review and merge AG-008 PR (`agent/antigravity-ag-008` -> `main`).
