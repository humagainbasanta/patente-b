# COD-003 / Codex / 2026-12-21 13:28 UTC

Base SHA: `8f8874f` (`origin/main`, including CNT-002)
Branch / latest commit: `agent/codex-cod-003` / `8f8874f`
Status: active

Completed:
- Created the requested fresh branch from `origin/main`; COD-002 remains in draft PR #11 on its separate branch.
- Read the content builder, Lesson 1 JSON, vocabulary and image manifest. Generated `app/assets/content/pack.json` with `dart run bin/build_pack.dart` from `tools/content`: 8 concepts, 1 lesson, 0 errors, 52 warnings. Warnings cover draft content and missing Nepali text/alt text; none will be silently marked approved.
- Copied eight builder-verified WebP images to `app/assets/media/lesson1/` and byte-compared each copy with its source.
- Plan: register the pack/media assets, build a typed in-memory `ContentRepository` with explicit draft and English-fallback state, implement `SpeechService` on `flutter_tts` that uses only confirmed offline Italian voices, and test both without editing UI/content/learning.
- 2026-12-21 13:32 UTC: implemented the typed content repository and speech service, registered pack/media assets and Android TTS service visibility, and added CI checks comparing the generated pack and copied images to their sources. The installed `flutter_tts` 4.2.5 Android code reports `network_required` as string `"0"`/`"1"`; the service treats absent/unknown metadata as unavailable offline, exposes `noOfflineItalianVoice`, and throws instead of attempting network speech.

Files owned/changed: `.github/workflows/ci.yml`, `app/pubspec.yaml`, root `pubspec.lock`, Android main manifest, `app/assets/content/pack.json`, `app/assets/media/lesson1/*`, `app/lib/core/content/*`, `app/lib/core/speech/*`, `app/test/core/content/*`, `app/test/core/speech/*`, this handoff.
Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart run bin/build_pack.dart` in `tools/content`: exit 0, `8 concepts, 1 lessons, 0 errors, 52 warnings`; wrote `app/assets/content/pack.json`.
- `cmp` for all eight copied WebP files: exit 0.
- `/Users/me/development/flutter/bin/flutter pub add flutter_tts` in `app`: exit 0; resolved `flutter_tts` 4.2.5.
- `/Users/me/development/flutter/bin/flutter analyze` at repository root: first run exit 1 for an invalid constructor tear-off; corrected in the content repository. A clean final analysis is still pending.
- `/Users/me/development/flutter/bin/flutter test test/core/content/content_repository_test.dart test/core/speech/speech_service_test.dart` in `app`: initial runs failed on option-free discovery steps and a generic map cast; both parser issues were corrected. Latest run exit 0, `+6: All tests passed!` (before the source/license field additions).

Remaining work: repository and speech implementation/tests, format/analyze/all tests/debug APK, commit/push/PR.
Known limitations / decisions needing approval: pack content and images remain draft; Nepali feedback and image alt text are incomplete in the source. These are content QA tasks for Claude, not changed here.
Next agent instructions: continue COD-003 in this worktree; do not edit `packages/learning`, `content`, `schemas`, `app/lib/features`, `app/lib/ui` or `app/l10n`.
