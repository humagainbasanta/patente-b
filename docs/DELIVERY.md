# 05 | Delivery, testing, release and risk

## Milestones (sequence, not a guaranteed schedule)
| Milestone | Work and exit gate |
|---|---|
| M0 Day 1 kickoff | Private repo, toolchain check, approved ADRs, branch/worktree setup, schemas and contract fixtures, CI skeleton. Build app shell and one vertical slice with starter terms. |
| M1 Core pilot | Offline lesson and dictionary, three ratings, deterministic grading, due queue, persistence, audio fallback, mistake repair; physical device smoke test and schema CI. |
| M2 Curriculum pilot | Nouns/verbs/phrases/sentences and reviewed translations, content importer and versioning, accessibility, progress, export/import, 5–10 user pilot. |
| M3 Exam | Validated question-bank rights/import or clearly original practice bank, topic mapping, timers, review reports, held-out tests; rule review and exam settings verified. |
| M4 Optional local AI | Device benchmark, curated fallback, model downloader, explain differently, privacy and quality gates; defer if targets fail. |
| M5 Beta/release | Internal test track, localization, crash/upgrade tests, license/attribution, privacy notice, Play requirements check, release signing and reviewer approvals. |

First day concrete order: owner creates repo; Codex initialises Flutter app and locks toolchain; agents agree schema/service contracts in `docs/adr/0001-*`; branch with shared baseline; implement a thin end-to-end flashcard -> grading -> review event -> next due -> feedback. Claude reviews scheduler reference tests; Antigravity supplies UI and content fixture; Muse supplies content/QA workflow and seed reviews. Integrator merges contracts before feature branches. Finish with APK debug build only if tests pass, demo on target device, record blockers. Do not work on LLM until core loop is demonstrable.

## Acceptance checks
- Unit: rating mapping, deterministic normalization, grading edge cases, FSRS reference fixtures, due sorting, mastery, exam pass boundary, content JSON validation, checksum, locale fallback.
- Integration: complete offline lesson after process kill; duplicate attempt replays once; database migration/rollback preserves history; content pack failure preserves last good pack; undo works only within defined scope.
- UI: onboarding, reveal/rating/buttons/swipe/undo, keyboard and screen reader, 200% font, RTL not required for IT/EN/NE but Devanagari rendering checked, no color-only feedback, missing audio and images, exit/resume, exam timer. Golden tests at 360dp and tablet widths.
- Device: Android low/mid/high RAM, airplane mode after fresh install, offline voice absent/present, background audio, storage exhaustion, thermal and cancellation, model not installed/corrupt, app restart/update, no unexpected network calls in core.
- Content: independently verify official key count and figure mapping against source, translations/grammar and legal review, media rights and alt text. Test holdout questions not taught verbatim; don't claim authentic official sampling if only stratified original set.
- Security: dependency and license scan, no secrets in Git or logs, signed/verified remote packs, safe paths and zip traversal protections, bounded download and model context, privacy opt-in, export/reset confirmations, no arbitrary execution of AI output.

Provisional nonfunctional targets: core startup p95 <=3s and local interactions <=150ms on selected mid-tier device (measure cold vs warm); no jank during inference; initial app + core pack target <=100MB excluding optional models, measure and adjust; no account or internet required for complete pilot; 100% reviewed release records; zero lost attempts in scripted crash/replay tests. Document test hardware and actual metrics rather than claiming targets met.

## Data protection and release
Account-free by default. Local SQLite in app sandbox; do not promise database encryption unless implemented; Android device security is baseline. Exclude learner DB/model files from automatic backup if inappropriate; document chosen Android backup policy. Export progress as versioned JSON with consent and warning that it may include typed answers; import validates size/schema. Local reset deletes learner data; model delete separate. Optional telemetry/cloud requires distinct consent, retention and deletion policy; assess GDPR and Play data safety declarations before launch. No microphone/network permission unless feature needs it; network for optional downloads only. Use dependency notices, model license/AUP, image attribution, and rights register. Product name/trademark clearance before publishing. Release owner holds signing keys; AI agents never receive secrets. Validate current legal/Play requirements at release.

## Risks and mitigations
| Risk | Mitigation |
|---|---|
| Wrong road-law answer harms learner | Verified records authoritative; human reviewer; no LLM scoring; report/rollback |
| User marks everything Easy | Independent retrieval, rating override, spaced evidence, no XP farming |
| LLM too slow or inaccurate in Nepali | Optional; curated fallback; device/locale gates; no mandatory download |
| Question bank reuse not authorised | Rights review, link official source, original practice only until cleared |
| Agents overwrite work | Worktree ownership, issue claims, contracts, PRs and single integrator |
| Bulk content hallucination | Source traceability, draft-only AI, validation and human approvals |
| Offline pronunciation missing | Detect local voices, bundled licensed audio for pilot, honest status |
| Content changes break history | Stable IDs, version snapshots, migration tests and rollback |
| Learners feel overloaded | Small goals, due-first balance, optional reminders, no punitive streaks |

## Decisions requiring owner approval
Product name, repo location/name, Flutter vs native Android (recommend Flutter), minimum device and budget, desired publication and commercial model, reviewers, rights clearance, model download size and privacy policy. Do not assume a business model or create subscriptions/ads. No verified bank import, image collection, APK, model runtime or agent work has been completed by this planning package.
