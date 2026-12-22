# CNT-010 / antigravity / 2026-12-22T02:17:30Z
Base SHA: 95c3dbf (agent/antigravity-cnt-009 / PR #35 — stacked for clean cumulative pack.json; merge PR #30 -> #31 -> #32 -> #34 -> #35 first)
Branch / latest commit: agent/antigravity-cnt-010
Status: review

Completed:
- **Vocabulary (`content/seed/vocabulary.json`)**: added 8 brand-new draft adverbs (`voc_sempre`, `voc_mai`, `voc_solo`, `voc_anche`, `voc_subito`, `voc_lentamente`, `voc_prima`, `voc_dopo`) with `pos: "adverb"`, empty `image_brief`, Italian definitions, original Patente-style Italian examples + English translations, and draft Nepali meanings (`voc_solo` accepts both `solo` and `soltanto`; zero overlap across lessons, 63 total concepts).
- **Lesson 8 (`content/lessons/les_adv_08.json`)**: `order: 8`, `topic_id: top_exam_adverbs`, 8 unique adverbs, 37 steps (`8 discover`, `8 choice`, `8 listen_choice`, `8 typed`, `3 true_false` highlighting exam-trap words `solo`, `mai`, `sempre`, `2 order`, zero `image_choice`), unique `ex_l8_*` IDs, same-lesson distractors, original Italian sentences, full English explanations and draft Nepali text.
- **Built pack (`app/assets/content/pack.json`)**: built via `dart run bin/build_pack.dart` and verified byte-identical via `cmp`.
- **Tests (`app/test/features/cnt010_lesson8_test.dart`)**: asserts zero concept overlap with earlier lessons, unlocks Lesson 8, and plays all 37 steps to completion (`cursor == 37`).

Files owned/changed:
- `content/seed/vocabulary.json`
- `content/lessons/les_adv_08.json`
- `app/assets/content/pack.json`
- `app/test/features/cnt010_lesson8_test.dart`
- `docs/handoffs/antigravity-CNT-010.md`

Tests run (exact commands + outcomes):
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`63 concepts, 8 lessons, 0 errors, 107 warnings`)
- `cmp /tmp/pack_ci.json app/assets/content/pack.json`: PASSED (byte-identical)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (98 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+97)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd app && flutter build apk --debug)`: PASSED (5.2s)

Remaining work:
- Final M2 lesson: CNT-011 (`les_gram_09` — negation and obligation).

Known limitations / decisions needing approval:
- Stacked on PR #35 (`agent/antigravity-cnt-009`) so `vocabulary.json` and `pack.json` merge cleanly in order.

Next agent instructions:
- Merge PR #30 -> #31 -> #32 -> #34 -> #35 first, then review and merge CNT-010 PR.
