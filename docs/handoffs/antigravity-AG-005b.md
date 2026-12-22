# AG-005b / antigravity / 2026-12-22T00:22:00Z
Base SHA: 3e6268d (origin/main — includes PR #23 COD-006 LearnerProgressTransfer and PR #24 AG-006)
Branch / latest commit: agent/antigravity-ag-005b
Status: review

Completed:
- **Provider wiring (`app/lib/app/providers.dart`)**:
  - Added `ProgressTransferService` interface (`exportToUserFile()`, `importFromUserFile()`) and `learnerProgressTransferProvider`, backed in production by `LearnerProgressTransfer(ref.watch(learnerDatabaseProvider))` without touching `app/lib/core` or `app/android`.
- **Settings Export & Import actions (`app/lib/features/settings/settings_screen.dart`)**:
  - Replaced the placeholder copy-JSON dialog with two real file-transfer actions under Data & privacy: **"Export progress"** (`Key('settings_export_button')`) and **"Import progress"** (`Key('settings_import_button')`), alongside the existing privacy warning and **"Reset progress"**.
  - **Export**: calls `learnerProgressTransferProvider.exportToUserFile()`; shows `"Progress exported."` on `true`, stays completely silent on picker cancellation (`false`), and shows a readable error SnackBar on platform/IO exceptions.
  - **Import**: shows a confirmation dialog first (`"Import progress?"` / `"This replaces your current progress on this device with the selected backup file."`) before invoking `importFromUserFile()`; stays completely silent if cancelled in the dialog or document picker (`false`); shows readable error SnackBars for invalid backup files (`FormatException` / `ArgumentError` / `TypeError`) or IO/platform errors; on `true`, bumps `progressRevisionProvider` so Home, Review, Progress, Dictionary, and the AppShell due badge immediately refresh, then shows `"Progress imported."`.
  - Disables export/import/reset buttons while a transfer is in flight and replaces any previous SnackBar immediately (`hideCurrentSnackBar`).
- **Localization (`app/l10n/app_{en,it,ne}.arb` + regenerated `app/lib/ui/l10n/`)**:
  - Updated `settingsExportButton` to `"Export progress"` / `"Esporta progressi"` / `"प्रगति निर्यात गर्नुहोस्"` and added `settingsExportSuccess`, `settingsExportError`, `settingsImportButton`, `settingsImportTitle`, `settingsImportBody`, `settingsImportConfirm`, `settingsImportSuccess`, `settingsImportInvalidFile`, and `settingsImportError` in `en`, `it`, and `ne`.
- **Widget tests (`app/test/features/ag005b_progress_transfer_test.dart`, updated `app/test/features/onboarding_home_settings_test.dart`)**:
  - Uses a fake `ProgressTransferService` (zero platform channels) to verify `en`/`it`/`ne` strings, export success/silent cancel/error, import confirmation cancel/silent picker cancel/invalid file error/IO error, and post-import refresh of Home (`2 cards due for review`, `Resume lesson`, `Step 12 of 32`) and Review tab due counts.

Files owned/changed:
- `app/l10n/app_en.arb`
- `app/l10n/app_it.arb`
- `app/l10n/app_ne.arb`
- `app/lib/ui/l10n/app_localizations.dart`
- `app/lib/ui/l10n/app_localizations_en.dart`
- `app/lib/ui/l10n/app_localizations_it.dart`
- `app/lib/ui/l10n/app_localizations_ne.dart`
- `app/lib/app/providers.dart`
- `app/lib/features/settings/settings_screen.dart`
- `app/test/features/onboarding_home_settings_test.dart`
- `app/test/features/ag005b_progress_transfer_test.dart`
- `docs/handoffs/antigravity-AG-005b.md`

No edits to `app/lib/core`, `app/android`, `app/assets`, or `.github/workflows/ci.yml`. `LearnerProgressTransfer` required no changes. No new dependencies and no `INTERNET` permission in the main manifest.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test`: PASSED (84 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+86, all tests passed)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6, all tests passed)
- `(cd packages/learning && dart test)`: PASSED (+123, all tests passed)
- `(cd tools/content && dart test)`: PASSED (+16, all tests passed)
- `(cd app && flutter build apk --debug)`: PASSED (`app-debug.apk` built in 6.7s)

Remaining work:
- Waiting for `CNT-004` (original practice true/false bank) before starting `AG-007`.

Known limitations / decisions needing approval:
- `LearnerProgressTransfer` exports and imports Drift learner tables (`learner_cards`, `learner_events`, `learner_sessions`), leaving app preferences (`FileAppSettingsStore`) untouched.

Next agent instructions:
- Review and merge AG-005b PR (`agent/antigravity-ag-005b` -> `main`).
