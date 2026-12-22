# SIG-002 / antigravity / 2026-12-22T17:16:54Z
Base SHA: df27cd5 (origin/main)
Branch / latest commit: agent/antigravity-sig-002 (pending commit)
Status: review

## Completed
1. **`official_ref` extraction, validation & UI display (DPR 495/1992)**:
   - Added `officialRefPattern` and `extractOfficialRef` in `tools/content/lib/signs_importer.dart` to parse DPR 495/1992 regulation references from source descriptions (`fig. II.nnn art. nnn`, `modello II 6/l dell'articolo 83`, standalone `Fig. II.nnn` / `Art. nnn`) into canonical form (e.g. `Fig. II.35, Art. 84`, `Mod. II.6/l, Art. 83`).
   - Added `official_ref` format validation to `validateSignsData` (run by `build_pack --check`).
   - Updated `renderSignsAttributionMarkdown` (`docs/content/SIGNS.md`) with an `Official ref (DPR 495/1992)` column.
   - Parsed `official_ref` into `RoadSign.officialRef` in `app/lib/core/content/signs_repository.dart`.
   - Added localized label `signsOfficialRefLabel` in `app/l10n/app_{en,it,ne}.arb` (regenerated `app/lib/ui/l10n/app_localizations*.dart`) and rendered it on `SignDetailScreen` under the licence/source block (`Key('sign_official_ref')`).
   - Re-ran `tools/content/bin/import_signs.dart`: **`276 / 558`** signs now carry a validated `official_ref`. All 558 PNGs in `app/assets/signs/` remain byte-identical.

2. **Improved sign → official quiz linking (`quiz_ids`)**:
   - Upgraded `matchSignQuizIds` in `tools/content/lib/signs_importer.dart` with Patente B synonyms (e.g. `curva pericolosa a destra` ↔ `curva a destra`, temporary `- provvisorio` qualifier stripping, `dx`/`sx`/`dritto` expansion, direction background colors, prohibitory/mandatory/markings/lights/additional synonyms) and 3-tier chapter-prioritized accent-insensitive matching, still capped at 30 questions per sign.
   - Signs with linked official questions increased from **`127 / 558`** (on `origin/main` `df27cd5`) to **`369 / 558`** (**+242 signs**, ~2.9× coverage):
     - `additional`: 48 / 48 (100%)
     - `priority`: 8 / 8 (100%)
     - `lights`: 8 / 9 (89%)
     - `prohibitory`: 79 / 90 (88%)
     - `warning`: 54 / 72 (75%)
     - `temporary`: 25 / 39 (64%)
     - `mandatory`: 24 / 44 (55%)
     - `direction`: 93 / 172 (54%)
     - `markings`: 24 / 46 (52%)
     - `other`: 6 / 30 (20%)

3. **Tests**:
   - `tools/content/test/signs_importer_test.dart`: unit tests for `extractOfficialRef`, `validateSignsData` (`official_ref` valid/invalid formats), and synonym/temporary `matchSignQuizIds`.
   - `app/test/features/sig001_signs_test.dart`: widget test verifying `Key('sign_official_ref')` under the licence block on `SignDetailScreen`, plus bundled `SignsRepository.load()` checks (558 signs, ≥ 250 with `officialRef`, ≥ 350 with `quizIds`).

## Files owned/changed
- `tools/content/lib/signs_importer.dart`
- `tools/content/test/signs_importer_test.dart`
- `content/signs/signs.json`
- `app/assets/signs/signs.json`
- `docs/content/SIGNS.md`
- `app/lib/core/content/signs_repository.dart`
- `app/lib/features/signs/sign_detail_screen.dart`
- `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`
- `app/lib/ui/l10n/app_localizations.dart`, `app_localizations_en.dart`, `app_localizations_it.dart`, `app_localizations_ne.dart`
- `app/test/features/sig001_signs_test.dart`
- `docs/handoffs/antigravity-SIG-002.md`

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/bin tools/content/test` -> exit 0 (122 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 2.0s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`150 concepts, 15 lessons, 0 errors, 777 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+31: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+116: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+8: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 15.7s)

## Remaining work
- None for SIG-002; ready for integrator review and merge.

## Known limitations / decisions needing approval
- No new dependencies added.
- 189 signs still have no matched `quiz_ids` (mostly granular direction/pre-selection arrows, regional/tourism panels, and specialized auxiliary markings that have no direct mention by name in the official Ministry question text).
- 282 signs have no DPR 495/1992 `fig.`/`mod.`/`art.` string in their Wikimedia source description, so `official_ref` is omitted for them.

## Next agent instructions
- Review PR for `agent/antigravity-sig-002` against `main` (`df27cd5`).
