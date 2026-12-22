# AG-011F / antigravity / 2026-12-22T23:31:00Z
Base SHA: f4f89bd (stacked on PR #51 `agent/antigravity-ag-011e`)
Branch / latest commit: agent/antigravity-ag-011f (pending commit)
Status: review

## Completed
1. **Content generator & validator (`tools/content/lib/sign_lessons_builder.dart`, `tools/content/bin/build_sign_lessons.dart`, `build_pack.dart`)**:
   - Built deterministic generator reading `content/signs/signs.json` and `content/official/quiz_ab.json` to emit `content/signs/sign_lessons.json` and sync `app/assets/signs/sign_lessons.json` (never hand-authored, always stays in sync).
   - Generates all **9 ordered road-sign lessons** (`375` total steps): Pericolo (10 signs), Precedenza (8), Divieto (10), Obbligo (10), Indicazione (10), Pannelli integrativi (10), Lavori (10), Segnaletica orizzontale (10), Semafori (8) — selecting the most exam-relevant signs first (highest `quiz_ids` count).
   - Each lesson batches signs in groups of 4 (`discover`, `pick_name`, `pick_sign`, `listen_pick`) followed by **3 official Vero/Falso questions** (`official_tf`) linked directly to those signs.
   - Wired `validateSignLessons` and `syncSignLessonsAsset` into `tools/content/bin/build_pack.dart` (verifies all 9 lessons, 8–12 signs each, valid sign & option IDs, 3+ valid official quiz IDs, and bundled JSON byte-identity).
2. **Learn path Road-signs chapter (`app/lib/features/home/home_screen.dart`, `app/lib/core/content/sign_lessons_repository.dart`, `providers.dart`, `app_router.dart`)**:
   - Added final chapter **Chapter 9 · Segnali stradali / Road signs** (`Key('home_unit_unit_road_signs')`) on the Learn path listing all 9 sign lessons with step progress bars, sign counts, Start / Resume / Practise again CTAs, and completion counts.
   - Added `SignLessonsRepository`, `signLessonsRepositoryProvider`, `signLessonSessionsProvider`, and `/sign-lesson/:lessonId` route.
3. **Road-signs lesson player (`app/lib/features/signs/sign_lesson_player_screen.dart`)**:
   - Plays all 5 step types:
     - `discover`: real road sign image, Italian name, one-shot auto-play pronunciation (`AG-011D`), EN & NE meaning, optional DPR 495/1992 reference.
     - `pick_name`: sign image → pick Italian name (4 options, records FSRS attempt on `sign:<id>`).
     - `pick_sign`: Italian name → pick matching sign image (2×2 grid, records FSRS attempt).
     - `listen_pick`: auto-play Italian audio → pick matching sign image (2×2 grid, records FSRS attempt).
     - `official_tf`: 3 official Ministry Vero/Falso questions with figure, `OfficialExplanationSection` (Part C "Why?" explanation + "About this sign" link to `SignDetailScreen`), tappable `WordHelpRow`, and `LearningService` attempt recording.
   - Persists step cursor via `LearnerStore.putSession('sign_lesson:<id>')` and bumps `progressRevisionProvider`.
   - Added localized strings across `app/l10n/app_{en,it,ne}.arb` and regenerated `app_localizations*.dart`.
4. **Tests**:
   - `tools/content/test/sign_lessons_builder_test.dart`: unit tests for exam-relevance prioritization, all 5 step types, 3 `official_tf` steps, and real repo `sign_lessons.json` validation.
   - `app/test/features/ag011f_road_signs_chapter_test.dart`: verifies all 9 bundled sign lessons, Home Learn path Chapter 9 rendering, and playing a full road-signs lesson (`sign_les_02_precedenza`, 35 steps) end-to-end with auto-play, Part C explanation, About this sign link, and persisted completion cursor.

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed ...` -> exit 0 (143 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 3.2s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (0 errors) + byte-identical `pack.json`
- `(cd tools/content && dart test)` -> exit 0 (`+40: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+131: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 10.7s)

## Remaining work
- None! All parts A–F of `docs/handoffs/AG-011-learning-upgrade.md` are complete and open as PRs.

---

# AG-011F (278-sign rebuild after merging main) / antigravity / 2026-12-22T23:43:59Z
Base SHA: 6d45b3b (`origin/main`, includes PR #49 curated 278-sign set and PR #51 AG-011E)
Branch / latest commit: agent/antigravity-ag-011f (merge commit `79c1aaa`, fix commit pending)
Status: review

## Completed
- Merged `origin/main` cleanly into `agent/antigravity-ag-011f` (no rebase, no force push, zero merge conflicts).
- Re-ran `tools/content/bin/build_sign_lessons.dart` against the curated 278-sign `content/signs/signs.json`, regenerating `content/signs/sign_lessons.json` and `app/assets/signs/sign_lessons.json` (**9 road-sign lessons, 367 total steps**, all target & distractor `option_sign_ids` drawn strictly from the 278 bundled signs; 0 unknown `sign_id` errors).
- Updated `validateSignLessonsData` minimum signs-per-lesson bound in `tools/content/lib/sign_lessons_builder.dart` from `8..12` to `4..12` (and `app/test/features/ag011f_road_signs_chapter_test.dart` to `7..12`) because the curated `lights` (`Semafori`) group now has 7 signs (all 7 included in `sign_les_09_semafori`; lessons 1–8 have 8–10 signs).
- Re-ran `build_pack.dart` and verified `app/assets/content/pack.json` is byte-identical.

## Files owned/changed
- `content/signs/sign_lessons.json`
- `app/assets/signs/sign_lessons.json`
- `tools/content/lib/sign_lessons_builder.dart`
- `app/test/features/ag011f_road_signs_chapter_test.dart`
- `docs/handoffs/antigravity-AG-011F.md`

## Tests run (exact commands + outcomes)
- `cd tools/content && dart run bin/build_sign_lessons.dart && dart run bin/build_pack.dart && dart run bin/build_pack.dart --check && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json && rm -f /tmp/pack_ci.json` -> exit 0 (`Generated 9 road-sign lessons (367 total steps)`, `150 concepts, 15 lessons, 0 errors, 497 warnings`, byte-identical `pack.json`)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/bin tools/content/test` -> exit 0 (`Formatted 143 files (0 changed)`)
- `(cd tools/content && dart analyze && dart test)` -> exit 0 (`No issues found!`, `+40: All tests passed!`)
- `(cd packages/learning && dart analyze && dart test)` -> exit 0 (`No issues found!`, `+135: All tests passed!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.5s)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+131: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 10.7s)

## Remaining work
- None; ready for PR #52 merge.
