# CNT-005 / antigravity / 2026-12-22T01:47:00Z
Base SHA: 2d2a25f (origin/main)
Branch / latest commit: agent/antigravity-cnt-005
Status: review

Completed:
- **Vocabulary (`content/seed/vocabulary.json`)**: added 8 brand-new draft nouns (`voc_curva`, `voc_dosso`, `voc_galleria`, `voc_passaggio_a_livello`, `voc_autostrada`, `voc_banchina`, `voc_parcheggio`, `voc_piazzola_di_sosta`) — replaced `l'incrocio` (already taught in Lesson 1) with `la piazzola di sosta` so every concept is 100% new with zero overlap across lessons (23 total concepts).
- **Lesson 3 (`content/lessons/les_places_03.json`)**: `order: 3`, `topic_id: top_road_places`, 8 unique concepts, 37 steps (`8 discover`, `8 choice`, `8 listen_choice`, `8 typed`, `3 true_false`, `2 order`, zero `image_choice`), unique `ex_l3_*` IDs, same-lesson distractors, original Italian sentences, full English explanations and draft Nepali text.
- **Built pack (`app/assets/content/pack.json`)**: built via `dart run bin/build_pack.dart` and verified byte-identical via `cmp`.
- **Tests (`app/test/features/cnt005_lesson3_test.dart`)**: asserts zero concept overlap with earlier lessons, unlocks Lesson 3, and plays all 37 steps to completion (`cursor == 37`).

Files owned/changed:
- `content/seed/vocabulary.json`
- `content/lessons/les_places_03.json`
- `app/assets/content/pack.json`
- `app/test/features/cnt005_lesson3_test.dart`
- `docs/handoffs/antigravity-CNT-005.md`

Tests run (exact commands + outcomes):
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`23 concepts, 3 lessons, 0 errors, 67 warnings`)
- `cmp /tmp/pack_ci.json app/assets/content/pack.json`: PASSED (byte-identical)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (93 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+92)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd app && flutter build apk --debug)`: PASSED (6.5s)

Remaining work:
- Continue with CNT-006 (`les_vehicle_04`) through CNT-011 (`les_gram_09`).

Known limitations / decisions needing approval:
- Replaced `l'incrocio` (already in `les_road_01`) with `la piazzola di sosta` (`voc_piazzola_di_sosta`) per the 8-new-concepts-per-lesson rule.

Next agent instructions:
- Review Italian/Nepali copy and merge CNT-005 PR.
