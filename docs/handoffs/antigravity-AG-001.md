# AG-001 / Antigravity / 2026-12-21T14:45Z
Base SHA: cbe71d2 (origin/main after PR #10 CNT-002, PR #11 COD-002, PR #13 ADR material_ui approval)
Branch / latest commit: agent/antigravity-ag-001
Status: review

Completed:
- **Design tokens & Material 3 themes** (`app/lib/ui/tokens/`, `app/lib/ui/theme/app_theme.dart`):
  - `AppColorPalettes` (Light, Dark, High-Contrast Light, High-Contrast Dark) + `AppSemanticColors` `ThemeExtension` covering `correct`, `warning`, `incorrect`, `skipped`, `draft`, `fallback`, and all 5 `MasteryLabel` tones (`package:learning/learning.dart`), with WCAG AA (`≥ 4.5:1`) and High-Contrast AAA (`≥ 7.0:1`) contrast verified in unit tests.
  - `AppTypography` `ThemeExtension` with `Noto Sans Devanagari` / `Noto Sans` fallback, `+0.15` Devanagari line-height headroom (`devanagariTextHeightBehavior`), `AppTypography.forText` inline Devanagari detection, `tabular()` figures, and caption floor `≥ 13sp`.
  - `AppSpacing` (8dp rhythm), `AppRadii`, `AppTouchTargets` (`48dp` minimum), `AppBreakpoints` (`WindowClass`: compact `<600dp`, medium `600–839dp`, expanded `≥840dp`), and `AppMotion` honouring system `disableAnimations` and in-app `reduceMotionOverride`.
- **Migrated to owner-approved `material_ui` (ADR 0001 PR #13)**:
  - Added `material_ui: ^1.14.0` via `flutter pub add material_ui` in `app/`.
  - Switched all UI and UI test imports from `package:flutter/material.dart` to `package:material_ui/material_ui.dart`, removed all `deprecated_member_use` ignores and removed the workaround `header:` from `app/l10n.yaml` so `gen-l10n` emits `package:material_ui/material_ui.dart` directly.
- **Localisation (`app/l10n/`, `app/l10n.yaml`, `app/lib/ui/l10n/`)**:
  - Added ADR 0001 approved `flutter_localizations` + `intl` and `generate: true` in `app/pubspec.yaml` (updating workspace `pubspec.lock`).
  - Authored `app_en.arb`, `app_it.arb`, and `app_ne.arb` (natural Nepali Devanagari) with formatted codegen into `app/lib/ui/l10n/` (`format: true`).
  - Added `LocalizedString` (`localized_text.dart`) resolving `en`/`it`/`ne` and returning `isEnglishFallback: true` whenever Nepali is missing or blank.
- **Shared widgets & UI speech contract** (`app/lib/ui/contracts/`, `app/lib/ui/widgets/`):
  - `UiSpeechController` + `FakeUiSpeechController` matching ADR 0001 `SpeechService`.
  - `DraftBadge` & `DraftContentBanner`, `LocalizedFallbackText`, `AudioControlBar` (`1.0x`/`0.75x`, Stop toggle, live-region announcement, missing offline voice card with IPA hint + `"How to install"` Android Settings guide + `"Re-check"`), `ConceptMediaFrame`, `MasteryChip`, `SemanticFeedbackBanner`, and `ConfidenceRatingBar`.
- **Responsive App Shell & Showcase** (`app/lib/ui/shell/`):
  - `AppDestination` (Learn, Review, Dictionary, Exam, Progress), `AppShell` (`NavigationBar` `<600dp`, accessible scrollable bottom nav bar when compact text scale `> 1.35x`, `NavigationRail` `600–839dp`, extended `NavigationRail` `≥840dp`, Settings icon button, due-count badge on Review tab, optional draft badge strip), and fake-backed `AppShellShowcase`.
- **Tests & CI golden separation** (`app/test/ui/`, `app/dart_test.yaml`, `.github/workflows/ci.yml`):
  - Tagged `app/test/ui/golden_test.dart` with `@Tags(['golden'])` + `library;` and declared `golden:` in `app/dart_test.yaml` (keeping the 2% pixel-diff comparator as is).
  - Updated `.github/workflows/ci.yml` `"Test app"` step to `flutter test --exclude-tags golden` (integrator-approved one-line edit) because the 6 committed goldens are **macOS-rendered** and Linux text rasterisation differs.
  - Goldens continue to run locally via `flutter test --tags golden`.

Files owned/changed:
- `app/pubspec.yaml`, `pubspec.lock` (ADR 0001 approved `flutter_localizations`, `intl`, `material_ui: ^1.14.0`, `generate: true`)
- `app/l10n.yaml`, `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`
- `app/dart_test.yaml`
- `.github/workflows/ci.yml` (one-line `--exclude-tags golden` update approved by integrator)
- `app/lib/ui/**`
- `app/test/ui/**` (4 test suites + 6 macOS-rendered golden PNGs)
- `docs/handoffs/antigravity-AG-001.md`

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/flutter pub get`: exit 0 (`Got dependencies!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart pub get)`: exit 0 (`Got dependencies!`).
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 54 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 2.6s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --exclude-tags golden)`: exit 0 (`+52: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter test --tags golden)`: exit 0 (`+6: All tests passed!`, macOS-rendered goldens).
- `(cd packages/learning && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+123: All tests passed!`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart test)`: exit 0 (`+16: All tests passed!`).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`16.4s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Verify PR #12 CI is green on GitHub Actions; wait for Claude to merge PR #12.
- After PR #12 merges: take over COD-003 (`agent/antigravity-cod-003` from `origin/agent/codex-cod-003`), then COD-004, then AG-002..AG-004.

Known limitations / decisions needing approval:
- Committed golden PNGs (`app/test/ui/goldens/*.png`) are macOS-rendered and verified locally via `flutter test --tags golden`; Linux CI runs `flutter test --exclude-tags golden`.
- All added dependencies (`flutter_localizations`, `intl`, `material_ui`) are approved in ADR 0001 (updated in PR #13).
