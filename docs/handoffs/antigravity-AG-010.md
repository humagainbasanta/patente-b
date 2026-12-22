# AG-010 / antigravity / 2026-12-22T14:58:00Z
Base SHA: 4b94ee54c60fc34c7963721652a7d9a033f27fcf
Branch / latest commit: agent/antigravity-ag-010
Status: review

Completed:
- Replaced the placeholder Exam screen with the full AG-010 official Ministry Patente A/B Exam tab (`app/lib/features/exam/exam_screen.dart`):
  - **Ministry chapters list**: all 25 official chapters grouped into **Traffic signs & signals (9 chapters)** and **Rules, vehicles & safety (16 chapters)**, each displaying Italian title, localized English/Nepali subtitle, question count, `%` correct, and coverage progress bar.
  - **Chapter practice**: displays bundled Ministry figures (`OfficialFigureView`, tap-to-zoom `InteractiveViewer` dialog), soft readiness ordering (`ExamWordHelper.rankQuestionsByReadiness` preferring questions containing studied vocabulary while keeping unstudied items accessible later), Italian TTS playback, Vero/Falso buttons, non-colour-only verdict banner (`SemanticFeedbackBanner`), and tappable **Word help** chips (`WordHelpRow`) opening a scrollable modal sheet with English meaning, Nepali meaning, Italian definition, example sentence, and audio.
  - **Wrong-answer routing into Needs practice**: chapter practice answers record through `LearningService` under `quiz_ab:<id>`; `LearnerProgressQueries` merges official quiz struggles (`StruggleRule(minMistakes: 1, recoveryStreak: 2)`) into `strugglingCards`, Review Hub lists struggling official questions (`Quiz #<id>`), and `LessonPlayerScreen` plays struggling official Vero/Falso questions with their official figures and Word help.
  - **Exam simulation**: 30 random official questions spread across chapters (`ExamWordHelper.buildSimulationQuestions`), 20-minute countdown timer (`ExamPolicy` + `ExamTimer`, auto-submits on expiry), question overview grid with flagging, pass with `<= 3` errors / fail with `>= 4` errors, mistakes review list with official figures and Word help, and persisted `examHistory` shown on the Exam hub.
- Added localized strings for all new Exam UI elements in `app/l10n/app_{en,it,ne}.arb` and regenerated `app/lib/ui/l10n/`.
- Added unit and widget tests in `app/test/features/ag010_exam_chapters_test.dart` and updated `app/test/features/dictionary_progress_exam_test.dart` (covering soft readiness gating, 9+16 chapter grouping, figure zoom, Word help sheet, Needs practice routing & session playback, 3-error pass / 4-error fail / 20-minute timer expiry, and 200% text scale at 360x800dp).
- Verified no new dependencies and no `INTERNET` permission added.

Files owned/changed:
- app/l10n/app_en.arb
- app/l10n/app_it.arb
- app/l10n/app_ne.arb
- app/lib/ui/l10n/app_localizations*.dart (generated)
- app/lib/app/learner_progress_snapshot.dart
- app/lib/features/exam/exam_screen.dart
- app/lib/features/exam/exam_word_helper.dart
- app/lib/features/exam/official_figure_view.dart
- app/lib/features/exam/word_help_row.dart
- app/lib/features/lesson/lesson_player_screen.dart
- app/lib/features/review/review_screen.dart
- app/test/features/ag010_exam_chapters_test.dart
- app/test/features/dictionary_progress_exam_test.dart
- docs/handoffs/antigravity-AG-010.md

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test` -> exit 0 (105 files, 0 changed)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.3s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (`71 concepts, 9 lessons, 0 errors, 140 warnings`)
- `(cd tools/content && dart run bin/build_pack.dart --out /tmp/pack_ci.json && cmp /tmp/pack_ci.json ../../app/assets/content/pack.json)` -> exit 0 (byte-identical)
- `(cd tools/content && dart test)` -> exit 0 (`+18: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+106: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+6: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`Built build/app/outputs/flutter-apk/app-debug.apk`, 10.5s)

Remaining work:
- Next task: CNT-012 (group Home learning path into Ministry chapters/units + author 6 new lessons from `docs/content/frequency/*.tsv`).

Known limitations / decisions needing approval:
- Official quiz mistakes enter Needs practice after 1 miss and clear after 2 consecutive correct answers (`StruggleRule(minMistakes: 1, recoveryStreak: 2)`), while vocabulary cards retain the default rule (`minMistakes: 2`).
- Exam simulation history is persisted in `AppSettings.examHistory` (JSON list); full attempt events are also stored in Drift via `LearningService`.

Next agent instructions:
- Review and merge AG-010 PR.
