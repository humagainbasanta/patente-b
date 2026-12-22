# AG-009 / AG-010 / CNT-012 — Official exam practice, chapters, more lessons

Owner request (2026-12-22): "continue making exam questions, update the app, add chapters".
Integrator: Claude. Implementer: Antigravity. One PR per item, stacked is fine, same review gate as before.

## Source data (already extracted and verified, on this Mac, outside the repo)
- `/Users/me/project/patente-source/db/quiz.json`: `{"questions":[{id, quesito_id, chapter, text, answer (1=Vero,0=Falso), figure (file name or null), page}]}`
  - 7,020 official Ministry A/B true/false questions, 715 quesiti, 25 chapters; cross-checked with an independent copy (0 differences).
- `/Users/me/project/patente-source/db/figures/*.jpg`: the 407 official figures (3.6 MB).
- Licence: MIT (Ministero delle Infrastrutture e dei Trasporti) content is CC BY 3.0 (mit.gov.it/note-legali). It may be bundled **with attribution**.
- Word data: `docs/content/frequency/*.tsv` (already in the repo).

## AG-009: Official question bank in the app (content + data layer)
1. Add `tools/content` support for an `official_quiz` input:
   - Copy `quiz.json` to `content/official/quiz_ab.json` and the figures to `app/assets/official/figures/`.
   - Keep the original ids.
   - Give chapter names a short English and a Nepali title mapping in `content/official/chapters.json`. Mark Nepali as `review: draft`, as before.
2. The pack build validates:
   - every `figure` file exists;
   - every answer is 0 or 1;
   - 25 chapters.
3. Attribution:
   - In Settings > About: "Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0".
   - Also in `docs/content/OFFICIAL_QUIZ.md`.
4. Learner progress for official questions uses the existing learner store (scored attempts per question id). No new dependency.

## AG-010: Chapters screen + practice + exam simulation (UI)
1. **New "Esame / Exam" tab, a Chapters list:**
   - The 25 ministry chapters, each with question count, % answered correctly, and a progress bar.
   - Group signs chapters together (Segnali di pericolo / divieto / obbligo / precedenza / indicazione / complementari / pannelli / orizzontale / semafori).
2. **Chapter practice:**
   - True/false cards; the figure is shown when present (tap to zoom).
   - After answering, show Vero/Falso, the correct answer and a "word help" row. Words in the question that exist in our vocabulary are tappable and show their meaning (EN/NE).
   - Wrong answers go into the existing "Needs practice" queue.
3. **Exam simulation** (the real exam format):
   - 30 random questions spread over chapters, a 20-minute countdown.
   - Pass with **at most 3 errors**.
   - Results screen lists the mistakes with explanations-by-words; keep exam history.
4. **"Ready for questions" gating (soft):**
   - In chapter practice, prefer questions whose words the learner has already studied.
   - Questions with unknown words still appear, but later.
5. Tests:
   - Widget tests for the chapter list, practice answer flow and exam timer/pass-fail logic.
   - Goldens updated, tagged `golden` as before.

## CNT-012: More lessons, chaptered learning path
- Group the learning path into **chapters/units** that follow the ministry chapters: Strada e veicoli; Segnali; Precedenza; Velocità e distanza; Sorpasso; Fermata e sosta; Luci e dispositivi; Sicurezza e incidenti; Patente e documenti; Ambiente.
- Add lessons 10+ using the highest-frequency words in `docs/content/frequency` that are not yet in lessons. Same authoring rules as `docs/content/M2-curriculum.md`:
  - ne never empty;
  - original example sentences, never copied from official questions;
  - no image_choice steps until pictures are approved.
- Aim for 6 new lessons in this PR, about 8 concepts each.

## Rules (unchanged)
- No force push and no direct pushes to main; branch `agent/antigravity-ag-009` etc.
- No new dependency without approval.
- No secrets and no learner data in the repo.
- Run the full gate before opening each PR:
  - `dart format`, `flutter analyze`;
  - app tests with and without goldens;
  - learning and content tests;
  - `build_pack --check`, and the pack must be byte-identical.
