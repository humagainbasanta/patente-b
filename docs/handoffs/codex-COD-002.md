# COD-002 / Codex / 2026-12-21 13:17 UTC

Base SHA: `985f4c8` (`origin/main`, merged COD-001)
Branch / latest commit: `agent/codex-cod-002` / `985f4c8`
Status: active

Completed:
- Created the requested fresh branch from `origin/main`; worktree was clean.
- Read `LearnerStore`, `LearningService`, `CardState`, `ReviewEvent`, `SessionState`, the in-memory store and `service_test.dart` parity scenarios.
- Plan: create a versioned Drift schema for cards, append-only events and sessions; implement `LearnerStore` with a persistent Flutter database and injectable in-memory executor for tests; test migration, rollback, event ordering, restart persistence and service parity. Use only ADR-approved Drift dependencies.
- 2026-12-21 13:23 UTC: implemented the Drift-backed store, event snapshot codec, schema version 2 and a version-1 fixture migration. Stored UTC timestamps in microseconds so persistence preserves Dart `DateTime` precision. The parity suite copies all 24 scenarios from `packages/learning/test/service_test.dart`, adapting only store setup, event inspection, object identity and fault injection via SQLite triggers. Added a file-close/reopen persistence test.
- 2026-12-21 13:25 UTC: all local gates passed, including the debug APK. Removed the unnecessary direct `sqlite3_flutter_libs` dependency after inspecting `drift_flutter` 0.3.1; it still arrives transitively as a no-op compatibility package. Extended the reopen test to retry the same attempt ID after restart; final checks are being rerun for that test edit.
- 2026-12-21 13:26 UTC: final gates passed after the restart-idempotency assertion and dependency cleanup. The main Android manifest remains without INTERNET permission. The debug APK is 173 MB; this is a debug artifact, not a release-size measurement.

Files owned/changed: `app/pubspec.yaml`, root `pubspec.lock`, `app/lib/core/db/*`, `app/test/core/db/*`, this handoff.
Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/flutter pub add drift drift_flutter sqlite3_flutter_libs` and `/Users/me/development/flutter/bin/flutter pub add --dev drift_dev build_runner` in `app`: both exit 0. Resolved Drift 2.36.0, drift_flutter 0.3.1, sqlite3_flutter_libs 0.6.0+eol, drift_dev 2.36.0 and build_runner 2.17.2.
- `/Users/me/development/flutter/bin/dart run build_runner build` in `app`: exit 0, generated `learner_database.g.dart`.
- `/Users/me/development/flutter/bin/flutter test test/core/db/drift_service_parity_test.dart` in `app`: exit 0, `+24: All tests passed!` (Drift warned about multiple isolated test databases; test-only warning suppression added after this run).
- `/Users/me/development/flutter/bin/flutter test test/core/db/learner_database_migration_test.dart` in `app`: first run from root used the wrong test path and failed; second run from `app` exposed a fixture opening requirement and an import name collision; corrected both; latest run exit 0, `+2: All tests passed!`.
- `/Users/me/development/flutter/bin/dart format app/lib/core/db app/test/core/db`: exit 0, `Formatted 6 files (5 changed)`.
- `/Users/me/development/flutter/bin/flutter analyze` at repository root: exit 0, `No issues found! (ran in 2.8s)` before the final test-only warning suppression edit.
- Full gate before the reopen-test edit: `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test` exit 0, `Formatted 28 files (0 changed)`; `flutter analyze` exit 0, `No issues found! (ran in 2.8s)`; `flutter test` in `app` exit 0, `+27: All tests passed!`; `dart test` in `packages/learning` exit 0, `+123: All tests passed!`; `dart test` in `tools/content` exit 0, `+10: All tests passed!`; `flutter build apk --debug` in `app` exit 0, `Running Gradle task 'assembleDebug'... 61.6s` and `✓ Built build/app/outputs/flutter-apk/app-debug.apk`.
- Final gate after the reopen-test edit: formatting exit 0, `Formatted 28 files (0 changed)`; `flutter analyze` exit 0, `No issues found! (ran in 2.3s)`; `flutter test` in `app` exit 0, `+27: All tests passed!`; `dart test -r compact` in `packages/learning` exit 0, `+123: All tests passed!`; `dart test -r compact` in `tools/content` exit 0, `+10: All tests passed!`; `flutter build apk --debug` in `app` exit 0, `Running Gradle task 'assembleDebug'... 4.3s` and `✓ Built build/app/outputs/flutter-apk/app-debug.apk`.
Remaining work: commit, push and open COD-002 PR; monitor CI and hand off to Claude for review/merge.
Known limitations / decisions needing approval: none identified.
Next agent instructions: continue COD-002 here; do not edit `packages/learning`, `app/lib/features`, `app/lib/ui` or content.
