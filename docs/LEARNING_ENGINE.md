# 02 | Adaptive repetition, mistakes and mastery

## Separate confidence from correctness
There are two contexts. Discovery (answer visible): learner rates familiarity only; this cannot mark an item mastered. Retrieval (answer hidden): capture first response and objective correctness, then reveal and offer three ratings. If no objective grading is possible, ask learner to honestly judge recall before rating. FSRS uses four standard ratings: Again=1, Hard=2, Good=3, Easy=4 [R6–R7]. Hard is successful but difficult recall, never forgetting.

| Retrieval outcome | User feedback | Scheduler rating |
|---|---|---|
| Wrong / skipped / revealed before recall | Any | Again (1) |
| Correct with substantial hint | Any | Again (1) for independent recall; separately log assisted success |
| Correct independently | Need to learn well | Hard (2) |
| Correct independently | I understand this | Good (3) |
| Correct independently | I know this well | Easy (4) |
| Correct independently; no rating | Default after user taps Continue | Good (3) |

Optional explicit 'I forgot' in self-graded cards maps to Again. Confidence remains recorded even when scheduler overrides it. Multiple Easy ratings spaced across days increase interval; never promise a fixed interval or permanently remove a card. Wrong despite high confidence is a priority misconception tag. No repeated Easy spam: one scored review per attempt, no future review before due unless voluntary extra practice; previews and duplicates do not inflate mastery.

## FSRS scheduling design
Use a maintained Dart implementation after verifying license, algorithm version, portability and reference parity (candidates [R15]). Pin version and weight set; start with default parameters and desired retention 0.90. No custom machine learning needed for scheduling. Store FSRS difficulty, stability, due date, last review, state, lapses and review count according to chosen library. Reconstruct from append-only review events if algorithm migration is needed. UTC timestamps; local time only for display and day boundaries. Inject clock and RNG for tests. Use library-supported learning/relearning steps, e.g. 1 and 10 minutes if supported; otherwise use a separate in-session repair queue and document exact semantics. Never mix ad hoc interval multiplication with library predictions.

Illustrative intervals only: a new card recalled with difficulty may be due sooner than a consistently easy one; exact intervals come from scheduler, not this table. Target recall is configurable 0.85–0.95 in later advanced settings, with workload explanation. Initial defaults are not optimised for this population. Consider fitting personal weights only after enough authentic review events and validation; no automatic tuning in MVP.

### State model and transaction
`new -> learning -> review -> relearning -> review`; user may suspend or bookmark independently. Each card is (concept, skill, direction, prompt variant group). A concept may have cards for visual recognition, Italian meaning recall, production, listening, contextual usage and rule understanding. Don't schedule every possible direction at once; create cards progressively with prerequisites. Related sibling cards may be buried until the next day to avoid answer leakage.

Pseudocode (contracts, not runnable Dart):
```
recordAttempt(command):
  begin transaction
  if attempt_id exists: return stored result
  validate session, card, content version and prompt snapshot
  grade = deterministicGrader(command.response, answerKey)
  assisted = hint_used or reveal_before_recall
  if preview: append exposure event only; return
  rating = map(grade, assisted, confidence)
  if scheduled_review or first graded learning attempt:
     after = scheduler.review(before, rating, utcNow)
  else: after = before  # extra practice, unless designated relearning step
  append immutable review event(before, after, grade, confidence, hints, latency)
  upsert card state and misconception counters
  update session cursor atomically
  commit
  return feedback and state
```
Undo only the most recent committed event in the active session before a subsequent affected event; implement compensating event + restoration in same transaction, not deletion. Restore cursor and queue. Failures are idempotent on retry. App crash during grading cannot double-update state. Never use raw response time as correctness proxy; store only for research/diagnostics and allow accessibility accommodations.

## Review selection
1. Due learning/relearning steps and high-confidence errors; 2. overdue review cards ranked by urgency (estimated recall, due time, importance, capped age); 3. remaining due cards mixed across topics; 4. new prerequisite-ready cards within budget; 5. optional extra practice. Starvation guard: reserve slots for oldest due cards so new content or frequent lapses cannot starve them. Keep one repair opportunity per missed item per cycle, with 2–5 intervening items where possible; after repeated misses show teaching card and offer break. For small decks, delay by time or next session. Limit new items when overdue count exceeds 2× daily review target, but allow override. Default 70% due/repair, 30% new if available; adapt to queue size. These are product heuristics to pilot, not research-derived constants.

## Objective grading
- Multiple choice/true-false: exact option ID or boolean, not LLM. Distractors must be mutually exclusive and reviewed.
- Typed Italian: NFC Unicode, trim whitespace, case-fold where appropriate, normalise apostrophe variants; accept explicit aliases. Accent and article mistakes are separately identified; if target is article or spelling do not silently forgive them. Allow lenient meaning mode only where specified. No edit-distance auto-pass for negation or safety terms. Avoid scoring free translations as correct using an LLM; use constrained answers, curated alternatives, or self-assessment outside exam scoring.
- Sentence order: compare to reviewed token sequences; allow alternate accepted sequences. Never assume every alternate order invalid; report ambiguity for review.
- Audio: audio-to-text/choice uses deterministic keys; recording playback is not automatic pronunciation scoring.
- Exam: answer key from pinned official release, no hints; unanswered treated as incorrect for local simulation (verify official semantics before public release), report unanswered separately. Exact timer uses monotonic elapsed time plus persisted session deadline; define pause policy (no pause in exam), handle backgrounding and clock changes. Score and pass threshold configurable by verified exam policy.

## Error-correction workflow
Capture expected vs actual, skill, concept IDs, first-attempt correctness, confidence, hints, topic, error category and content version. Tag examples: article/gender; plural; lexical confusion; spelling/accent; verb form; negation; modality; quantifier; preposition; sign recognition; rule misconception; question comprehension. For true/false errors ask optional diagnostic 'Which part confused you?' with options Vocabulary / Italian sentence / Driving rule / Guessed. This is learner-reported, not inferred truth.

Show a compact correction: your answer, correct answer, one reason, contrast, example, audio and 'Why was I wrong?'. For high-confidence wrong answer, offer contrasting exercise. Then ask a fresh prompt after delay; do not award mastery for immediately copying a revealed answer. Review missed item tomorrow/when due. Example: selecting *corsia* when asked for entire road → explain whole vs part, highlight diagram, retrieve *strada* on new image, later ask a contextual sentence. Rule explanation must use verified rule record, not spontaneous AI.

## Mastery and exam readiness
Card state is not a displayed percentage guarantee. Display New / Learning / Practising / Strong / Needs review. Proposed strong criterion: >=3 independent correct attempts across >=2 separate days, one recall >=24h after prior exposure, no unresolved recent lapse, predicted recall >=0.90 at review time where available. Concept strong when essential skills meet criteria; confidence alone cannot qualify. Show due status independently. Readiness: last 5 full, unseen-as-far-as-possible timed mocks with <=3 mistakes each, coverage across syllabus and no critical weak topic; label as heuristic, not guarantee. Store split IDs so held-out questions are excluded from training when measuring transfer. Prevent XP farming by awarding only first completed eligible attempts/session, cap optional review points. Never use XP as evidence of exam readiness.

## Test matrix
- Easy vs Hard vs Again reference vectors with same initial state; wrong+Easy still Again; preview not scheduled; correct+hint not independent.
- Repeated Easy across due dates increases interval under reference defaults, repeated lapses lower recall estimate; verify against pinned library, not hardcoded durations.
- Crash/replay, duplicate ID, undo, content upgrade, time zone/daylight saving, no device clock advance in scheduler tests, sibling bury and backlog fairness.
- Accuracy by skill, delayed recall metrics, missing translation fallback, question timer backgrounding and 3-vs-4 error boundary.

## Struggling words (owner rule, 2026-12-22)
A word the learner keeps getting wrong must come back to practice even when they tap "I know this well" (or mis-tap it). Implemented in `packages/learning/lib/src/struggle.dart`:
- Struggling = at least 2 non-independent attempts (wrong, skipped, revealed or hinted) among the last 5 retrieval attempts, or any wrong answer given with "I know this well" in that window — until the learner answers independently correct 2 times in a row. Undone attempts do not count.
- While struggling, an Easy rating is capped at Good (wrong answers are already Again). The tapped confidence is still recorded.
- `strugglingCardIds` gives the app a "Needs practice" list, most mistakes first.
