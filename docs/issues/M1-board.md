# M1 issue board (integrator: Claude)

| ID | Owner | Title | Depends on | Status |
|---|---|---|---|---|
| ADR-0001 | Claude | Shared contracts, roles, layout | — | done (#2) |
| COD-001 | Codex | Dart workspace + Flutter app scaffold + CI (format, analyze, test, debug APK) | ADR-0001 | ready |
| COD-002 | Codex | Drift learner DB implementing `LearnerStore` + migration test; parity with packages/learning/test/service_test.dart | LRN-004 | done (PR #11) |
| COD-003 | Antigravity (reassigned from Codex) | Content-pack loader (assets → in-memory `ContentRepository`) + `SpeechService` on flutter_tts; generate pack with `tools/content` | COD-001 | in progress — continue from `agent/codex-cod-003` (eb92c5c) |
| COD-004 | Antigravity (reassigned from Codex) | DI wiring: providers for LearningService, ContentRepository, SpeechService; app router | COD-001 | after COD-003 |
| AG-001 | Antigravity | Design system (theme, typography incl. Devanagari, colour tokens, 200% font), app shell + bottom nav | COD-001 | ready after COD-001 |
| AG-002 | Antigravity | Onboarding (support language EN/NE, offline voice check) + Home (today's goal, due count) | AG-001 | |
| AG-003 | Antigravity | Lesson player: discover / choice / image choice / listening / typed / true-false screens, feedback sheet, confidence buttons, undo | AG-001, fake from LRN-004 | |
| AG-004 | Antigravity | Dictionary list + detail; Progress; Exam UI shell (timer, Vero/Falso) | AG-001 | |
| LRN-004 | Claude | `LearningService.recordAttempt` / undo, `LearnerStore` interface, in-memory fake | ADR-0001 | done (#3) |
| LRN-005 | Claude | Review queue (`buildQueue`, `insertRepair`) | LRN-004 | done (#4) |
| LRN-006 | Claude | Mastery labels, exam scoring, timer, readiness | LRN-004 | done (#5) |
| CNT-001 | Claude | Lesson 1 (8 terms, 28 steps) + pack builder/validator | ADR-0001 | done (#6); images pending (CNT-002) |
| CNT-002 | Claude | Images + alt text for the 8 terms, Nepali feedback drafts | owner approval of generation cost | |
| INT-001 | Claude | Integration test: offline lesson → kill → resume; emulator smoke test | all above | |

## Toolchain on the owner's Mac (2026-12-21)
Flutter 3.50.3 / Dart 3.14.3 at `~/development/flutter`; Android SDK at `~/Library/Android/sdk` (platform 36, build-tools 36.1.0, emulator, android-36 Play Store arm64 image); JDK 17 at `/opt/homebrew/opt/openjdk@17`. PATH is set in `~/.zshrc`. `packages/learning` usage for UI fakes: `import 'package:learning/testing.dart'` (`InMemoryLearnerStore`, `FakeClock`).

## Reassignment 2026-12-21 (owner decision)
Codex hit its usage limit (resets 19:10 local) mid-COD-003. Owner reassigned COD-003 and COD-004 to
Antigravity. Codex's unfinished work is saved on `agent/codex-cod-003` (eb92c5c). For these two tasks
Antigravity may edit Codex's paths: `app/lib/core/content`, `app/lib/core/speech`, `app/lib/app`,
`app/assets`, Android config and `.github/workflows/ci.yml`. When Codex returns it takes the next
unassigned platform work; it does not resume COD-003/004.
