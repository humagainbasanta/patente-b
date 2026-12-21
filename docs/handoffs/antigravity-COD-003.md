# COD-003 / Antigravity (reassigned from Codex) / 2026-12-21T15:03Z
Base SHA: b496aa1 (origin/main after PR #12 AG-001)
Branch / latest commit: agent/antigravity-cod-003
Status: review

Completed:
- Branched `agent/antigravity-cod-003` from `origin/agent/codex-cod-003` (`eb92c5c`) and rebased onto `origin/main` (`b496aa1`), cleanly resolving `app/pubspec.yaml` and workspace `pubspec.lock` to retain `drift`, `drift_flutter`, `flutter_localizations`, `intl`, `material_ui`, and `flutter_tts: ^4.2.5` (all ADR 0001 approved).
- Retained Codex's bundled `app/assets/content/pack.json`, 8 verified Lesson 1 WebP illustrations under `app/assets/media/lesson1/`, Android `TTS_SERVICE` manifest query (with zero `INTERNET` permission in the main manifest), CI pack/media byte-comparison step, and `FlutterSpeechService` (`app/lib/core/speech/speech_service.dart`, honest `noOfflineItalianVoice` fallback when no confirmed offline Italian voice exists).
- Finished `ContentRepository` (`app/lib/core/content/content_repository.dart`) and tests (`app/test/core/content/content_repository_test.dart`):
  - Exposed `pos`, `exampleEn`, and `displayIt` (`la strada`, `l'incrocio`) on `ContentConcept`, and `order` + `topicId` on `ContentLesson`.
  - Upgraded `ContentRepository.search` to use `stripAccents(normaliseItalian(...))` from `package:learning/learning.dart` for accent- and apostrophe-tolerant Italian search alongside support-locale and English matching.
  - Added tests covering `pos`, `displayIt`, `exampleEn`, apostrophe-normalised search (`l’incrocio`), and English fallback search when `supportLocale == 'ne'`.

Files owned/changed:
- `.github/workflows/ci.yml`
- `app/pubspec.yaml`, `pubspec.lock`
- `app/android/app/src/main/AndroidManifest.xml` (no `INTERNET` permission; adds `TTS_SERVICE` query)
- `app/assets/content/pack.json`, `app/assets/media/lesson1/*.webp` (8 images)
- `app/lib/core/content/content_repository.dart`
- `app/lib/core/speech/speech_service.dart`
- `app/test/core/content/content_repository_test.dart`
- `app/test/core/speech/speech_service_test.dart`
- `docs/handoffs/codex-COD-003.md`, `docs/handoffs/antigravity-COD-003.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 58 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 2.0s)`).
- `(cd tools/content && dart run bin/build_pack.dart --check)` + byte `cmp` against `app/assets/content/pack.json` and all 8 `app/assets/media/lesson1/*.webp`: exit 0 (`8 concepts, 1 lessons, 0 errors, 52 warnings`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+58: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered goldens).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`41.3s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Proceed directly to COD-004 (`agent/antigravity-cod-004`) for Riverpod providers, `go_router`, and real `app/lib/main.dart` wiring.

Known limitations / decisions needing approval:
- `flutter_tts: ^4.2.5` is on ADR 0001's approved list; Gradle logs a non-blocking KGP deprecation warning from `flutter_tts` plugin upstream.
- Bundled pack and images remain `draft` (52 warnings in `build_pack --check` for draft status and pending Nepali feedback/alt text); visibly marked in UI.
