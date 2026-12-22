# CNT-011 / antigravity / 2026-12-22T02:20:00Z
Base SHA: d00343b (agent/antigravity-cnt-010 / PR #36 — stacked for clean cumulative pack.json; merge PR #30 -> #31 -> #32 -> #34 -> #35 -> #36 first)
Branch / latest commit: agent/antigravity-cnt-011
Status: review

Completed:
- **Vocabulary (`content/seed/vocabulary.json`)**: added 8 brand-new draft grammar patterns (`voc_non`, `voc_deve`, `voc_puo`, `voc_e_vietato`, `voc_e_obbligatorio`, `voc_bisogna`, `voc_si_deve`, `voc_e_consentito`) with `pos: "grammar"`, empty `image_brief`, Italian definitions, original sentence-based Italian examples + English translations, and draft Nepali meanings (zero overlap across lessons, 71 total concepts across all 9 lessons).
- **Lesson 9 (`content/lessons/les_gram_09.json`)**: `order: 9`, `topic_id: top_grammar_modality`, 8 unique grammar patterns, 37 steps (`8 discover`, `8 choice`, `8 listen_choice`, `8 typed`, `3 true_false` testing negation & modality, `2 order`, zero `image_choice`), unique `ex_l9_*` IDs, same-lesson distractors, original Italian sentences, full English explanations and draft Nepali text.
- **Built pack (`app/assets/content/pack.json`)**: built via `dart run bin/build_pack.dart` and verified byte-identical via `cmp`.
- **Tests (`app/test/features/cnt011_lesson9_test.dart`)**: asserts zero concept overlap with earlier lessons, unlocks Lesson 9, and plays all 37 steps to completion (`cursor == 37`).

Files owned/changed:
- `content/seed/vocabulary.json`
- `content/lessons/les_gram_09.json`
- `app/assets/content/pack.json`
- `app/test/features/cnt011_lesson9_test.dart`
- `docs/handoffs/antigravity-CNT-011.md`

Tests run (exact commands + outcomes):
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`71 concepts, 9 lessons, 0 errors, 115 warnings`)
- `cmp /tmp/pack_ci.json app/assets/content/pack.json`: PASSED (byte-identical)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (99 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart test)`: PASSED (+16)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+98)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd app && flutter build apk --debug)`: PASSED (5.2s)

Remaining work:
- All 7 requested M2 lessons (`CNT-005` through `CNT-011`) are open for review; standing by for `CNT-004` / `AG-007` or any copy edits after review.

Known limitations / decisions needing approval:
- Stacked on PR #36 (`agent/antigravity-cnt-010`) so `vocabulary.json` and `pack.json` merge cleanly in order.

Next agent instructions:
- Merge PRs in order: #30 (`CNT-005`) -> #31 (`CNT-006`) -> #32 (`CNT-007`) -> #34 (`CNT-008`) -> #35 (`CNT-009`) -> #36 (`CNT-010`) -> CNT-011 PR.
