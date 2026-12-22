# IMG-002 / antigravity / 2026-12-22T16:07:30Z
Base SHA: 631c02d (stacked on PR #41 agent/antigravity-sig-001; origin/main 9b78134)
Branch / latest commit: agent/antigravity-img-002
Status: review

Completed:
- Built re-runnable approved word picture importer (`tools/content/bin/import_pictures.dart`, `tools/content/lib/pictures_importer.dart`) and unit tests (`tools/content/test/pictures_importer_test.dart`):
  - Resolves each picture's current round from `/Users/me/project/patente-source/db/images/prompt_overrides.json` (`0` if absent) and applies last-line-wins per `(id, round)` from `/Users/me/project/patente-source/db/images/feedback.jsonl`.
  - Matches approved pictures from `/Users/me/project/patente-source/db/images/image_list.json` against existing concepts in `content/seed/vocabulary.json` by lemma (ignoring any leading Italian article).
  - Copies & resizes matched PNGs to 512 px (`sips -Z 512`) into `content/media/words/<id>.png` and `app/assets/media/words/<id>.png`, computes SHA-256 checksums, updates `content/media/manifest.json` (`review_status: "approved"`, `reviewer: "owner"`) while preserving Lesson 1's `media/lesson1/*.webp` assets, sets `"image"` on each matched concept in `content/seed/vocabulary.json`, and writes `docs/content/PICTURES.md`.
  - **Imported**: **25 approved word pictures (4.92 MB)** matched to existing vocabulary concepts (`voc_autobus`, `voc_autocarro`, `voc_autostrada`, `voc_carico`, `voc_conducente`, `voc_corsia`, `voc_curva`, `voc_destra`, `voc_incidente`, `voc_incrocio`, `voc_luce`, `voc_motore`, `voc_pneumatico`, `voc_semaforo`, `voc_sorpasso`, `voc_sosta`, `voc_strada`, `voc_striscia`, `voc_veicolo`, `voc_accendere`, `voc_attraversare`, `voc_fermarsi`, `voc_guidare`, `voc_sorpassare`, `voc_svoltare`).
  - **Unmatched approved pictures** (22 — no vocabulary concept yet): `img_adj_abitato`, `img_adj_bianco`, `img_adj_extraurbano`, `img_adj_giallo`, `img_adj_pedonale`, `img_adj_rosso`, `img_adj_urbano`, `img_noun_autoveicolo`, `img_noun_autovettura`, `img_noun_centro`, `img_noun_ciclomotore`, `img_noun_delineatore`, `img_noun_guida`, `img_noun_motociclo`, `img_noun_persona`, `img_noun_rimorchio`, `img_noun_ruota`, `img_noun_traffico`, `img_noun_tratto`, `img_noun_visibilita`, `img_verb_arrestarsi`, `img_verb_precedere`.
- Updated `tools/content/lib/pack_builder.dart` so explicit `concept["image"]` in `vocabulary.json` takes precedence over legacy manifest concept mappings, registered `assets/media/words/` in `app/pubspec.yaml`, and rebuilt byte-identical `app/assets/content/pack.json`.
- Updated `ConceptMediaFrame` (`fit` option) and `LessonPlayerScreen` so approved pictures render on vocabulary cards across Lessons (`discover`, `choice`, `typed`), Review sessions (`choice`, `typed`), and Dictionary (list thumbnails + detail view), falling back to the existing no-image layout when a concept has no picture.
- Documented the model (**FLUX.2 klein 4B**) and licence (**Apache-2.0 model, locally generated**) in `docs/content/PICTURES.md`.
- Added tests (`app/test/features/img002_pictures_test.dart`, incl. 200% text scale at 360x800dp) and golden test (`app/test/ui/word_card_golden_test.dart` + `app/test/ui/goldens/word_card_with_picture_light_en.png`, tagged `golden`).

Files owned/changed:
- tools/content/bin/import_pictures.dart
- tools/content/lib/pictures_importer.dart
- tools/content/lib/pack_builder.dart
- tools/content/test/pictures_importer_test.dart
- tools/content/test/pack_builder_test.dart
- content/seed/vocabulary.json
- content/media/manifest.json
- content/media/words/*.png (25 files)
- app/assets/media/words/*.png (25 files)
- app/assets/content/pack.json
- app/pubspec.yaml
- app/lib/ui/widgets/concept_media_frame.dart
- app/lib/features/lesson/lesson_player_screen.dart
- app/test/core/content/content_repository_test.dart
- app/test/features/img002_pictures_test.dart
- app/test/ui/word_card_golden_test.dart
- app/test/ui/goldens/word_card_with_picture_light_en.png
- docs/content/PICTURES.md
- docs/handoffs/antigravity-IMG-002.md

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/bin tools/content/test` -> exit 0 (122 files, 0 changed)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.6s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`119 concepts, 15 lessons, 0 errors, 188 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+27: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+115: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+8: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`Built build/app/outputs/flutter-apk/app-debug.apk`, 20.2s)

Remaining work:
- Merge PR #41 (SIG-001) first, then merge this IMG-002 PR.

Known limitations / decisions needing approval:
- 22 approved word pictures correspond to vocabulary lemmas not yet in Lessons 1–15 and were left unbundled until future lessons introduce those concepts (re-running `import_pictures.dart` + `build_pack.dart` will automatically pick them up).

Next agent instructions:
- Review and merge PR #41 (SIG-001), then review and merge IMG-002 PR.
