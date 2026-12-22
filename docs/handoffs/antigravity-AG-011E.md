# AG-011E / antigravity / 2026-12-22T23:25:00Z
Base SHA: 8aac226 (stacked on PR #50 `agent/antigravity-ag-011d`)
Branch / latest commit: agent/antigravity-ag-011e (pending commit)
Status: review

## Completed
1. **Dictionary tab top actions (`app/lib/features/dictionary/dictionary_screen.dart`)**:
   - Added **Practice** (`Key('dict_practice_button')`) and **Vocabulary quiz** (`Key('dict_vocab_quiz_button')`) buttons at the top of the Dictionary tab, keeping search results visible at 200% text scale on 360dp phones.
2. **Dictionary Practice flashcards (`app/lib/features/dictionary/dictionary_practice_screen.dart`)**:
   - Filters: **All**, **Saved**, **Needs review**, **With pictures**.
   - Shows bundled word picture (`ConceptMediaFrame`) when available, Italian word, and `AudioControlBar` with one-shot auto-play (`AG-011D`).
   - Reveal reveals EN & NE meaning, Italian definition, and Italian/English example; rating buttons (`Didn't know`, `Need to learn well`, `I understand this`, `I know this well`) record attempts into `LearningService` so FSRS updates due dates and mastery just like Review.
3. **20-question mixed Vocabulary quiz (`app/lib/features/dictionary/vocabulary_quiz_screen.dart`)**:
   - Pure builder `buildVocabularyQuizQuestions` mixes 20 questions across **pick the meaning**, **pick the word from audio** (auto-play), and **pick the picture** (4 picture cards when bundled pictures exist).
   - Shows final score (`Score: X/20 (Y%)`), missed words list, and saves each completed quiz to `ExamHistoryStore` (`kindVocabQuiz`, Part B) exposed via `vocabQuizHistoryProvider`.
   - Added localized strings across `app/l10n/app_{en,it,ne}.arb` and regenerated `app_localizations*.dart`.
4. **Tests**:
   - `app/test/features/ag011e_dictionary_practice_quiz_test.dart`: verifies 20-question mixed builder, Dictionary top buttons, Practice filters + auto-play + picture + reveal + FSRS recording, and full 20-question Vocabulary quiz saving to `ExamHistoryStore`.

## Tests run (exact commands + outcomes)
- `dart format --output=none --set-exit-if-changed ...` -> exit 0 (137 files, 0 changed)
- `(cd tools/content && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd packages/learning && dart analyze)` -> exit 0 (`No issues found!`)
- `(cd app && flutter analyze)` -> exit 0 (`No issues found!`, 1.6s)
- `(cd tools/content && dart run bin/build_pack.dart --check)` -> exit 0 (0 errors) + byte-identical `pack.json`
- `(cd tools/content && dart test)` -> exit 0 (`+38: All tests passed!`)
- `(cd packages/learning && dart test)` -> exit 0 (`+135: All tests passed!`)
- `(cd app && flutter test --timeout 60s --exclude-tags golden)` -> exit 0 (`+128: All tests passed!`)
- `(cd app && flutter test --timeout 60s --tags golden)` -> exit 0 (`+10: All tests passed!`)
- `(cd app && flutter build apk --debug)` -> exit 0 (`✓ Built build/app/outputs/flutter-apk/app-debug.apk`, 10.9s)

## Remaining work
- Part F of `docs/handoffs/AG-011-learning-upgrade.md` (Road-signs chapter in Learn, generated from `content/signs/signs.json` via content tool).
