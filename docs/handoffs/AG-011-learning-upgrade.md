# AG-011 — Learning upgrade (owner requests, 2026-12-22)

Integrator: Claude. Branch: one PR per part, each from `origin/main`
(`agent/antigravity-ag-011a`, `-ag-011b`, …). No new dependencies without owner approval,
no INTERNET permission, never delete branches or worktrees. Full gate before each PR.
Do the parts in this order.

## A. Exam simulation: End button and back handling
- In the 30-question / 20-minute simulation, add an **End exam** action in the app bar.
- The system back gesture and the back button must ask: "End the exam? Your answers so far
  will be scored." with *Continue exam* and *End and see result*. Never exit silently.
- Ending early scores the questions answered; unanswered ones count as wrong (as in the real
  exam), and the result screen says how many were unanswered.

## B. Exam history and progress over time
- Save every finished simulation in Drift: date, duration, correct, wrong, unanswered,
  pass/fail (max 3 errors), and the question ids answered wrong.
- Exam tab: a **History** card with the list of past simulations (newest first; tap to
  review the wrong answers).
- A simple **trend chart** of % correct per simulation, plus the average of the last 5 vs
  the first 5. Draw it with CustomPainter (no chart package).
- Also save chapter-practice sessions: per chapter, % correct over time, shown on the
  chapter row.

## C. Explanations in chapter practice (not in the simulation)
- After Vero/Falso in **chapter practice** (the 25 chapters, including the 9 sign chapters),
  show feedback: correct/incorrect, the right answer, and an explanation of **why**.
- Explanations come from a new optional file `content/official/explanations.json`:
  `{ "<question id>": { "why_it": "...", "why_en": "...", "why_ne": "...", "review": "draft" } }`.
  Claude is producing it; ship the UI so it works when an entry is missing (show the
  correct answer only, no error). Validate the file in build_pack when present
  (ids must exist; non-empty strings).
- If the question has a figure that matches a bundled sign (sign `quiz_ids`), show a
  "About this sign" link to the sign detail page.
- The simulation stays as it is: no feedback until the end.

## D. Auto-play pronunciation
- In Learn (discover/word cards) and in Dictionary practice: when a new word appears on
  screen, play its Italian pronunciation once automatically; the button then reads
  **Listen again**. Add a Settings switch "Play words automatically" (default on).
- Do not auto-play again on rebuilds or when returning to the same card.

## E. Dictionary: Practice and Vocabulary quiz
- Dictionary tab gets two buttons at the top: **Practice** and **Vocabulary quiz**.
- Practice: flashcards through dictionary words (filter: all / saved / needs review / with
  pictures): picture when available, Italian word (auto-play), then reveal meaning EN/NE
  and example. Results feed the FSRS scheduler like Review.
- Vocabulary quiz: 20 questions mixing "pick the meaning", "pick the word from audio" and
  "pick the picture" (when pictures exist); score at the end, saved to history (part B).

## F. Road-signs chapter in Learn
- Add a final chapter to the Learn path: **Chapter · Segnali stradali / Road signs**, one
  lesson per sign group (Pericolo, Precedenza, Divieto, Obbligo, Indicazione, Pannelli
  integrativi, Lavori, Segnaletica orizzontale, Semafori). Use the most exam-relevant
  signs first (signs with `quiz_ids`, ~8–12 per lesson).
- Lesson steps: discover (sign image + Italian name + auto-play + EN/NE meaning), pick the
  name for the sign, pick the sign for the name, listen-and-pick, then 3 official Vero/Falso
  questions linked to those signs (with the explanation from part C).
- Build these lessons from `content/signs/signs.json` with a content tool, not by hand,
  so they stay in sync.

## Report
For each PR: what changed, screenshots or goldens, gate results, anything left.
