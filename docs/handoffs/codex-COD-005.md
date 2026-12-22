# COD-005 / Codex / 2026-12-21 23:55 UTC

Base SHA: `6e4ff21` (`origin/main`)
Branch / implementation commit: `agent/codex-cod-005` / `cb661d6`
Status: review

Completed:
- Created a fresh branch from `origin/main`; left superseded COD-003 untouched.
- Configured release signing from gitignored `app/android/key.properties`, with the Android debug key when the file is absent. A present but incomplete signing file fails the build.
- Enabled R8 code shrinking and resource shrinking for release builds.
- Added split release build and arm64 APK artifact upload to CI; CI now runs the same test and format commands used locally.
- Documented builds, signing, and phone installation in `app/README.md`.
- Verified the arm64 APK is signed with `CN=Android Debug` under the fallback. `aapt dump permissions` showed only `com.patenteitaliano.app.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, no `INTERNET`. R8 mapping and resource files were produced.

Files owned/changed: `app/android/app/build.gradle.kts`, `app/android/app/proguard-rules.pro`, `.github/workflows/ci.yml`, `app/README.md`, this handoff.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test` — exit 0; `Formatted 83 files (0 changed) in 0.20 seconds.`
- `flutter analyze` — exit 0; `No issues found! (ran in 1.2s)`.
- `cd app && flutter test --timeout 60s` — exit 0; `+79: All tests passed!`.
- `cd packages/learning && flutter test --timeout 60s` — exit 0; `+123: All tests passed!`.
- `cd tools/content && flutter test --timeout 60s` — exit 0; `+16: All tests passed!`.
- `cd app && flutter build apk --debug` — exit 0; `Built build/app/outputs/flutter-apk/app-debug.apk` (11.3s Gradle task).
- `cd app && flutter build apk --release --split-per-abi` — initial attempt failed on an unresolved Kotlin DSL `java.util.Properties()` reference; corrected with `import java.util.Properties`. Retry exit 0; `Built` armeabi-v7a (18.5MB), arm64-v8a (20.7MB), x86_64 (22.0MB), Gradle task 61.2s.
- `git diff --check` — exit 0, no output.

APK sizes (`stat -f '%N %z bytes'`):
- `app-arm64-v8a-release.apk`: 20,714,392 bytes.
- `app-armeabi-v7a-release.apk`: 18,492,888 bytes.
- `app-x86_64-release.apk`: 21,996,588 bytes.

Remaining work: push, open draft PR, observe CI. Then start COD-006 from fresh `origin/main` after COD-005 PR is open.
Known limitations / decisions needing approval: absent `key.properties` produces a debug-signed test release; the fallback does not provide a store signing identity. Flutter emits a future compatibility warning for `flutter_tts` applying Kotlin Gradle Plugin, but both APK builds passed.
Next agent instructions: work on COD-005 only in this branch; do not resume COD-003 or modify Antigravity UI or Claude-owned packages/content.

## 2026-12-22 00:00 UTC — CI correction
Claude reported that Linux CI cannot compare the macOS-rendered golden files. Updated only the app CI test step to `flutter test --timeout 60s --exclude-tags golden` and pushed commit `1364a55` to PR #22. The local all-test result above remains `+79: All tests passed!`; CI rerun is pending.
