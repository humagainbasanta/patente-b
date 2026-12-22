# AG-011D / antigravity / 2026-12-22T23:19:00Z
Base SHA: e6c6b98 (stacked on PR #48 `agent/antigravity-ag-011c`)
Branch / latest commit: agent/antigravity-ag-011d (pending commit)
Status: review

## Completed
1. **Settings preference (`AppSettings.autoPlayAudio`, default `true`)**:
   - Added `autoPlayAudio` (default `true`, persisted as `auto_play_audio`) to `app/lib/app/app_settings.dart` and `setAutoPlayAudio` to `app/lib/app/providers.dart`.
   - Added **"Play words automatically"** switch (`Key('settings_auto_play_switch')`) in the Audio section of `app/lib/features/settings/settings_screen.dart`.
2. **One-shot auto-play & "Listen again" label in `AudioControlBar`**:
   - Converted `AudioControlBar` (`app/lib/ui/widgets/audio_control_bar.dart`) into a `StatefulWidget` with optional `autoPlay`, `autoPlayKey`, and shared `playedKeys` (`Set<String>`).
   - When `autoPlay` is `true` and an offline Italian voice is available, plays the word once automatically on first appearance of `autoPlayKey`, then displays **"Listen again"** (`l10n.audioListenAgainLabel`).
   - Synchronously marks the key played before scheduling `addPostFrameCallback`, so widget rebuilds and returning to an already-played card never auto-play again.
   - Wired `autoPlay: settings.autoPlayAudio` with session-scoped `_autoPlayedCardKeys` into `LessonPlayerScreen` discover/word cards (`app/lib/features/lesson/lesson_player_screen.dart`), ready for Dictionary Practice (AG-011E) and Road-signs Learn cards (AG-011F).
   - Added `audioListenAgainLabel` and `settingsAutoPlayWords` in `app/l10n/app_{en,it,ne}.arb` and regenerated `app_localizations*.dart`.
3. **Tests & golden**:
   - Added `app/test/features/ag011d_autoplay_test.dart` (auto-play once, "Listen again" label, rebuild immunity, shared `playedKeys` return immunity, Settings toggle default-on + disable persistence).
   - Updated `app/test/features/m1_end_to_end_test.dart`, `app/test/features/onboarding_home_settings_test.dart` (`ensureVisible`), and refreshed `app/test/ui/goldens/word_card_with_picture_light_en.png` (settled "Listen again" state).

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed ...` -> exit 0 (134 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 2.8s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (0 errors) + byte-identical `pack.json`
- `(cd tools/content && dart test)` -> exit 0 (`+38: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+125: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 11.2s)

## Remaining work
- Parts E–F of `docs/handoffs/AG-011-learning-upgrade.md` (proceeding to AG-011E next).
