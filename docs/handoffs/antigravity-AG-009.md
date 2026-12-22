# AG-009 / antigravity / 2026-12-22T12:00:00Z
Base SHA: fd60790 (origin/main)
Branch / latest commit: agent/antigravity-ag-009
Status: review

Completed:
- **Official Ministry A/B question bank bundled (`content/official/` + `app/assets/official/`)**:
  - Copied verified `/Users/me/project/patente-source/db/quiz.json` (7,020 official Vero/Falso questions, 715 quesiti, 25 chapters, original IDs preserved) into `content/official/quiz_ab.json` and `app/assets/official/quiz_ab.json`.
  - Copied all 407 official `.jpg` figures into `app/assets/official/figures/` and registered them in `app/pubspec.yaml`.
  - Authored `content/official/chapters.json` (and bundled `app/assets/official/chapters.json`) mapping all 25 exact Ministry chapters with clean Italian display titles, short English titles, draft Nepali titles (`review: "draft"`), canonical `order` (1–25), and `group` (`"signs"` for the 9 signs/signals chapters, `"rules"` for the 16 rules/vehicle/behaviour chapters).
  - Committed the brief `docs/handoffs/AG-009-exam-practice.md` as requested.
- **Pack builder & validation (`tools/content/lib/pack_builder.dart`, `tools/content/bin/build_pack.dart`, `tools/content/test/pack_builder_test.dart`)**:
  - Added `validateOfficialQuiz` / `validateOfficialQuizData` and `syncOfficialQuizAssets` into `build_pack.dart` so `build_pack --check` (and CI) validates:
    - every non-null `figure` exists in `app/assets/official/figures/<figure>.jpg`;
    - every `answer` is `0`, `1`, or `bool`;
    - exactly 25 chapters in both `chapters.json` and `quiz_ab.json`;
    - bundled `app/assets/official/{quiz_ab,chapters}.json` match `content/official/` byte-for-byte.
  - Added unit tests proving valid bank passes and invalid figure / invalid answer / wrong chapter count are rejected.
- **Data layer & Attribution (`app/lib/core/content/official_quiz_repository.dart`, `app/lib/app/providers.dart`, `app/lib/app/learner_progress_snapshot.dart`, `app/lib/features/settings/settings_screen.dart`, `docs/content/OFFICIAL_QUIZ.md`)**:
  - Added `OfficialQuizRepository` and `officialQuizRepositoryProvider` (lazy-loaded so Home startup stays fast), with stable `quiz_ab:<id>` card IDs stored in the existing Drift learner store (no new dependencies).
  - Added Settings > About (`settingsAboutSection` in `en`/`it`/`ne`) displaying the required CC BY 3.0 attribution: `"Domande e figure: Ministero delle Infrastrutture e dei Trasporti, licenza CC BY 3.0"`.
  - Added `docs/content/OFFICIAL_QUIZ.md`.
- **Tests (`app/test/core/content/official_quiz_repository_test.dart`)**:
  - Verifies all 7,020 questions, 25 chapters (9 signs + 16 rules), bundled figure asset loading, Drift persistence via `LearningService`, and Settings > About attribution.

Files owned/changed:
- `content/official/quiz_ab.json`
- `content/official/chapters.json`
- `app/assets/official/quiz_ab.json`
- `app/assets/official/chapters.json`
- `app/assets/official/figures/*.jpg` (407 figures)
- `app/pubspec.yaml`
- `tools/content/lib/pack_builder.dart`
- `tools/content/bin/build_pack.dart`
- `tools/content/test/pack_builder_test.dart`
- `app/lib/core/content/official_quiz_repository.dart`
- `app/lib/app/providers.dart`
- `app/lib/app/learner_progress_snapshot.dart`
- `app/lib/features/settings/settings_screen.dart`
- `app/l10n/app_{en,it,ne}.arb` + `app/lib/ui/l10n/*`
- `app/test/core/content/official_quiz_repository_test.dart`
- `app/test/features/onboarding_home_settings_test.dart`
- `docs/content/OFFICIAL_QUIZ.md`
- `docs/handoffs/AG-009-exam-practice.md`
- `docs/handoffs/antigravity-AG-009.md`

No new dependencies; no `INTERNET` permission in the main manifest.

Tests run (exact commands + outcomes):
- `dart format --output=none --set-exit-if-changed app/lib app/test packages/learning/lib packages/learning/test tools/content/lib tools/content/test`: PASSED (101 files, 0 changed)
- `flutter analyze`: PASSED (0 issues)
- `(cd tools/content && dart run bin/build_pack.dart --check)`: PASSED (`71 concepts, 9 lessons, 0 errors, 140 warnings`)
- `cmp /tmp/pack_ci.json app/assets/content/pack.json`: PASSED (byte-identical)
- `(cd tools/content && dart test)`: PASSED (+18)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)`: PASSED (+101)
- `(cd app && flutter test --timeout 60s --tags golden)`: PASSED (+6)
- `(cd packages/learning && dart test)`: PASSED (+135)
- `(cd app && flutter build apk --debug)`: PASSED (9.2s)

Remaining work:
- Proceed to AG-010 (Exam chapters list, chapter practice with figures & tappable word help, Needs practice integration, 30-question / 20-minute exam simulation) and CNT-012 (chaptered learning path + 6 new lessons).

Known limitations / decisions needing approval:
- Nepali chapter titles are marked `review: "draft"` pending human Nepali review.

Next agent instructions:
- Review and merge AG-009 PR; AG-010 will stack cleanly on top of `agent/antigravity-ag-009`.
