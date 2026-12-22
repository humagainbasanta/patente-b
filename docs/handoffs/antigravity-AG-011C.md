# AG-011C / antigravity / 2026-12-22T23:11:00Z
Base SHA: fdcc8ca (stacked on PR #47 `agent/antigravity-ag-011b`)
Branch / latest commit: agent/antigravity-ag-011c (pending commit)
Status: review

## Completed
1. **Optional `content/official/explanations.json` validation & syncing (`tools/content`)**:
   - Added `validateOfficialExplanationsData` and `validateOfficialExplanations` in `tools/content/lib/pack_builder.dart`, wired into `tools/content/bin/build_pack.dart`:
     - Missing file is valid (0 errors, 0 warnings).
     - When present, validates every key exists in `quiz_ab.json`, every entry has non-empty `why_it`, `why_en`, `why_ne`, and (when checking bundled copies) verifies byte-identity with `app/assets/official/explanations.json`.
   - Updated `syncOfficialQuizAssets` to copy `content/official/explanations.json` → `app/assets/official/explanations.json` whenever present, and updated `app/pubspec.yaml` to declare `assets/official/` so dropping `explanations.json` in requires no further `pubspec.yaml` edit.
2. **Optional explanations repository & sign-to-question lookup**:
   - Added `OfficialExplanationsRepository` (`app/lib/core/content/official_explanations_repository.dart`) + `officialExplanationsRepositoryProvider` (`app/lib/app/providers.dart`) which gracefully returns empty when `assets/official/explanations.json` is absent.
   - Added O(1) `SignsRepository.signForQuizId(int quizId)` in `app/lib/core/content/signs_repository.dart`.
3. **Chapter practice feedback UI (`app/lib/features/exam/official_explanation_card.dart` & `exam_screen.dart`)**:
   - After Vero/Falso in chapter practice, shows `OfficialExplanationSection`:
     - When an explanation exists: displays "Why?" card (`Key('exam_explanation_card')`) with the learner's support language (`why_en` / `why_ne`) and Italian (`why_it`).
     - When absent: shows the correct/incorrect verdict and right answer only, with no error.
     - When the question has a figure matching a bundled sign (`sign.quizIds`), displays an **"About this sign"** button (`Key('exam_about_sign_button')`) linking straight to `SignDetailScreen`.
   - Exam simulation remains unchanged (no feedback until the end).
   - Added `examWhyHeading` and `examAboutThisSign` in `app/l10n/app_{en,it,ne}.arb` and regenerated `app_localizations*.dart`.
4. **Tests**:
   - `tools/content/test/pack_builder_test.dart`: tests missing optional file, valid explanations, unknown ID rejection, and empty string rejection.
   - `app/test/features/ag011c_explanations_test.dart`: tests graceful load when absent, explanation display when present, "About this sign" navigation to `SignDetailScreen`, and clean fallback when an entry is missing.

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed ...` -> exit 0 (133 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 3.8s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (0 errors) + byte-identical `pack.json`
- `(cd tools/content && dart test)` -> exit 0 (`+38: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+122: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 9.9s)

## Remaining work
- Parts D–F of `docs/handoffs/AG-011-learning-upgrade.md` (proceeding to AG-011D next).
