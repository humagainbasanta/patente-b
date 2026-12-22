# M2 curriculum plan and authoring rules

Owner direction (2026-12-22): focus on content so the owner can start learning —
nouns, verbs, adjectives, adverbs, grammar, sentences, then exam-style questions.
Codex is out of usage, so **Antigravity authors lessons**; Claude reviews Italian,
validates with `build_pack`, and merges. Same one-PR-per-task flow.

## Lessons (one PR each, in order)
| ID | Lesson file | Theme | Concepts (8 each unless noted) |
|---|---|---|---|
| CNT-003 | les_users_02 | Nouns: road users and vehicles | il veicolo, il conducente, il pedone, il ciclista, il passeggero, la motocicletta, l'autocarro, l'autobus |
| CNT-005 | les_places_03 | Nouns: places on the road | l'incrocio, la curva, il dosso, la galleria, il passaggio a livello, l'autostrada, la banchina, il parcheggio |
| CNT-006 | les_vehicle_04 | Nouns: parts of the vehicle | il freno, il volante, lo specchietto retrovisore, il pneumatico, il proiettore, la cintura di sicurezza, il clacson, la targa |
| CNT-007 | les_verbs_05 | Verbs I: driving actions | guidare, fermarsi, frenare, rallentare, accelerare, svoltare, sorpassare, sostare |
| CNT-008 | les_verbs_06 | Verbs II: rules and traffic | dare la precedenza, attraversare, parcheggiare, segnalare, procedere, circolare, mantenere (la distanza), superare |
| CNT-009 | les_adj_07 | Adjectives of rules and conditions | obbligatorio, vietato, consentito, pericoloso, scivoloso, stretto, massimo, minimo |
| CNT-010 | les_adv_08 | Adverbs and exam trap words | sempre, mai, solo (soltanto), anche, subito, lentamente, prima, dopo |
| CNT-011 | les_gram_09 | Grammar: negation and obligation | non, deve + infinitive, può + infinitive, è vietato + infinitive, è obbligatorio + infinitive, bisogna, si deve, è consentito (6–8 patterns, sentence-based) |
| CNT-004 | practice bank | Original Vero/Falso practice (~40) using only taught words | original sentences, clearly labelled draft practice, never "official" |

Adverbs and modality come early on purpose: in the real quiz, *sempre / mai / solo / deve / può*
decide whether an item is Vero or Falso.

## Authoring rules (all lessons)
- Follow `content/lessons/les_road_01.json` exactly: same step types and field shapes.
  Per concept: `discover`, `choice` (meaning), `listen_choice`, `typed`; then 2–3 `true_false`
  and 1–2 `order` steps per lesson. **No `image_choice`** until reviewed images exist
  (the builder rejects image steps without a manifest image).
- Add every concept to `content/seed/vocabulary.json` with `pos` = noun / verb / adjective /
  adverb / phrase / grammar, `article_it` and `plural_it` for nouns only, an Italian
  definition, an Italian example sentence with English translation, `meaning_ne`,
  `image_brief` for nouns and actions (empty for adverbs/grammar), `status: "draft"`.
- Verbs: lemma is the infinitive; the example uses the form the quiz uses
  ("il conducente deve fermarsi"). Adjectives: give masculine singular as lemma and show
  agreement in an example. Distractors in `choice` steps come from the same lesson.
- Italian must be correct and natural; feedback explains *why* in English.
  Nepali is a draft (needs a Nepali reviewer); never leave `ne` empty — builder requires it.
- No official quiz text copied into the repo (rights not cleared). Original sentences only.
- Validate before every PR: `cd tools/content && dart run bin/build_pack.dart` with 0 errors,
  then copy the built pack into `app/assets/content/` (CI checks it is byte-identical), run the
  full app gate, and play the lesson in a widget test or on the emulator.
- Lesson `order` continues from 1; unlocking is sequential (AG-006).

## Offline tools (owner to approve installs)
- Text: Ollama is already installed with `gpt-oss:20b`. Agents may use it to draft
  examples and distractors; a person still reviews Italian and Nepali.
- Images: an Apple-Silicon image model (e.g. FLUX.1-schnell, Apache-2.0, via `mflux`)
  could run on this Mac for noun and action illustrations. Not installed; needs owner OK.
  Never for traffic signs.
- Official quiz list (Portale dell'Automobilista): useful to pick words by real exam
  frequency. Keep any download outside Git until the owner decides redistribution rights.
