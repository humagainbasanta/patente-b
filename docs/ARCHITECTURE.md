# 03 | Technical architecture and optional offline AI

## Stack and boundaries
Android-first Flutter/Dart, proposed minSdk 26 (confirm dependency and device support), target current Play requirement at release rather than hardcoding it here. Flutter Material 3, Riverpod or equivalent pinned state management (choose one), Drift/SQLite with migrations, Dart pure domain and scheduler interfaces, platform service for TTS and optional LLM. Android Kotlin/JNI or FFI bridge only where needed. Flutter's offline-first guidance and Drift [R16–R17]. No backend required for MVP. iOS/web are future ports; no claim that Android native libraries work there.

```
Presentation (screens, state, accessible widgets)
  -> Application use cases (session, review, exam, dictionary)
     -> Domain (grader, scheduler, prerequisites, rule lookups)
        -> Repository interfaces
           -> SQLite content database (versioned, replaceable)
           -> SQLite user database (persistent events, settings, progress)
           -> Local media store / TTS platform adapter
           -> Optional TutorService -> native inference -> downloaded model
```

Separate content and user data, reference stable IDs, never overwrite learner DB with content update. Search via normalized index/SQLite FTS only after testing Italian and Devanagari tokenization; fallback normalized LIKE for small packs. Package immutable core content assets with app. Content version manifest includes schema version, source version, license inventory, asset checksums and minimum app version. Download into staging, verify checksums and authenticated manifest for remote updates, install atomically; retain last good pack and migrate card references by explicit ID aliases. Do not fetch arbitrary URLs from AI output.

## Data model (logical contract, finalize via ADR before parallel implementation)
| Table | Primary fields / relations |
|---|---|
| source | id, URL, publisher, release_date, retrieved_at, jurisdiction, license_status, checksum |
| concept | id, type, topic_id, canonical_it, prerequisites, status, content_version |
| lexeme | concept_id, lemma, POS, article, gender, plural, IPA, register, frequency, definition_it |
| inflection | id, lexeme_id, form, mood, tense, person, number, irregular_flag |
| translation | entity_id, locale, text, sense, reviewer, status, revision; unique entity/locale/sense |
| sentence | id, it_text, level, context, source_id, rule_id nullable, grammar_tags |
| sentence_concept | sentence_id, concept_id, token/span mapping |
| rule | id, source_id, article, subsection, effective_from/to, approved_explanation, verification_date |
| question | id, external_id nullable, bank_version, official flag, statement_it, answer_bool nullable, topic, figure_id, source_id, rights_status |
| question_concept | question_id, concept_id, role (language/rule) |
| exercise | id, type, prompt, answer_key_json, accepted_aliases, distractor_ids, concept_ids, rule_id, difficulty, variant_group |
| media | id, content_id, kind, local_path, mime, license, author, source_url, alt_text, SHA256, review status |
| lesson | id, unit, ordering, prerequisite IDs, content version |
| lesson_item | lesson_id, item_id, sequence, role |
| card_state | card_id, concept_id, skill, direction, algorithm_version, difficulty, stability, due_utc, last_review_utc, state, reps, lapses |
| review_event | attempt_id UUID, card_id, session_id, content_version, timestamp_utc, response, correct, confidence, hints, latency_ms, rating, before/after state, supersedes nullable |
| mistake | id, attempt_id, category, expected, actual, high_confidence, repair_status |
| session | id, kind, content_version, seed, cursor, status, started_at, exam_deadline, question snapshot |
| exam_attempt | id, session_id, correct_count, wrong_count, unanswered_count, elapsed, passed, split_id |
| setting | key, typed value, updated_at |
| model_manifest | model_id, version, runtime, license, URL, SHA256, bytes, status, installed_path |

Use FK where same DB; enforce cross-DB stable IDs in import checks. Unique `(concept,skill,direction,variant_group)` card. Index card due/status, event card/time, questions topic/bank, translations locale/entity. Store exact official statement and key unchanged. Do not log sensitive data to remote servers; no full speech recordings by default. JSON schemas and repository interfaces are shared contracts; approve before agents branch. Keep DB migrations forward tested; never wipe user data on upgrade.

## Service contracts (language-neutral signatures)
- `ContentRepository.getConcept(id, locale)`; `getLesson(id)`; `search(query, locale, filters)`; `getVerifiedRule(id)`; `installPack(manifest, files)`.
- `Scheduler.review(cardState, rating, nowUtc) -> CardState`; `predictRecall(cardState, nowUtc) -> double?`; `ReviewRepository.recordAttempt(command) -> AttemptResult` (atomic, idempotent).
- `SessionService.next(sessionId) -> ExerciseSnapshot`; `submit(sessionId, attemptId, response, confidence, hints) -> Feedback`; `resume(sessionId)`; `undoLast(sessionId)`.
- `ExamService.start(policyVersion, seed, mode)`; `setAnswer`; `finish`; `report`; no dependency on TutorService.
- `SpeechService.listOfflineItalianVoices()`; `speak(text, locale='it-IT', rate)`; `stop()`; `status()`.
- `TutorService.explain(VerifiedContext, learnerResponse, locale, cancellationToken) -> ExplanationResult`; fallback implementation always available. UI never invokes native runtime directly.

## Pronunciation implementation
Use Android TextToSpeech first; detect installed `it-IT` voice that reports no network requirement [R18]. Offer voice setup if missing, do not claim every device includes offline audio. Use 1.0x and 0.75x speed controls, replay/stop, lifecycle/audio focus handling. Add manifest TTS service visibility when required. For starter content, produce/obtain licensed reviewed audio assets and package them if practical; verify device voice and use bundled audio fallback for each pilot term/sentence. Store IPA reviewed by speaker, stress hints optional; no approximate English spelling presented as authoritative. Review all audio, especially double consonants, stress, open/closed vowels, acronyms, numbers and legal terminology. Nepali meanings are text, Italian pronunciation primary; support-language TTS optional. Future voice recording remains local, explicit permissions, delete button; ASR not equivalent to pronunciation scoring. Evaluate on physical devices in airplane mode.

## Local language model research and decision
| Candidate | Strength | Constraints / recommendation |
|---|---|---|
| Qwen3-1.7B Q4 GGUF [R19–R20] | Apache-2.0 weights; model family lists Italian, English and Nepali; GGUF release | First benchmark; Nepali quality not proven; disable thinking mode using model-supported template/settings; short responses |
| Qwen3-0.6B [R19] | Lower memory and storage | Benchmark low-memory fallback; likely lower reasoning and language quality |
| Meta Llama 3.2 1B/3B Instruct [R21] | Small open-weight models; Italian and English supported | Custom community license, not a standard open-source license; Nepali not among explicitly supported languages; check terms before distribution |
| Gemma 3 1B IT [R22] | Google LiteRT-LM Android reference sample; multilingual | Gemma terms, not Apache model license; benchmark Italian/English/Nepali; device acceleration varies |

No model has been tested here. These are candidates with documented deployment paths, not a claim that they are the newest or best models. Reassess newer alternatives if they meet device/license/quality requirements. Prefer llama.cpp native runtime for GGUF prototype [R23]; compare LiteRT-LM for supported Gemma. Keep native integration isolated under `packages/local_tutor` with a platform bridge. Model weights are not embedded in APK or Git. Optional Wi-Fi download only after user consent, storage/RAM check, license acceptance where applicable, checksum verification, resumable transfer, delete model option. Approximate Q4 weight-only size is 0.5 bytes/parameter plus quantization metadata (1.7B ~0.85 GB raw); actual file, runtime RAM, KV cache, thermal cost and storage overhead must be measured from exact artifact. Do not claim 2GB RAM devices can run it. Test 4/6/8 GB physical devices, arm64, low-storage, background and cancellation. Start context 1024–2048 tokens, output <=160–220 tokens, one inference job, bounded threads, off UI thread; tune on device. No GPU/NPU guarantee.

### AI does not determine legal truth
Use local retrieval from approved rule/word/exercise records; stable IDs and version. Baseline explanation is deterministic and curated. AI may rephrase, compare meanings and generate an extra clearly labelled language-practice example; it cannot change the official answer, invent law, adjudicate ambiguous legal questions, or publish generated questions as official. Provide source citation IDs supplied by retrieval, not hallucinated URLs. If context missing, return curated explanation or 'verified explanation unavailable'. If output contradicts authoritative answer, cites unknown IDs, changes key or fails schema, discard. A syntactically valid output can still be factually wrong; human benchmarks and conservative scope are required. No AI in timed exam. Avoid general chat at MVP.

Prompt contract: system instructions separate from user response/data; user input untrusted. Pass `{locale, original_prompt, expected_answer, actual_answer, error_tag, approved_explanation, source_ids, allowed_examples}`. Output JSON `{explanation, contrast, example_it, example_translation, source_ids}`; validate types, size, IDs, and known answer; escape text for UI. No external tools or privileged operations. Do not send history unless user opts into future network feature. Cache by model/version/content hash/error category/locale; don't store unnecessary personal input; invalidate on content change. A model-generated example is supplemental and not entered into graded bank without review.

### AI benchmark and launch gate
Build 120 reviewed test cases (40 per support language IT/EN/NE), including lexical contrasts, negation, grammar, false driving statements, out-of-scope questions and injection. Two independent language/rule reviewers adjudicate disagreements. Measure correctness, support-language clarity, source grounding, first-token latency, total latency, peak RSS, thermal, battery, install bytes and cancellation. Proposed gate: zero critical legal contradictions or unsafe generated rules in benchmark, >=95% accurate explanations per language, >=90% source-ID compliance (validator must reject all invalid IDs), acceptable device responsiveness (provisional p95 <=12s for short explanation on selected mid-tier phone, to be measured). No test guarantees future correctness. If Nepali fails, ship only curated Nepali, optional AI in validated locales. If hardware fails, default curated mode and skip model installation. AI feature may be delayed without blocking core launch.
