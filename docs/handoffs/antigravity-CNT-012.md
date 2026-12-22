# CNT-012 / antigravity / 2026-12-22T15:12:00Z
Base SHA: b347d60 (stacked on PR #39 agent/antigravity-ag-010; origin/main 4b94ee5)
Branch / latest commit: agent/antigravity-cnt-012
Status: review

Completed:
- Grouped the Home learning path into Ministry-aligned chapters/units (`app/lib/features/home/learning_units.dart`, `app/lib/features/home/home_screen.dart`):
  1. **Strada e veicoli** (Lessons 1–4)
  2. **Azioni e linguaggio d’esame** (Lessons 5–9)
  3. **Segnali** (Lesson 10)
  4. **Precedenza** (Lesson 11)
  5. **Velocità e distanza** (Lesson 12)
  6. **Sorpasso, fermata e sosta** (Lesson 13)
  7. **Luci, dispositivi e sicurezza** (Lesson 14)
  8. **Patente, documenti e ambiente** (Lesson 15)
  - Preserves strict ascending lesson order, sequential unlock prerequisites, compact above-the-fold layout, and zero overflow at 200% text scale on 360x800dp.
  - Added localized `homeChapterLabel` and `homeChapterProgress` strings in `app/l10n/app_{en,it,ne}.arb` and regenerated `app/lib/ui/l10n/`.
- Authored 6 new lessons (Lessons 10–15, 37 steps each, no `image_choice` steps) introducing **48 brand-new unique high-frequency concepts** from `docs/content/frequency/*.tsv` (0 overlap with Lessons 1–9 or each other; total **119 concepts across 15 lessons**):
  - `les_signals_10` (*I segnali stradali*): `il segnale`, `la figura`, `raffigurato`, `il pannello`, `la striscia`, `il pericolo`, `l'obbligo`, `il divieto`
  - `les_priority_11` (*Precedenza e incroci*): `la precedenza`, `la destra`, `la sinistra`, `il senso`, `il transito`, `la direzione`, `passare`, `attendere`
  - `les_speed_distance_12` (*Velocità, distanza e limiti*): `la velocità`, `la distanza`, `il limite`, `il chilometro`, `lo spazio`, `la frenatura`, `ridurre`, `aumentare`
  - `les_overtake_stop_13` (*Sorpasso, fermata e sosta*): `il sorpasso`, `la sosta`, `la fermata`, `la manovra`, `la marcia`, `il margine`, `l'arresto`, `l'inversione`
  - `les_lights_safety_14` (*Luci, dispositivi e sicurezza*): `la luce`, `la spia`, `l'indicatore`, `accendere`, `la sicurezza`, `l'incidente`, `la prudenza`, `l'emergenza`
  - `les_docs_env_15` (*Patente, documenti e ambiente*): `la patente`, `la categoria`, `il motore`, `il carico`, `la massa`, `la sospensione`, `la responsabilità`, `l'inquinamento`
- Verified every new concept and exercise has non-empty Nepali (`ne`), original Italian example sentences (verified programmatically against `content/official/quiz_ab.json` for zero matches), and distinct tokens in every `order` exercise.
- Rebuilt `app/assets/content/pack.json` and verified byte-identical output with `build_pack.dart`.
- Added unit and widget tests in `app/test/features/cnt012_chapters_lessons_test.dart` covering zero-overlap uniqueness, Nepali coverage, 8-chapter grouping on Home at 200% text scale (`360x800`), and full 37-step playback to completion for all 6 new lessons.

Files owned/changed:
- content/seed/vocabulary.json
- content/lessons/les_signals_10.json
- content/lessons/les_priority_11.json
- content/lessons/les_speed_distance_12.json
- content/lessons/les_overtake_stop_13.json
- content/lessons/les_lights_safety_14.json
- content/lessons/les_docs_env_15.json
- app/assets/content/pack.json
- app/l10n/app_en.arb
- app/l10n/app_it.arb
- app/l10n/app_ne.arb
- app/lib/ui/l10n/app_localizations*.dart (generated)
- app/lib/features/home/learning_units.dart
- app/lib/features/home/home_screen.dart
- app/test/features/cnt012_chapters_lessons_test.dart
- docs/handoffs/antigravity-CNT-012.md

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test` -> exit 0 (107 files, 0 changed)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.5s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`119 concepts, 15 lessons, 0 errors, 188 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+18: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+109: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+6: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`Built build/app/outputs/flutter-apk/app-debug.apk`, 11.4s)

Remaining work:
- Merge PR #39 (AG-010) first, then merge this CNT-012 PR.

Known limitations / decisions needing approval:
- Nepali meanings and draft lessons remain `status: draft` pending native review.
- Chapters with multiple Ministry themes (*Sorpasso, fermata e sosta*; *Luci, dispositivi e sicurezza*; *Patente, documenti e ambiente*) map cleanly to dedicated individual topic IDs (`top_overtake`, `top_stopping`, `top_lights`, `top_safety`, `top_license`, `top_environment`) in `LearningUnitsCatalog` so future lessons can split into standalone chapters seamlessly.

Next agent instructions:
- Review and merge PR #39 (AG-010), then review and merge CNT-012 PR.
