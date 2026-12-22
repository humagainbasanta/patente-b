# CNT-006 / antigravity / 2026-12-22T01:49:00Z
Base SHA: ff47d5d (agent/antigravity-cnt-005 / PR #30 — stacked for clean cumulative pack.json; merge PR #30 first)
Branch / latest commit: agent/antigravity-cnt-006
Status: review

Completed:
- **Vocabulary (`content/seed/vocabulary.json`)**: added 8 brand-new draft nouns (`voc_freno`, `voc_volante`, `voc_specchietto_retrovisore`, `voc_pneumatico`, `voc_proiettore`, `voc_cintura_di_sicurezza`, `voc_clacson`, `voc_targa`) with zero overlap across lessons (31 total concepts).
- **Lesson 4 (`content/lessons/les_vehicle_04.json`)**: `order: 4`, `topic_id: top_vehicle_parts`, 8 unique concepts, 37 steps (`8 discover`, `8 choice`, `8 listen_choice`, `8 typed`, `3 true_false`, `2 order`, zero `image_choice`), unique `ex_l4_*` IDs, same-lesson distractors, original Italian sentences, full English explanations and draft Nepali text. Typed `voc_pneumatico` accepts both `il pneumatico` and `lo pneumatico`.
- **Built pack (`app/assets/content/pack.json`)**: built via `dart run bin/build_pack.dart` and verified byte-identical via `cmp`.
- **Tests (`app/test/features/cnt006_lesson4_test.dart`)**: asserts zero concept overlap with earlier lessons, unlocks Lesson 4, and plays all 37 steps to completion (`cursor == 37`).

Files owned/changed:
- `content/seed/vocabulary.json`
- `content/lessons/les_vehicle_04.json`
- `app/assets/content/pack.json`
- `app/test/features/cnt006_lesson4_test.dart`
- `docs/handoffs/antigravity-CNT-006.md`

Tests run (exact commands + outcomes):
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`31 concepts, 4 lessons, 0 errors, 75 warnings`)
- `cmp /tmp/pack_ci.json app/assets/content/pack.json`: PASSED (byte-identical)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (94 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+93)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd app && flutter build apk --debug)`: PASSED (4.3s)

Remaining work:
- Continue with CNT-007 (`les_verbs_05`) through CNT-011 (`les_gram_09`).

Known limitations / decisions needing approval:
- Stacked on PR #30 (`agent/antigravity-cnt-005`) so `vocabulary.json` and `pack.json` merge cleanly in order.

Next agent instructions:
- Merge PR #30 first, then review and merge CNT-006 PR.
