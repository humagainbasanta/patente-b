# 01 | Product requirements and learning experience

## Vision and users
A learner who knows some Italian but struggles with formal exam statements should build genuine Italian comprehension and driving-theory knowledge. Primary user: adult migrant studying independently, potentially on a low-end Android phone, with limited internet and time. Secondary user: any learner who wants vocabulary and theory revision. No claim of government affiliation, guaranteed pass, or official certification. Target CEFR A1–B1 scaffolding, not a certified language course.

The standard Patente B theory test is 30 true/false questions in 20 minutes, with at most three errors [R1]. Exam settings must be versioned because rules can change. Special accommodations are outside the default simulation; do not imply that translated questions are available in the actual exam.

## Competitor research and actionable design
| Product | Observed public features | Decision for our app |
|---|---|---|
| Duolingo [R3–R5] | Guided path; personalised exercises; mistake review; explanations | Short mixed lessons, progressive path, immediately explain incorrect answers; avoid imitation of brand assets |
| Anki [R6–R7] | FSRS, recall ratings and configurable retention | Adopt validated scheduling; separate subjective confidence and demonstrated performance |
| Quizlet [R8] | Flashcards and adaptive review | Recall in multiple directions, typing as well as recognition |
| Busuu [R9] | Vocabulary translations, audio, examples and grammar review | Each lexeme has audio and context; grammar error tags |
| Memrise [R10] | Review mode based on spaced repetition | Revisiting words beyond a single lesson |
| Quiz Patente B Per Tutti [R11] | Exam-oriented practice and Italian question audio | Italian exam simulator and accessibility audio in study mode |

Competitor findings are a desk review of public documentation and one store listing, not a hands-on usability study. No feature is claimed unique. Validate positioning with five to ten migrant learners and two driving-theory/Italian reviewers. Do not scrape competitor data or copy interfaces verbatim.

## Learning science to implementation [R12–R14]
- Retrieval practice: hide the answer, ask for a response, then reveal. Recognition is easier than production; track both separately.
- Distributed practice: revisit at expanding adaptive intervals rather than massed repetition. FSRS estimates recall probability; intervals are not fixed guarantees.
- Corrective feedback: show why an answer is wrong, compare with the correct concept, then require a fresh retrieval attempt. The hypercorrection effect is context-dependent, not a promise that all mistakes improve memory.
- Interleaving: mix easily confused concepts (strada/carreggiata/corsia; sosta/fermata; consentito/vietato) after initial instruction. Avoid overwhelming beginners with all distractors simultaneously.
- Scaffold: image + audio + translation initially; then remove supports, ask for production, contextual comprehension and exam reasoning. Visuals are for relevant concepts, not decoration.
- Motivation: short achievable goals, visible progress, optional reminders, positive feedback without shame. XP rewards completed effort; readiness derives from evidence, never XP or streaks.

## Curriculum (proposed content targets, not existing assets)
| Module | Topics | Target for full v1 |
|---|---|---|
| 01 Nouns | road parts, people, vehicles, directions, signs, vehicle components, weather, documents | 300 lexemes |
| 02 Verbs | driving actions, obligations, perception, accidents, maintenance | 150 lemmas + relevant forms |
| 03 Modifiers and grammar | adjectives, adverbs, prepositions, negation, quantifiers, modal verbs, passive and impersonal forms | 150 concepts |
| 04 Phrases | dare la precedenza, tenere la destra, distanza di sicurezza, in caso di | 250 chunks |
| 05 Sentences | simplified rules, grammar contrast, comprehension | 400 graded examples |
| 06 Driving theory | signs, markings, intersections, priority, manoeuvres, speed, distance, visibility, safety, vehicles, documents, environment and first aid | 150+ reviewed rule concepts; align to official taxonomy |
| 07 Exam | official Patente A/B list filtered/validated for B; original statement, key, figure | all applicable legally reusable items from pinned release |

Targets are flexible; derive actual priorities from token/lemma frequency in official questions and reviewer judgments. Teach 8–12 new items/day initially; offer 5/10/20 settings. Start nouns first but allow early simple sentences and basic verbs in examples, then formal verb module. Old content remains in daily reviews. Each unit has prerequisite concepts; allow preview and diagnostic skipping, never lock remedial review. Pilot content: 60 nouns, 30 verbs, 20 modifiers/chunks, 40 sentences, 20 verified rules and at least 60 original practice questions. Official items depend on rights and data validation.

## Functional requirements (MUST unless marked later)
| ID | Requirement and acceptance |
|---|---|
| FR-01 | Onboarding: select EN or NE support, Italian target, daily minutes, optional baseline. Skip works; settings editable offline. |
| FR-02 | Learn path: modules, units, lesson progress and prerequisites. Resume interrupted lesson without duplicating attempts. |
| FR-03 | Visual dictionary: article, lemma, plural or verb forms, definitions, image/diagram if meaningful, translations, audio, example. Search Italian incl. accent tolerance; filter topic/POS/weak/saved. |
| FR-04 | Flashcard: front prompt hides answer; tap reveal; then choose Need practice / Understand / Know well. Optional swipe with undo and equivalent buttons. Rating records evidence and next review. Preview confidence does not count as retrieval. |
| FR-05 | Exercise modes: image-to-word, word-to-image, Italian-to-meaning, meaning-to-Italian typing, audio-to-word, matching, cloze, word ordering, sentence translation selection, true/false. Keyboard accessible. |
| FR-06 | Feedback: answer evaluation, original response, accepted answers, explanation, error type, example, audio, retry and report. Incorrect answer is scheduled even if user self-rates high. |
| FR-07 | Review: due queue, mistakes, confusion pairs, bookmarks, custom topic and weak items. Preserve separate cards for recall direction and rule vs language. |
| FR-08 | Pronunciation: normal/slow Italian for all words, phrases, example sentences and study-mode questions. Offline voice detection and graceful fallback; no forced network. |
| FR-09 | Exam: Italian-only timed 30-question mock with 20 min and up to 3 errors; navigation and unanswered review; no hints, translations or AI until submission. End report by topic and language/rule error. Label practice vs official-source items. |
| FR-10 | Progress: due count, delayed recall, active learning time, mastery by skill, recurring errors, mock scores; clear readiness limits. |
| FR-11 | Content packs: version, checksums, source metadata, attribution, integrity checks, atomic install and rollback. Core lesson available without connection. |
| FR-12 | Settings: support language, audio speed, reduce motion, contrast/text scaling, notifications opt-in, export/import progress, reset and deletion confirmation. |
| FR-13 | Later: optional on-device tutor with grounded responses; cancel, model management, explanation fallback and report. Core does not depend on AI. |
| FR-14 | Later: recording/self-listening, pronunciation analysis only after validation. No microphone permission until explicit use. |
| FR-15 | Later: optional sync and content downloads; account-free default, consent and conflict resolution. |

## UI and interaction specification
Visual identity: original name/logo, calm blue-teal/indigo palette with warm accents; green/red paired with icons/text not sole cues. Use Material 3, 8dp spacing rhythm, 48dp touch targets, accessible typography (Italian prompt 28–36sp, body 16sp, captions 13–14sp), Noto Sans Devanagari or tested fallback, dynamic font scaling, high contrast and reduced motion. Bottom tabs: Learn, Review, Dictionary, Exam, Progress. Settings from profile icon. Design for 360dp width, tablets and landscape where useful.

Home: daily goal, due cards, continue button, next lesson, last mock results. Path: module/lesson cards with progress and prerequisites; no fake locks. Lesson: progress bar, exit/resume, primary prompt, image/audio when needed, response area, feedback sheet and Continue. Flashcard: image and Italian term on discovery; in retrieval prompt only; reveal plus three confidence buttons. For swipe, left=Need practice, right=Know well only after reveal; centre button=Understand. Disable accidental swipes during audio/scroll, confirm initial tutorial, allow undo. Explicit review ratings always accessible without gestures.

Example flashcard (discovery): photo of clearly marked road; LA STRADA; speaker 1x / 0.75x; road / सडक; plural le strade; La strada è stretta. Translation hidden on retrieval. Example feedback: learner chooses corsia for whole road; show contrast with schematic highlighting one lane vs whole road; explain in selected support language; retry with different image after 2–5 intervening exercises.

Dictionary: search bar, chips, result list; detail has image, definitions, forms, pronunciation, examples, related words and due status. Exam: neutral interface, persistent timer, question number, Vero/Falso, previous/next, finish confirmation, review only after submit. Progress: weekly recall plot, topics, review backlog, readiness summary based on independent unseen tests. AI bottom sheet: prewritten verified explanation first, optional 'Explain differently' and 'Translate this sentence'; clearly marked generated text and citations. Don't make user chat to obtain the core answer.

## Session policy and engagement
Default 10–15 minute session: warm-up due retrieval, 3–5 new discovery items, immediate retrieval, mixed previous/new practice, mistake repair and recap. Cap new items when overdue backlog is high; let learners complete a small session even if backlog remains. Do not penalise mistakes with locked lessons, forced purchases or shame. Optional reminders at user-chosen times, no default spam. Avoid infinite streak pressure; track weekly consistency and allow rest days. Reward retrieval, not repeatedly tapping Easy.

## Success metrics (pilot targets, not proven outcomes)
- Independent recall at 7 and 30 days, per concept/direction; compare against baseline and equal-time fixed-review comparator in a consented pilot.
- Unseen held-out exam-style accuracy, time to answer, reduction in repeated confusion, and proportion of study sessions with successful delayed retrieval.
- Usability: 80% of 10 pilot users complete first lesson without help; report actual results and sample size.
- App reliability: no lost review events during crash/restart tests; offline learning and audio verified on target devices. Track local metrics by default; no analytics uploads without opt-in.
