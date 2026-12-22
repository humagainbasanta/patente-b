# COD-006 / Codex / 2026-12-22 00:01 UTC

Base SHA: `16fc9f4` (`origin/main`, fast-forwarded from the original fresh branch base `6e4ff21` when M2 board merged)
Branch / implementation commit: `agent/codex-cod-006` / awaiting commit
Status: review preparation

Completed:
- Added Android backup exclusions for `app_flutter/patente_learner.sqlite` and its `-wal`/`-shm` sidecars in modern `data_extraction_rules` (cloud and device transfer) and legacy `full_backup_content`. Drift uses `getApplicationDocumentsDirectory()`; Android path provider maps it to `app_flutter`.
- Added a native Android document picker channel using `ACTION_CREATE_DOCUMENT` and `ACTION_OPEN_DOCUMENT` with `EXTRA_LOCAL_ONLY`, without dependencies or network permissions.
- Added JSON export/import of learner cards, review history and session cursors. Import validates format and event payloads, then replaces rows transactionally; a failed write rolls back.
- Added round-trip/rollback test. The arm64 merged release manifest references both backup rule resources, and `aapt dump permissions` showed no `INTERNET` permission.

Files owned/changed: `app/android/app/src/main/AndroidManifest.xml`, `app/android/app/src/main/res/xml/{data_extraction_rules,full_backup_content}.xml`, `app/android/app/src/main/kotlin/com/patenteitaliano/app/MainActivity.kt`, `app/lib/core/db/learner_progress_transfer.dart`, `app/test/core/db/learner_progress_transfer_test.dart`, this handoff.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test` — exit 0; `Formatted 85 files (0 changed) in 0.19 seconds.`
- `flutter analyze` — exit 0; `No issues found! (ran in 1.3s)`.
- `cd app && flutter test --timeout 60s` — exit 0; `+80: All tests passed!`.
- `cd packages/learning && flutter test --timeout 60s` — exit 0; `+123: All tests passed!`.
- `cd tools/content && flutter test --timeout 60s` — exit 0; `+16: All tests passed!`.
- `cd app && flutter build apk --debug` — exit 0; `Built build/app/outputs/flutter-apk/app-debug.apk` (8.2s Gradle task).
- `cd app && flutter build apk --release --split-per-abi` — exit 0; built armeabi-v7a 18.5MB, arm64-v8a 20.7MB, x86_64 22.0MB (18.8s Gradle task).
- `cd app && flutter test --timeout 60s test/core/db/learner_progress_transfer_test.dart` — initial fixture `const ChoiceKey` compilation failure and identity-only assertions corrected; final exit 0, `+1: All tests passed!`.
- `git diff --check` — exit 0, no output.
- After adding `EXTRA_LOCAL_ONLY`, reran `cd app && flutter build apk --debug` — exit 0; `Built build/app/outputs/flutter-apk/app-debug.apk` (2,247ms Gradle task), and `cd app && flutter build apk --release --split-per-abi` — exit 0; built armeabi-v7a 18.5MB, arm64-v8a 20.7MB, x86_64 22.0MB (4.5s Gradle task).

Remaining work: final diff review, commit, push, open draft PR, observe CI. COD-007 starts after COD-005 merges, from a fresh `origin/main` branch.
Known limitations / decisions needing approval: no new dependency is needed. The service and Android picker exist, but Antigravity must add a Settings UI entry point because `app/lib/features` and `app/lib/ui` are out of Codex scope. The JSON file covers learner DB rows; bookmarks and exam summaries live in a separate settings file. `flutter_tts` still emits its Kotlin Gradle Plugin future-compatibility warning during both APK builds.
Next agent instructions: complete review and PR. Do not edit Antigravity UI or Claude-owned packages/content.
