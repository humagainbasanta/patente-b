# IMG-003 / antigravity / 2026-12-22T17:43:54Z
Base SHA: bfd0f4c (origin/main)
Branch / latest commit: agent/antigravity-img-003 (pending commit)
Status: review

## Completed
1. **JPEG 512 px quality-80 conversion in `import_pictures.dart` (`tools/content/lib/pictures_importer.dart`)**:
   - Switched word picture export from PNG to 512 px JPEG at quality 80 via `sips -s format jpeg -s formatOptions 80 -Z 512 <src> --out <dst>` (no new dependencies), writing `content/media/words/<id>.jpg` and `app/assets/media/words/<id>.jpg`.
   - Updated manifest entries in `content/media/manifest.json` (`file: "media/words/<id>.jpg"`, `mime: "image/jpeg"`, new SHA-256 checksums), rebuilt byte-identical `app/assets/content/pack.json`, updated `docs/content/PICTURES.md`, and removed all 64 old PNGs from both `content/media/words/` and `app/assets/media/words/`.
   - Note: `content/seed/vocabulary.json` references word pictures by image ID (`"image": "img_..."`), which resolves to `media/words/<id>.jpg` via `manifest.json` / `pack.json`.

2. **Size before and after (64 approved word pictures)**:
   - **Before (512 px PNG)**: `13,328,772` bytes (**12.71 MB**), min `146.0 KB` (149,516 B), max `283.9 KB` (290,706 B), avg `203.4 KB` (208,262 B).
   - **After (512 px JPEG, quality 80)**: `2,292,053` bytes (**2.19 MB**), min `24.0 KB` (`img_noun_destra.jpg`, 24,612 B), max `53.0 KB` (`img_adj_pedonale.jpg`, 54,239 B), avg `35.0 KB` (35,813 B).
   - **Savings**: **-82.8%** (**5.8× smaller**; at ~35 KB average, ~428 word pictures project to ~14.6 MB total, well within the 40 MB budget).

3. **`build_pack` word picture budget & integrity checks**:
   - Added `validateWordPictureSizes` and `validateWordPictures` in `tools/content/lib/pictures_importer.dart` and wired them into `tools/content/bin/build_pack.dart`:
     - Enforces `<= 150 KB` (`150 * 1024` bytes) per word picture.
     - Enforces `<= 40 MB` (`40 * 1024 * 1024` bytes) total across all word pictures.
     - Verifies SHA-256 checksums and bundled copies in `app/assets/media/words/`, and flags any leftover unreferenced files (such as stale PNGs).

4. **Tests & picture card golden**:
   - Added unit tests in `tools/content/test/pictures_importer_test.dart` covering JPEG import, stale PNG cleanup, per-file > 150 KB rejection, total > 40 MB rejection, unreferenced PNG detection, and real repo validation.
   - Updated `app/test/features/img002_pictures_test.dart` and `app/test/ui/word_card_golden_test.dart` for `.jpg` paths, visually verified the rendered JPEG vocabulary card (`word_card_with_picture_light_en.png`) matches the PNG render cleanly, and updated its golden baseline.

## Files owned/changed
- `tools/content/lib/pictures_importer.dart`
- `tools/content/bin/build_pack.dart`
- `tools/content/test/pictures_importer_test.dart`
- `content/media/manifest.json`
- `content/media/words/*.png` (64 deleted) → `content/media/words/*.jpg` (64 added)
- `app/assets/media/words/*.png` (64 deleted) → `app/assets/media/words/*.jpg` (64 added)
- `app/assets/content/pack.json`
- `docs/content/PICTURES.md`
- `app/test/features/img002_pictures_test.dart`
- `app/test/ui/word_card_golden_test.dart`
- `app/test/ui/goldens/word_card_with_picture_light_en.png`
- `docs/handoffs/antigravity-IMG-003.md`

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/bin tools/content/test` -> exit 0 (122 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.2s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`150 concepts, 15 lessons, 0 errors, 777 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json && rm -f /tmp/pack_ci.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+36: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+116: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+8: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 12.7s)

## Remaining work
- None for IMG-003; ready for integrator review and merge.

## Known limitations / decisions needing approval
- No new dependencies added.
- Re-running `import_pictures.dart` requires macOS `sips` (standard macOS tool, unchanged from IMG-002).

## Next agent instructions
- Review PR for `agent/antigravity-img-003` against `main` (`bfd0f4c`).
