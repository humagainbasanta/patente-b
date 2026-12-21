# Patente Italiano | Development blueprint
**Version:** 0.1 · 21 December 2026 · Planning specification, not implemented software

An Android-first, offline-first language and theory tutor for Italy's Patente B examination. Italian is the target language; English and Nepali are selectable support languages. Product owner approves scope, content and releases. This package is designed to be copied into a new Git repository, not an existing unrelated project.

## Start here
1. Read `docs/PRODUCT.md` (product requirements, curriculum, competitor evidence).
2. Read `docs/LEARNING_ENGINE.md` (FSRS, retrieval, errors and mastery).
3. Read `docs/ARCHITECTURE.md` (technical design, database and offline AI).
4. Read `docs/CONTENT.md` (official question bank, multilingual content and media workflow).
5. Read `docs/DELIVERY.md` (roadmap, tests, release gates and risks).
6. All agents must read `AGENTS.md` and their own file under `agents/` before touching code. `docs/SOURCES.md` contains research references.
7. `schemas/vocabulary.schema.json` and `content/seed/vocabulary.json` are illustrative, unreviewed starter data, not a production question bank.

## Key decisions proposed for approval
- Flutter + Dart, Android first; SQLite/Drift; native Android TTS bridge if needed; no account or backend for MVP.
- FSRS via a pinned, tested Dart implementation, with independent correctness and confidence recording.
- Teach nouns, verbs and modifiers before combining them into phrases, sentences and exam statements; retain prior vocabulary across modules.
- Optional downloadable Qwen3-1.7B Q4 GGUF via llama.cpp as first benchmark, not a guaranteed production model; compare Meta Llama 3.2 and Gemma 3. All essential functionality works without any LLM.
- Official questions and verified explanations are authoritative; AI never decides road-law truth or overrides official keys.
- Separate agent worktrees, one integrator, schema versioning, reviewed pull requests. No agent has been launched, no repo has been created and no model has been benchmarked by this document.

## Tomorrow's first milestone
Approve these defaults, create a private repository, commit this pack, assign issue IDs and worktrees. Build one complete offline lesson covering 8–12 road terms, pronunciation, retrieval, feedback, confidence ratings, persistence and a due-review queue. Do not start bulk question import or an LLM integration until the contracts and core loop are testable.
