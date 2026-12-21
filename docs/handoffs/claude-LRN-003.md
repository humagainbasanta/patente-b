# LRN-003 / Claude / 2026-12-21 UTC
Base SHA: 393319b (agent/claude-learning)
Branch / latest commit: agent/claude-learning; see `git log`
Status: review

Completed (test-first, `test/grader_test.dart`, 32 tests):
- `normaliseItalian`: Italian NFC composition (vowel + grave/acute/circumflex), apostrophe variants to `'`, no space after apostrophe, whitespace collapse incl. no-break spaces, terminal `.!?;:` removed, case-fold unless case-sensitive. `stripAccents` helper.
- `gradeTyped` with `TypedAnswerKey(accepted, policy)`: exact match against canonical + aliases; accent and article errors diagnosed separately and forgiven only when the item's `TypedPolicy` says so (still reported in `errors`); accent errors on meaning-changing words (è/e, sì/si, là/la, dà/da, né/ne ...) never forgiven; added/removed negation (non, né, mai, nessuno, niente, nulla, senza ...) tagged; one-edit typos diagnosed as `spelling` but never passed; empty = skipped.
- `gradeChoice` (exact option ID, invalid ID throws, key validated), `gradeTrueFalse` (null = skipped; exam treatment is LRN-006 policy).
- `gradeOrder`: any reviewed sequence correct; unlisted permutation of the same tokens is incorrect + `needsContentReview`.

Decisions made (please review):
- No new dependency for Unicode normalisation: composition covers Italian accented vowels only. If content ever needs wider NFC, add a normaliser package (needs owner approval).
- Stricter than the spec: no edit-distance auto-pass for any word, not only negation/safety terms. Near misses are feedback only.
- Leniency is opt-in per item (default strict), matching "lenient meaning mode only where specified".
- ErrorCategory covers what the grader can detect (article, accent, spelling, negation, wordOrder, other). Gender, plural, verb form, preposition and rule misconception tags must come from reviewed distractor metadata (Muse / content schema).
- Accent-sensitive and negation word lists are in code for now; candidates to move into reviewed content data.

Files changed: packages/learning/lib/{learning.dart, src/normalise.dart, src/grader.dart}, packages/learning/test/grader_test.dart, docs/handoffs/claude-LRN-003.md

Tests run (packages/learning, dart = ~/.local/dart-sdk/bin/dart 3.14.4):
- `dart format --set-exit-if-changed .` -> 0 changed
- `dart analyze --fatal-infos` -> No issues found
- `dart test` -> +69: All tests passed

Remaining: LRN-004 recordAttempt with fakes (needs ADR 0001 shapes, or a proposal from Claude), LRN-005 due queue, LRN-006 mastery and exam scoring. Article detection only looks at the first word (no articulated prepositions such as "della").

## Repository and visibility (2026-12-21)
- `main` (0bf853b) and the four agent branches are pushed to github.com/humagainbasanta/patente-b. `gh` 2.108.0 is the Git credential helper on this machine (expiring token, refreshed by gh).
- Owner decision: the repository stays **public**. This overrides "private repository" in README.md and docs/DELIVERY.md (M0); those shared docs are unchanged pending integrator/owner edit. Consequence for all agents: never commit secrets, learner data, unlicensed media or unreviewed official question-bank text, because every push is published.
