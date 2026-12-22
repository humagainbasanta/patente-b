# SIG-001 + IMG-002 — Real road signs section and approved word pictures

Owner-approved (2026-12-22): "all types of traffic signs, boards should be actual, not AI generated … so when I go on the actual road I can understand everything." Integrator: Claude. Branch per item: `agent/antigravity-sig-001`, then `agent/antigravity-img-002`. One PR per item, full gate (format, analyze, build_pack --check + pack identical, tools/content + packages/learning + app tests + goldens). No new dependencies, no INTERNET permission.

## Sources (local, outside the repo — read only)
- Signs: `/Users/me/project/patente-assets/signs/signs.json` + `png/` — real Italian road signs from Wikimedia Commons, 500 px PNG renders of the SVG drawings. Each entry: `file, title, kind, license, author, source, description`. Licences are Public domain, CC0, CC BY or CC BY-SA (all allow bundling with attribution).
- Owner's sign decisions: `/Users/me/project/patente-source/db/signs/feedback.jsonl` (last line per `file` wins; `decision` approve/reject/clear). **Only bundle signs the owner approved.** The owner is still reviewing at http://127.0.0.1:8765/signs, so build a re-runnable importer.
- Word pictures: `/Users/me/project/patente-assets/generated/*.png` (FLUX.2 klein 4B, Apache-2.0, generated locally) with decisions in `/Users/me/project/patente-source/db/images/feedback.jsonl` (keyed by `id` + `round`; use the last decision for the current round in `db/images/prompt_overrides.json`, round 0 if absent). Picture metadata: `/Users/me/project/patente-source/db/images/image_list.json` (`id, lemma, pos, meaning_en, file`). Bundle only approved ones.

## SIG-001 — Signs section
1. `tools/content/bin/import_signs.dart` (+ test): read the two sign files above, keep approved non-old signs, write `content/signs/signs.json` and copy each picture to `app/assets/signs/<file>` resized to 256 px (call `sips -Z 256` from the script or document a one-line command; do not add an image package). Keep the asset total under ~10 MB.
2. Data per sign: `id, file, kind, name_it` (from the Commons title, e.g. "Italian traffic signs - curva a destra.svg" → "curva a destra"; clean the prefixes "Italian traffic signs - ", "Fig. NNN - "), `meaning_en`, `meaning_ne` (mark `review: "draft"`), `license, author, source`, and `quiz_ids`: official A/B questions (`content/official/quiz_ab.json`) whose text mentions the sign name (accent- and case-insensitive; cap at 30).
3. Validation in build_pack (or a sibling check): every sign has licence/author/source, the asset exists, `name_it` is not empty, `kind` is one of warning, priority, prohibitory, mandatory, direction, additional, temporary, markings, lights, agents, road condition, other.
4. App: a **Signs** screen, reachable from the Dictionary tab and from Exam chapter pages for the 9 sign chapters. Grid grouped by kind (Pericolo, Precedenza, Divieto, Obbligo, Indicazione, Pannelli integrativi, Lavori, Segnaletica orizzontale, Semafori, Agenti). Sign detail: large sign, Italian name with TTS, EN/NE meaning, "Practise questions with this sign" (starts chapter practice with `quiz_ids`), and an "Add to review" button (cards go through `LearningService` like vocabulary).
5. Attribution: Settings › About › "Road sign images" list (name, author, licence, source URL) plus `docs/content/SIGNS.md`. CC BY-SA images must show the licence name and link.
6. Tests: importer, validation, Signs grid/detail widgets, 200% text scale at 360x800, and a golden for the grid.

## IMG-002 — Approved word pictures in lessons
1. `tools/content/bin/import_pictures.dart` (+ test): copy approved pictures to `app/assets/media/words/<id>.png` resized to 512 px, and set `image` on the matching vocabulary concept (`content/seed/vocabulary.json`, match by lemma, ignoring a leading article) — only for concepts that exist; list unmatched approved pictures in the PR body.
2. Show the picture on vocabulary cards in lessons, review and dictionary (fallback: current no-image layout). Note the model and licence (Apache-2.0 model, locally generated) in `docs/content/PICTURES.md`.
3. Tests + goldens for a card with a picture.

## Do not
- Generate or draw any traffic sign; use only the Commons signs above.
- Commit anything from `patente-source/db` other than what the importers produce; no personal data, no email addresses.
- Use `--delete-branch` or remove any worktree.

## Addendum (owner, 2026-12-22): official figure reference
Many Commons descriptions cite the official drawing in the Regolamento di attuazione del Codice della Strada (DPR 495/1992), e.g. "figura II.437 dell'articolo 146". Add `official_ref` (e.g. "fig. II.437, art. 146", empty when absent; regex on the description: `fig(ura|\.)?\s*II[\s.]*(\d+[a-z/]*)` + optional `art(icolo|\.)?\s*(\d+)`) and show it on the sign detail screen ("Figura ufficiale II.437 · art. 146 Regolamento CdS").
