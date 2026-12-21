# AG-002 / Antigravity / 2026-12-21T15:50Z
Base SHA: 728a653 (branched from agent/antigravity-cod-004 / PR #16)
Branch / latest commit: agent/antigravity-ag-002
Status: review

Completed:
- **OnboardingScreen** (`app/lib/features/onboarding/onboarding_screen.dart`): 3 calm offline steps + Skip setup:
  1. Support language selector (`English` / `नेपाली (Nepali)` updating UI immediately in Devanagari) with honest independent-study scope notice.
  2. Offline Italian voice check wired to `UiSpeechController` (`AudioControlBar` with `1.0x`/`0.75x` test OR honest `noOfflineItalianVoice` fallback + install guide + re-check).
  3. Calm daily study goal (`5 / 10 / 15 / 20 min / day`, no punitive streaks) persisting `completeOnboarding(...)` into `AppSettings`.
- **HomeScreen** (`app/lib/features/home/home_screen.dart`): Today's study goal & 7-day non-punitive consistency dots, Due reviews banner card with `"Review now"` CTA when due > 0, and Module 01 Lesson 1 card showing Italian + support title, step progress (`Start lesson` / `Resume lesson` / `Practise again`), and 8 concept preview chips tinted by `MasteryLabel`.
- **SettingsScreen** (`app/lib/features/settings/settings_screen.dart`): Support language, daily goal, backlog override, default audio speed + offline voice check, high contrast & reduce motion toggles, current system text-scale readout, content pack version/draft badge, offline privacy statement, JSON progress export (with privacy warning), and two-step reset confirmation.
- **ARB localisation**: Added EN/IT/NE strings for Onboarding, Home, and Settings (`app/l10n/app_{en,it,ne}.arb` + regenerated `app/lib/ui/l10n/`).
- **Router & Tests**: Wired Onboarding, Home, and Settings into `app/lib/app/app_router.dart`; updated `app/test/widget_test.dart` and `app/test/app/app_wiring_test.dart`; added `app/test/features/onboarding_home_settings_test.dart` (including 200% text scale at 360×800).

Files owned/changed:
- `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`, `app/lib/ui/l10n/*`
- `app/lib/features/onboarding/onboarding_screen.dart`
- `app/lib/features/home/home_screen.dart`
- `app/lib/features/settings/settings_screen.dart`
- `app/lib/app/app_router.dart`
- `app/test/widget_test.dart`, `app/test/app/app_wiring_test.dart`, `app/test/features/onboarding_home_settings_test.dart`
- `docs/handoffs/antigravity-AG-002.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 69 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 1.4s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+65: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`6.8s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Proceed directly to AG-003 (`agent/antigravity-ag-003`) for Lesson 1 & Review Player.

Known limitations / decisions needing approval:
- Branched from `agent/antigravity-cod-004` (PR #16); merge PR #15 and PR #16 before this PR.
- No new dependencies added.
