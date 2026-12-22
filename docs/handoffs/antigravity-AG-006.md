# AG-006 / antigravity / 2026-12-22T00:05:00Z
Base SHA: 5923575 (origin/main — includes PR #20 M2 board and PR #21 AG-005)
Branch / latest commit: agent/antigravity-ag-006 (rebased cleanly onto origin/main)
Status: review

Completed:
- **Multi-lesson Home & Learn Path (`app/lib/features/home/home_screen.dart`)**:
  - Renders every lesson in `content.lessons` sorted deterministically by `order` (tie-break by `id`), replacing the single-lesson assumption.
  - Displays localized lesson-count heading (`Learning path · N lessons` with ICU plurals across `en`/`it`/`ne`), per-lesson ordinal (`Lesson 1`, `Lesson 2`, ...), and non-colour-only status badges (`Locked` with lock icon, `Completed` with check icon).
  - Enforces prerequisite unlocking along curriculum order: Lesson 1 is always unlocked; Lesson `i` (`i > 0`) unlocks once Lesson `i - 1` is completed (`cursor >= steps.length`) or if Lesson `i` already has saved progress (`cursor > 0`). Locked lessons disable their CTA (`Key('home_lesson_cta_${lesson.id}')`) and show an explicit localized prerequisite hint (`Complete “...” to unlock`).
  - Tracks independent resume state (`Start lesson` / `Resume lesson` / `Practise again`), progress bar, step counter, and practiced concept pills per lesson via `lessonSessions[lesson.id]`.
- **Cross-lesson Review Hub & Player (`app/lib/features/review/review_screen.dart`, `app/lib/features/lesson/lesson_player_screen.dart`)**:
  - Review Hub shows live due count across all lessons, localized queue summary (`reviewQueueBreakdown` ICU plural), and per-lesson due breakdown chips (`Key('review_due_lesson_${lesson.id}')`) ordered by lesson `order`.
  - Review session builds `DueCandidate`s across all lessons using each lesson's real `topicId` (instead of a hardcoded Lesson 1 topic), inspects `store.eventsForCard(c.cardId)` (ignoring undone events) to flag unresolved high-confidence errors as `QueueReason.misconception`, and passes `size: dueCandidates.length.clamp(20, 200)` to `buildQueue` so all due concepts across all lessons run in one Review Hub session.
  - Preserves exact `item.cardId` on `_PlayableStep` so completing a due review always reschedules the exact due card, and surfaces a localized queue-reason chip (`Priority review`, `Learning step`, `Scheduled review`) in the player header strip.
  - Voluntary extra practice now round-robins across all lessons sorted by `order` rather than only `content.lessons.first`, and guided lesson mode defaults to `sortedLessons.first`.
- **Localization (`app/l10n/app_{en,it,ne}.arb` + regenerated `app/lib/ui/l10n/`)**:
  - Added `homePathCountHeading` (ICU plural), `homeLessonNumber`, `homeLessonLocked`, `homeLessonCompletedBadge`, `homeLessonPrerequisiteHint`, `reviewQueueBreakdown` (ICU plural), `reviewReasonLearning`, `reviewReasonMisconception`, and `reviewReasonScheduled`; updated `reviewAllCaughtUpBody`, `reviewExtraPracticeDesc`, and `reviewStartExtraPractice` to be lesson-agnostic.
- **Multi-lesson 3-lesson fixture tests (`app/test/features/ag006_multi_lesson_test.dart`)**:
  - Tested against a 3-lesson, 6-concept, 3-topic JSON pack fixture with lessons deliberately stored out of order (`3, 1, 2`):
    1. ICU plurals for new AG-006 strings in `en`, `it`, `ne`.
    2. Home renders all 3 lessons sorted `1 -> 2 -> 3`, Lesson 1 unlocked, Lessons 2 & 3 locked with prerequisite hints.
    3. Independent per-lesson resume (`Step 2 of 4` -> resumes at `3 / 4`) and sequential unlocking (finishing Lesson 1 unlocks Lesson 2 while Lesson 3 stays locked; starting Lesson 2 tracks `Step 1 of 4` independently).
    4. Review Hub runs a single session over all 3 due cards across all 3 lessons, prioritizing an unresolved high-confidence misconception from Lesson 2 (`Priority review` first), completing all 3 through `LearningService`, and clearing `store.dueCards(nowUtc)` to empty (`All caught up for now`).
    5. Multi-lesson Home and Review render with zero overflow at 200% text scale on `360x800dp`.

Files owned/changed:
- `app/l10n/app_en.arb`
- `app/l10n/app_it.arb`
- `app/l10n/app_ne.arb`
- `app/lib/ui/l10n/app_localizations.dart`
- `app/lib/ui/l10n/app_localizations_en.dart`
- `app/lib/ui/l10n/app_localizations_it.dart`
- `app/lib/ui/l10n/app_localizations_ne.dart`
- `app/lib/features/home/home_screen.dart`
- `app/lib/features/lesson/lesson_player_screen.dart`
- `app/lib/features/review/review_screen.dart`
- `app/test/features/ag006_multi_lesson_test.dart`
- `docs/handoffs/antigravity-AG-006.md`

No edits to Codex's paths (`app/lib/core`, `app/android`, `app/assets`, `.github/workflows/ci.yml`), no new dependencies, and no `INTERNET` permission in the main manifest.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: PASSED (81 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+82, all tests passed)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6, all tests passed)
- `(cd packages/learning && dart test)`: PASSED (+123, all tests passed)
- `(cd tools/content && dart test)`: PASSED (+16, all tests passed)
- `(cd app && flutter build apk --debug)`: PASSED (`app-debug.apk` built in 6.8s)

Remaining work:
- Waiting for Claude's `CNT-004` (original practice true/false bank) before starting `AG-007`.

Known limitations / decisions needing approval:
- Prerequisite unlocking uses sequential curriculum `order` (`ContentLesson` currently carries `order`, `topicId`, `conceptIds`, `steps` without explicit prerequisite IDs). If `ContentLesson` later adds explicit `prerequisiteIds`, `HomeScreen` can check those directly.
- `buildQueue` enforces ADR 0001 sibling bury (at most one due card per `conceptId` per review session); distinct due concepts across all lessons run together in one Review Hub session.

Next agent instructions:
- Review and merge AG-006 PR (`agent/antigravity-ag-006` -> `main`). Once `CNT-004` lands on `main`, Antigravity will start `AG-007` on a fresh branch from `origin/main`.
