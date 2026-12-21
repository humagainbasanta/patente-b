# CNT-001 / Claude / 2026-12-21 UTC
Branch: agent/claude-cnt-001 (from main after PR #5). Status: review.

Completed:
- `content/lessons/les_road_01.json`: Lesson 1 "La strada e le sue parti", 8 seed terms, 28 steps: 8 discover, 8 meaning choice (it → support, confusable distractors), 4 listening choice, 4 typed production (articles forgiven but flagged), 3 true/false, 1 word order. English and Nepali prompts and meanings; English feedback. Everything is `draft` (unreviewed): Nepali text and all content need human review before release.
- `content/media/manifest.json`: empty image manifest (no images yet; validator forbids visual exercises without an image asset).
- `tools/content` (Dart): `buildPack` + `validatePack` (duplicate/orphan IDs, option and key consistency proven with the real grader, order tokens, visual exercise needs image, required en text/feedback, missing ne and draft status as warnings). CLI `dart run bin/build_pack.dart [--check] [--out file]`, default output `app/assets/content/pack.json`.

Tests (tools/content): analyze clean; `dart test` +10 passed; `--check` → 8 concepts, 1 lesson, 0 errors, 28 warnings (missing ne feedback, draft status).

For Codex: add tools/content to the workspace and run `dart run bin/build_pack.dart --check` and `dart test` in CI; the app loads `assets/content/pack.json` (generate it with the CLI; do not hand-edit).
Next: images for the 8 terms (owner approval for generation cost), Nepali feedback drafts, review workflow.
