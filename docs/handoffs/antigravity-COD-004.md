# COD-004 / Antigravity (reassigned from Codex) / 2026-12-21T15:11Z
Base SHA: a3e58e3 (branched from agent/antigravity-cod-003 / PR #15)
Branch / latest commit: agent/antigravity-cod-004
Status: review

Completed:
- Added ADR 0001 approved dependencies in `app/pubspec.yaml`: `flutter_riverpod: ^3.5.0`, `go_router: ^18.2.1`, `path_provider: ^2.1.5`, `uuid: ^4.7.0`.
- Implemented offline settings persistence (`app/lib/app/app_settings.dart`): `AppSettings`, `AppSettingsStore`, `FileAppSettingsStore` (atomic JSON persistence via `path_provider`), and `InMemoryAppSettingsStore` for tests.
- Implemented `SpeechServiceUiAdapter` (`app/lib/app/speech_controller_adapter.dart`) bridging COD-003's `SpeechService` (`FlutterSpeechService`) to AG-001's `UiSpeechController`, preserving honest `noOfflineItalianVoice` / `unavailable` states.
- Implemented `LearnerProgressSnapshot` & `LearnerProgressQueries` (`app/lib/app/learner_progress_snapshot.dart`) reading cards, events, due items, `masteryOf`, recurring errors, weekly active days, delayed recall, and lesson session states from `DriftLearnerStore` (with clean fallback for `InMemoryLearnerStore`), plus `clearAllLearnerData` and JSON export.
- Implemented Riverpod 3 providers (`app/lib/app/providers.dart`): `clockProvider`, `learnerDatabaseProvider`, `learnerStoreProvider` (`DriftLearnerStore`), `learningServiceProvider`, `contentRepositoryProvider`, `speechServiceProvider`, `uiSpeechControllerProvider`, `appSettingsStoreProvider`, `appSettingsProvider` (`AsyncNotifierProvider`), `progressRevisionProvider`, and `learnerProgressProvider`.
- Implemented `go_router` (`app/lib/app/app_router.dart`) with onboarding redirect gating, `StatefulShellRoute.indexedStack` hosting `AppShell` (Learn, Review, Dictionary, Exam, Progress) with live `dueCount` and `showDraftBadge`, and routes for `/onboarding`, `/settings`, `/lesson/:lessonId`, `/review-session`, and `/dictionary/:conceptId`.
- Replaced placeholder `app/lib/main.dart` with `ProviderScope(child: PatenteItalianoApp())` (`app/lib/app/patente_app.dart`) wiring `AppTheme` (Light/Dark/High-Contrast + locale + reduce motion), `AppLocalizations`, and `GoRouter`.
- Updated `app/test/widget_test.dart` and added `app/test/app/app_wiring_test.dart` covering `FileAppSettingsStore`, `SpeechServiceUiAdapter`, and full `go_router` + `AppShell` navigation.

Files owned/changed:
- `app/pubspec.yaml`, `pubspec.lock`
- `app/lib/main.dart`
- `app/lib/app/app_settings.dart`
- `app/lib/app/speech_controller_adapter.dart`
- `app/lib/app/learner_progress_snapshot.dart`
- `app/lib/app/providers.dart`
- `app/lib/app/app_router.dart`
- `app/lib/app/patente_app.dart`
- `app/test/widget_test.dart`
- `app/test/app/app_wiring_test.dart`
- `docs/handoffs/antigravity-COD-004.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 65 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 2.1s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+61: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`10.0s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Proceed directly to AG-002 (`agent/antigravity-ag-002`) for real Onboarding, Home, and Settings screens.

Known limitations / decisions needing approval:
- Branched from `agent/antigravity-cod-003` (PR #15); merge PR #15 before this PR (or rebase if needed).
- All added dependencies (`flutter_riverpod`, `go_router`, `path_provider`, `uuid`) are on ADR 0001's approved list.
