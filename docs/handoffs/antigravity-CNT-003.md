# CNT-003 / antigravity / 2026-12-22T01:12:00Z
Base SHA: e8aad75 (origin/main — includes PR #25 AG-005b)
Branch / latest commit: agent/antigravity-cnt-003
Status: review

Completed:
- **Vocabulary (`content/seed/vocabulary.json`)**:
  - Added 7 new draft noun concepts (`voc_veicolo`, `voc_conducente`, `voc_ciclista`, `voc_passeggero`, `voc_motocicletta`, `voc_autocarro`, `voc_autobus`) with `pos: "noun"`, `article_it`, `plural_it`, natural Italian definitions, original Italian example sentences + English translations, draft Nepali meanings (`meaning_ne`), and `image_brief`s.
  - Reused existing `voc_pedone` (`il pedone`) from Lesson 1 without duplication so `pack_builder` validates cleanly with 15 unique concepts total.
- **Lesson 2 (`content/lessons/les_users_02.json`)**:
  - Authored `les_users_02` (`order: 2`, `topic_id: "top_road_users"`, title: *Gli utenti della strada e i veicoli* / *Road users and vehicles* / *सडक प्रयोगकर्ता र सवारी साधनहरू*) covering all 8 curriculum concepts from `docs/content/M2-curriculum.md`.
  - Follows `les_road_01.json` structure exactly with 37 steps and globally unique `ex_l2_*` exercise IDs:
    - 8 × `discover`
    - 8 × `choice` (`meaningRecall`, `itToSupport`, distractors drawn exclusively from this lesson)
    - 8 × `listen_choice` (`listening`, `audioToIt`)
    - 8 × `typed` (`production`, `supportToIt`, `forgive_accents: false`, `forgive_articles: true`)
    - 3 × `true_false` (`contextUsage`, original sentences — 2 Vero, 1 Falso)
    - 2 × `order` (`contextUsage`, original sentences)
    - Zero `image_choice` steps (no reviewed images yet).
  - Provided English explanations and draft Nepali text (`prompt.ne`, `options[].text.ne`, `feedback.ne`) on every exercise (zero missing-Nepali warnings for `les_users_02`).
- **Built bundled content pack (`app/assets/content/pack.json`)**:
  - Built via `cd tools/content && dart run bin/build_pack.dart` and verified byte-for-byte identical via `--out /tmp/pack_ci.json && cmp`.
- **Tests**:
  - Added `app/test/features/cnt003_lesson2_test.dart`: unlocks `les_users_02` after Lesson 1 on Home and plays all 37 steps to completion (`Session complete`), verifying every exercise type, session cursor (`37`), and persisted `LearningService` card state.
  - Updated `app/test/core/content/content_repository_test.dart`, `tools/content/test/pack_builder_test.dart`, `app/test/features/dictionary_progress_exam_test.dart`, and `app/test/app/app_wiring_test.dart` so multi-lesson packs work cleanly across all future M2 lessons (Lessons 2–9) without breaking single-lesson assumptions.

Files owned/changed:
- `content/seed/vocabulary.json`
- `content/lessons/les_users_02.json`
- `app/assets/content/pack.json`
- `app/test/features/cnt003_lesson2_test.dart`
- `app/test/core/content/content_repository_test.dart`
- `app/test/features/dictionary_progress_exam_test.dart`
- `app/test/app/app_wiring_test.dart`
- `tools/content/test/pack_builder_test.dart`
- `docs/handoffs/antigravity-CNT-003.md`

No new dependencies; no edits to `app/lib/core`, `app/android`, or CI; no `INTERNET` permission in the main manifest.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (89 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`15 concepts, 2 lessons, 0 errors, 59 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)`: PASSED (byte-identical)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+87)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+123)
- `(cd app && flutter build apk --debug)`: PASSED (`app-debug.apk` built in 6.6s)

Remaining work:
- Next lessons in M2 curriculum order (`CNT-005` `les_places_03` through `CNT-011` and `CNT-004`), plus `AG-008` ("Needs practice" in Review Hub) once PR #26 (`LRN-007`) merges.

Known limitations / decisions needing approval:
- All Italian and Nepali content in `les_users_02` and `vocabulary.json` is marked `status: "draft"` pending human/integrator review.
- `voc_pedone` is shared between `les_road_01` and `les_users_02` (unique `ex_l2_*` step IDs prevent collisions).

Next agent instructions:
- Review Italian/Nepali copy and merge CNT-003 PR (`agent/antigravity-cnt-003` -> `main`).
