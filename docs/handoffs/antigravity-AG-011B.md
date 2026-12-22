# AG-011B / antigravity / 2026-12-22T23:06:00Z
Base SHA: c86cd05 (origin/main)
Branch / latest commit: agent/antigravity-ag-011b (pending commit)
Status: review

## Completed
1. **Drift schema v3 (`app/lib/core/db/learner_database.dart` + regenerated `learner_database.g.dart`)**:
   - Added `ExamSimulations` table (`kind`, `completedAtUtcUs`, `durationSeconds`, `totalQuestions`, `correct`, `wrong`, `unanswered`, `errors`, `passed`, `wrongQuestionIdsJson`, `unansweredQuestionIdsJson`) and `ChapterPracticeSessions` table (`chapterId`, `completedAtUtcUs`, `answered`, `correct`, `wrong`) with migration `v2 -> v3` and descending-time indexes.
   - Created `app/lib/core/db/exam_history_store.dart` with `ExamSimulationRecord`, `ChapterPracticeRecord`, `ExamTrendStats`, `DriftExamHistoryStore`, and `InMemoryExamHistoryStore` (and wired `examHistoryStoreProvider`, `examHistoryProvider`, and `chapterPracticeHistoryProvider` in `app/lib/app/providers.dart`, plus Settings reset clearing both tables).
2. **Exam tab History card, `CustomPainter` trend chart, & tap-to-review mistakes**:
   - `ExamSimulationScreen` now saves every finished simulation (date, elapsed duration, correct, wrong, unanswered, errors, pass/fail, wrong & unanswered question IDs) into Drift via `examHistoryStoreProvider`.
   - Built `ExamTrendChart` (`app/lib/features/exam/exam_trend_chart.dart`) with pure `CustomPainter` (no chart package): plots `% correct` oldest → newest with a dashed 90% pass line, green/red pass/fail dots, and displays the average of the first N (up to 5) vs last N (up to 5) simulations (`Key('exam_trend_summary')`).
   - Built `ExamHistoryDetailScreen` (`app/lib/features/exam/exam_history_detail_screen.dart`): tapping any past simulation in the newest-first History card (`Key('exam_history_card')`) opens its full score/date/duration summary and all wrong/unanswered questions with figures and tappable Word help.
3. **Chapter-practice sessions over time**:
   - `ExamScreen` tracks answered/correct counts per chapter-practice session and persists a `ChapterPracticeRecord` on exiting/finishing chapter practice (including system back via `PopScope`).
   - Each chapter row (`_ChapterCard`) shows per-chapter session `% correct` over time (`Key('exam_chapter_trend_<chapterId>')`, e.g. `2 sessions: 50% → 100%`).
   - Added localized strings across `app/l10n/app_{en,it,ne}.arb` and regenerated `app_localizations*.dart`.
4. **Tests & golden**:
   - Updated `app/test/core/db/learner_database_migration_test.dart` for `v1 -> v3` upgrade + Drift history inserts.
   - Added `app/test/features/ag011b_exam_history_test.dart` (Drift persistence, newest-first order, first-5 vs last-5 math, trend chart widget, tap-to-review mistakes, chapter practice sessions over time).
   - Added golden `app/test/ui/exam_history_golden_test.dart` (`app/test/ui/goldens/exam_history_trend_light_en.png`).

## Files owned/changed
- `app/lib/core/db/learner_database.dart`, `learner_database.g.dart`
- `app/lib/core/db/exam_history_store.dart`
- `app/lib/app/providers.dart`, `learner_progress_snapshot.dart`
- `app/lib/features/exam/exam_simulation_screen.dart`, `exam_screen.dart`, `exam_trend_chart.dart`, `exam_history_detail_screen.dart`
- `app/l10n/app_{en,it,ne}.arb` + `app/lib/ui/l10n/app_localizations*.dart`
- `app/test/core/db/learner_database_migration_test.dart`
- `app/test/features/ag011b_exam_history_test.dart`
- `app/test/ui/exam_history_golden_test.dart` + `app/test/ui/goldens/exam_history_trend_light_en.png`
- `docs/handoffs/antigravity-AG-011B.md`

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed ...` -> exit 0 (130 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.9s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`150 concepts, 15 lessons, 0 errors, 777 warnings`)
- byte-identical `app/assets/content/pack.json` -> exit 0
- `(cd tools/content && dart test)` -> exit 0 (`+36: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+120: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 16.0s)

## Remaining work
- Parts C–F of `docs/handoffs/AG-011-learning-upgrade.md` (proceeding to AG-011C next).
