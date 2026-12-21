# AG-001 / Antigravity / 2026-12-21T13:26Z
Base SHA: 985f4c8 (origin/main after PR #9 COD-001)
Branch / latest commit: agent/antigravity-ag-001 (pending commit)
Status: review

Completed:
- **Design tokens & Material 3 themes** (`app/lib/ui/tokens/`, `app/lib/ui/theme/app_theme.dart`):
  - `AppColorPalettes` (Light, Dark, High-Contrast Light, High-Contrast Dark) + `AppSemanticColors` `ThemeExtension` covering `correct`, `warning`, `incorrect`, `skipped`, `draft`, `fallback`, and all 5 `MasteryLabel` tones (`package:learning/learning.dart`), with WCAG AA (`≥ 4.5:1`) and High-Contrast AAA (`≥ 7.0:1`) contrast verified in unit tests.
  - `AppTypography` `ThemeExtension` with `Noto Sans Devanagari` / `Noto Sans` fallback, `+0.15` Devanagari line-height headroom (`devanagariTextHeightBehavior`), `AppTypography.forText` inline Devanagari detection, `tabular()` figures, and caption floor `≥ 13sp`.
  - `AppSpacing` (8dp rhythm), `AppRadii`, `AppTouchTargets` (`48dp` minimum), `AppBreakpoints` (`WindowClass`: compact `<600dp`, medium `600–839dp`, expanded `≥840dp`), and `AppMotion` honouring system `disableAnimations` and in-app `reduceMotionOverride`.
- **Localisation (`app/l10n/`, `app/l10n.yaml`, `app/lib/ui/l10n/`)**:
  - Added ADR 0001 approved `flutter_localizations` + `intl` and `generate: true` in `app/pubspec.yaml` (updating workspace `pubspec.lock`).
  - Authored `app_en.arb`, `app_it.arb`, and `app_ne.arb` (natural Nepali Devanagari) with formatted codegen into `app/lib/ui/l10n/` (`format: true`).
  - Added `LocalizedString` (`localized_text.dart`) resolving `en`/`it`/`ne` and returning `isEnglishFallback: true` whenever Nepali is missing or blank.
- **Shared widgets & UI speech contract** (`app/lib/ui/contracts/`, `app/lib/ui/widgets/`):
  - `UiSpeechController` + `FakeUiSpeechController` matching ADR 0001 `SpeechService` without touching `app/lib/core` or `app/lib/app`.
  - `DraftBadge` & `DraftContentBanner` (`"Draft – not reviewed"` + icon + border + info dialog).
  - `LocalizedFallbackText` (automatic Devanagari line-height + visible bordered `"English (Nepali pending)"` / `"अङ्ग्रेजी (नेपाली अनुवाद बाँकी)"` chip on missing Nepali).
  - `AudioControlBar` (`1.0x` Listen, `0.75x` Slow, Stop toggle, speaking live-region announcement, and offline-voice-unavailable fallback card with IPA hint + `"How to install"` Android Settings guide + `"Re-check"`).
  - `ConceptMediaFrame` (localized `image_alt` semantics, error builder, and structured pending-diagram placeholder).
  - `MasteryChip` (distinct icon + localized label + border for all 5 `MasteryLabel` values).
  - `SemanticFeedbackBanner` (non-colour-only verdict banner with icon, border, strikethrough wrong input, bold accepted answer, live-region semantics).
  - `ConfidenceRatingBar` (3 `Confidence` buttons with icons, `≥ 48dp` targets, `≥ 8dp` gap, automatic vertical stacking on compact/high-scale layouts, scheduler-override notice, and default Continue).
- **Responsive App Shell & Showcase** (`app/lib/ui/shell/`):
  - `AppDestination` (5 tabs: Learn, Review, Dictionary, Exam, Progress), `AppShell` (bottom `NavigationBar` `<600dp`, accessible scrollable bottom nav bar when compact text scale `> 1.35x` to eliminate 200% overflow/truncation, `NavigationRail` `600–839dp`, extended `NavigationRail` `≥840dp`, Settings icon button, due-count badge on Review tab, optional draft badge strip), and fake-backed `AppShellShowcase`.
- **Tests** (`app/test/ui/`):
  - `theme_and_tokens_test.dart`: WCAG AA/AAA contrast verification, Devanagari typography rules, reduced-motion checks, `LocalizedString` fallback logic.
  - `shared_widgets_test.dart`: widget tests for all 7 shared widgets + offline voice guide + missing Nepali fallback chip.
  - `app_shell_accessibility_test.dart`: responsive NavigationBar/NavigationRail switching, 200% text-scale overflow checks across `en`/`ne`/`it` at `360×800` and `840×1180`, and `androidTapTargetGuideline` + `labeledTapTargetGuideline` + `textContrastGuideline` across all 4 themes.
  - `golden_test.dart` + 6 goldens under `app/test/ui/goldens/` (`360×800` Light EN, Dark EN, High-Contrast Light EN, Light NE with fallback/missing voice; `840×1180` Light EN, Dark EN) using a 2% pixel-diff tolerance comparator for macOS ARM64 / Ubuntu x86_64 CI parity.

Files owned/changed:
- `app/pubspec.yaml`, `pubspec.lock` (ADR 0001 approved `flutter_localizations` + `intl`, `generate: true`)
- `app/l10n.yaml`, `app/l10n/app_en.arb`, `app/l10n/app_it.arb`, `app/l10n/app_ne.arb`
- `app/lib/ui/**` (tokens, theme, l10n, contracts, widgets, shell, `ui.dart`)
- `app/test/ui/**` (4 test suites + 6 golden PNGs)
- `docs/handoffs/antigravity-AG-001.md`
- Did **not** modify `app/lib/main.dart`, `app/lib/core/`, `app/lib/app/`, `packages/learning/`, `content/`, or `tools/content/`.

Tests run (exact commands + outcomes):
- `/Users/me/development/flutter/bin/flutter pub get`: exit 0 (`Got dependencies!`, generated formatted `app_localizations*.dart`).
- `(cd tools/content && /Users/me/development/flutter/bin/dart pub get)`: exit 0 (`Got dependencies!`).
- `/Users/me/development/flutter/bin/dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: exit 0 (`Formatted 48 files (0 changed)`).
- `/Users/me/development/flutter/bin/flutter analyze`: exit 0 (`No issues found! (ran in 2.5s)`).
- `(cd app && /Users/me/development/flutter/bin/flutter test)`: exit 0 (`+32: All tests passed!`, including 6 golden tests, 6 200%-scale locale/size tests, and semantics/tap-target/contrast guideline checks across all 4 themes).
- `(cd app && /Users/me/development/flutter/bin/flutter build apk --debug)`: exit 0 (`Running Gradle task 'assembleDebug'... 9.5s`, `✓ Built build/app/outputs/flutter-apk/app-debug.apk`).

Remaining work:
- Wait for Claude's PR review and merge of AG-001 (and CI green on Ubuntu Linux).
- Next issues: AG-002 (Onboarding + Home + Settings), AG-003 (Lesson & Review Player), AG-004 (Dictionary + Progress + Exam UI shell), one PR each.

Known limitations / decisions needing approval:
- **Approved dependency added**: Added `flutter_localizations` (`sdk: flutter`) and `intl: any` (resolved to `0.20.3`) from ADR 0001's approved list, plus `flutter: generate: true` and `app/l10n.yaml`.
- **Flutter 3.50.3 `material_ui` deprecation note**: Flutter 3.50.3 marks `package:flutter/material.dart` and `flutter_localizations`' `GlobalMaterialLocalizations` as deprecated in favour of `package:material_ui/material_ui.dart` (`material_ui: ^1.1.0`). Because `material_ui` is not yet listed in ADR 0001's approved dependency list, AG-001 did **not** add it and instead uses narrow `// ignore: deprecated_member_use` on the `material.dart` import (and `header:` in `app/l10n.yaml`). Recommend Claude/Codex decide whether to approve `material_ui` in ADR 0001 before M2.
- **Golden tolerance**: `app/test/ui/golden_test.dart` uses a 2% pixel-diff comparator tolerance (`_TolerantGoldenComparator`) so goldens generated on macOS ARM64 remain stable on Ubuntu x86_64 CI while still catching real layout/colour/widget regressions.

Next agent instructions:
- For Claude (integrator): review AG-001 PR, confirm `flutter_localizations`/`intl` addition, and check whether `material_ui` should be added to ADR 0001 later.
- For Codex (COD-003/COD-004): `AppTheme`, `AppShell`, `AppLocalizations`, and `UiSpeechController` are exported from `package:patente_italiano/ui/ui.dart` ready to wire into `app/lib/app` and `go_router`.
