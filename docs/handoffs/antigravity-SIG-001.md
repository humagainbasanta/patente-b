# SIG-001 / antigravity / 2026-12-22T15:59:30Z
Base SHA: 9b78134
Branch / latest commit: agent/antigravity-sig-001
Status: review

Completed:
- Committed `docs/handoffs/SIG-001-signs-and-pictures.md` as requested.
- Built re-runnable real Italian road sign importer (`tools/content/bin/import_signs.dart`, `tools/content/lib/signs_importer.dart`) and unit tests (`tools/content/test/signs_importer_test.dart`):
  - Reads `/Users/me/project/patente-assets/signs/signs.json` + `png/` and `/Users/me/project/patente-source/db/signs/feedback.jsonl` (last line per `file` wins; imports only `decision == "approve"` non-old signs, filtering historic 1959/1989/old signs).
  - Resizes approved PNGs to 256 px (`sips -Z 256`), enforces the 10 MB asset cap, removes stale unapproved PNGs on re-run, cleans Wikimedia prefixes (`Italian traffic signs - `, `Italian traffic sign - `, `Fig. NNN - `), maps curated EN/NE meanings (`review: "draft"`), links up to 30 official Patente A/B `quiz_ids` (accent- and case-insensitive), writes `content/signs/signs.json` + byte-identical `app/assets/signs/signs.json`, and regenerates `docs/content/SIGNS.md` with full author/licence/CC BY-SA link/source attribution.
  - Note: `/Users/me/project/patente-source/db/signs/feedback.jsonl` does not exist yet while the owner reviews signs locally, so `import_signs.dart` currently emits `0` bundled signs cleanly; re-running `cd tools/content && dart run bin/import_signs.dart` after owner approval immediately imports and resizes all approved signs.
- Added `validateSigns` / `validateSignsData` / `syncSignsAssets` to `tools/content/bin/build_pack.dart` verifying every sign has non-empty `name_it`, valid `kind` (12 allowed values), existing PNG asset, `license`/`author`/`source`, valid `quiz_ids` (<= 30), byte-identical `app/assets/signs/signs.json`, and `<= 10 MB` asset total.
- Built the App Signs experience (`app/lib/core/content/signs_repository.dart`, `app/lib/features/signs/{signs_screen,sign_detail_screen,signs_attribution_screen}.dart`):
  - Reachable from **Dictionary** (`dictionary_open_signs_button`) and **Exam** (both the 9 sign chapters section `exam_open_signs_button` and inside each sign chapter's practice view `exam_chapter_open_signs_button`).
  - Grouped grid by Ministry sign kind (Pericolo, Precedenza, Divieto, Obbligo, Indicazione, Pannelli integrativi, Lavori, Segnaletica orizzontale, Semafori, Agenti, Condizioni della strada, Altri segnali) with kind filter chips and calm empty state.
  - Sign detail: large real sign (tap to zoom), Italian name with TTS (`AudioControlBar`), EN/NE meaning + `DraftBadge`, **"Practise questions with this sign"** (real Vero/Falso practice over `quiz_ids` with figures, Word help, and `LearningService` recording), **"Add to review"** (`sign:<id>` recorded through `LearningService` and playable inside `LessonPlayerScreen` review sessions), and attribution card.
  - **Settings › About › Road sign images**: lists bundled sign attributions with author, licence name, explicit CC BY-SA licence URL, and Wikimedia Commons source URL.
- Added localized EN/IT/NE strings (`app/l10n/app_{en,it,ne}.arb` + generated `app/lib/ui/l10n/`).
- Added widget tests (`app/test/features/sig001_signs_test.dart`, incl. 200% text scale at 360x800dp) and Signs grid golden test (`app/test/ui/signs_golden_test.dart` + `app/test/ui/goldens/signs_grid_compact_light_en.png`, tagged `golden`).

Files owned/changed:
- docs/handoffs/SIG-001-signs-and-pictures.md
- docs/handoffs/antigravity-SIG-001.md
- docs/content/SIGNS.md
- content/signs/signs.json
- app/assets/signs/signs.json
- app/pubspec.yaml
- tools/content/bin/import_signs.dart
- tools/content/lib/signs_importer.dart
- tools/content/bin/build_pack.dart
- tools/content/test/signs_importer_test.dart
- app/l10n/app_{en,it,ne}.arb + app/lib/ui/l10n/app_localizations*.dart
- app/lib/core/content/signs_repository.dart
- app/lib/app/app_router.dart
- app/lib/app/learner_progress_snapshot.dart
- app/lib/app/providers.dart
- app/lib/features/dictionary/dictionary_screen.dart
- app/lib/features/exam/exam_screen.dart
- app/lib/features/lesson/lesson_player_screen.dart
- app/lib/features/settings/settings_screen.dart
- app/lib/features/signs/signs_screen.dart
- app/lib/features/signs/sign_detail_screen.dart
- app/lib/features/signs/signs_attribution_screen.dart
- app/test/features/sig001_signs_test.dart
- app/test/ui/signs_golden_test.dart
- app/test/ui/goldens/signs_grid_compact_light_en.png

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/bin tools/content/test` -> exit 0 (117 files, 0 changed)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.4s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`119 concepts, 15 lessons, 0 errors, 188 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+24: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+112: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+7: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`Built build/app/outputs/flutter-apk/app-debug.apk`, 33.5s)

Remaining work:
- Next task: IMG-002 (`agent/antigravity-img-002`) — import owner-approved generated word pictures into vocabulary cards.
- Once the owner finishes approving road signs in `/Users/me/project/patente-source/db/signs/feedback.jsonl`, re-run `cd tools/content && dart run bin/import_signs.dart` to bundle the approved PNGs.

Known limitations / decisions needing approval:
- Zero road signs are bundled in this commit because `/Users/me/project/patente-source/db/signs/feedback.jsonl` does not exist yet (strictly respecting "Only bundle signs the owner approved"). All UI, importer, validation, attribution, and golden paths are verified end-to-end with tests.

Next agent instructions:
- Review and merge SIG-001 PR.
