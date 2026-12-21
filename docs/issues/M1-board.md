# M1 issue board (integrator: Claude)

| ID | Owner | Title | Depends on | Status |
|---|---|---|---|---|
| ADR-0001 | Claude | Shared contracts, roles, layout | — | in review |
| COD-001 | Codex | Dart workspace + Flutter app scaffold + CI (format, analyze, test, debug APK) | ADR-0001 | ready |
| COD-002 | Codex | Drift learner DB implementing `LearnerStore` + migration test | LRN-004 | blocked |
| COD-003 | Codex | Content-pack loader (assets → in-memory `ContentRepository`) + `SpeechService` on flutter_tts | COD-001, CNT-001 schema | ready after COD-001 |
| COD-004 | Codex | DI wiring: providers for LearningService, ContentRepository, SpeechService; app router | COD-001 | ready after COD-001 |
| AG-001 | Antigravity | Design system (theme, typography incl. Devanagari, colour tokens, 200% font), app shell + bottom nav | COD-001 | ready after COD-001 |
| AG-002 | Antigravity | Onboarding (support language EN/NE, offline voice check) + Home (today's goal, due count) | AG-001 | |
| AG-003 | Antigravity | Lesson player: discover / choice / image choice / listening / typed / true-false screens, feedback sheet, confidence buttons, undo | AG-001, fake from LRN-004 | |
| AG-004 | Antigravity | Dictionary list + detail; Progress; Exam UI shell (timer, Vero/Falso) | AG-001 | |
| LRN-004 | Claude | `LearningService.recordAttempt` / undo, `LearnerStore` interface, in-memory fake | ADR-0001 | in progress |
| LRN-005 | Claude | Review queue | LRN-004 | |
| LRN-006 | Claude | Mastery labels, exam scoring | LRN-004 | |
| CNT-001 | Claude | content-pack schema, validator, Lesson 1 (8 terms), images, alt text | ADR-0001 | |
| INT-001 | Claude | Integration test: offline lesson → kill → resume; emulator smoke test | all above | |
