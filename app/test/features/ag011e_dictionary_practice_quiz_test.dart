import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/db/exam_history_store.dart';
import 'package:patente_italiano/features/dictionary/dictionary_screen.dart';
import 'package:patente_italiano/features/dictionary/vocabulary_quiz_screen.dart';
import 'package:patente_italiano/features/review/practice_hub_card.dart';
import 'package:patente_italiano/features/review/word_practice_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('AG-011E buildVocabularyQuizQuestions produces 20 mixed questions across meaning, audio, and picture types', () {
    final questions = buildVocabularyQuizQuestions(
      content,
      count: 20,
      random: Random(42),
    );
    expect(questions, hasLength(20));
    final kinds = questions.map((q) => q.kind).toSet();
    expect(
      kinds,
      containsAll({
        VocabQuizQuestionKind.pickMeaning,
        VocabQuizQuestionKind.pickWordFromAudio,
        VocabQuizQuestionKind.pickPicture,
      }),
    );
    for (final q in questions) {
      expect(q.options, hasLength(4));
      expect(q.options.any((o) => o.id == q.target.id), isTrue);
      if (q.kind == VocabQuizQuestionKind.pickPicture) {
        expect(q.options.every((o) => o.imageId != null), isTrue);
      }
    }
  });

  testWidgets(
    'Dictionary keeps only search, filters and the vocabulary quiz; Review '
    'practice shows the meaning directly, auto-plays and feeds FSRS',
    (tester) async {
      final store = InMemoryLearnerStore();
      final speech = FakeUiSpeechController();
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(
          onboardingCompleted: true,
          bookmarkedConceptIds: {'voc_veicolo'},
        ),
      );
      Widget app(Widget home) => ProviderScope(
        key: UniqueKey(),
        overrides: [
          learnerStoreProvider.overrideWithValue(store),
          contentRepositoryProvider.overrideWith((ref) async => content),
          appSettingsStoreProvider.overrideWithValue(settingsStore),
          uiSpeechControllerProvider.overrideWithValue(speech),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: Scaffold(body: home),
        ),
      );

      await tester.pumpWidget(app(const DictionaryScreen()));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dict_practice_button')), findsNothing);
      expect(find.byKey(const Key('dict_vocab_quiz_button')), findsOneWidget);
      expect(find.byKey(const Key('dict_clear_filters')), findsNothing);

      // Word-type + list filters combine; Clear filters resets both.
      await tester.tap(find.byKey(const Key('dict_type_noun')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('dict_filter_saved')));
      await tester.pumpAndSettle();
      expect(find.text('1 words'), findsOneWidget);
      expect(find.byKey(const Key('dict_clear_filters')), findsOneWidget);
      await tester.tap(find.byKey(const Key('dict_clear_filters')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dict_clear_filters')), findsNothing);

      // Review hub lists the Saved words source with its count.
      await tester.pumpWidget(
        app(const SingleChildScrollView(child: PracticeHubCard())),
      );
      await tester.pumpAndSettle();
      final saved = find.byKey(const Key('practice_source_saved'));
      expect(
        find.descendant(of: saved, matching: find.text('1')),
        findsOneWidget,
      );

      await tester.pumpWidget(
        app(const WordPracticeScreen(source: WordPracticeSource.saved)),
      );
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('word_practice_card_voc_veicolo')),
        findsOneWidget,
      );
      // Meaning is shown straight away (no reveal button) and the word is
      // read aloud automatically.
      expect(find.byKey(const Key('word_practice_meaning')), findsOneWidget);
      expect(find.text('vehicle'), findsOneWidget);
      expect(speech.spokenHistory.any((h) => h.text == 'il veicolo'), isTrue);

      final known = find.byKey(const Key('word_practice_known'));
      await tester.ensureVisible(known);
      await tester.tap(known);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('word_practice_done')), findsOneWidget);
      final cardId = CardKey(
        conceptId: 'voc_veicolo',
        skill: Skill.meaningRecall,
        direction: Direction.itToSupport,
      ).id;
      expect(await store.eventsForCard(cardId), hasLength(1));
    },
  );

  testWidgets(
    'AG-011E Vocabulary quiz runs 20 mixed questions and saves score to history (Part B)',
    (tester) async {
      final historyStore = InMemoryExamHistoryStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 15));
      final speech = FakeUiSpeechController();
      final questions = buildVocabularyQuizQuestions(
        content,
        count: 20,
        random: Random(7),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            examHistoryStoreProvider.overrideWithValue(historyStore),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: VocabularyQuizScreen(questionCount: 20, random: Random(7)),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (var i = 0; i < questions.length; i++) {
        final q = questions[i];
        // Answer first 18 correctly, last 2 wrongly -> 18/20 (90%, passed!).
        final chosen = i < 18
            ? q.target
            : q.options.firstWhere((o) => o.id != q.target.id);
        final optFinder = find.byKey(Key('vocab_quiz_opt_${chosen.id}'));
        await tester.ensureVisible(optFinder);
        await tester.pumpAndSettle();
        await tester.tap(optFinder);
        await tester.pumpAndSettle();

        clock.advance(const Duration(seconds: 5));
        await tester.tap(find.byKey(const Key('vocab_quiz_next_button')));
        await tester.pumpAndSettle();
      }

      expect(find.byKey(const Key('vocab_quiz_summary')), findsOneWidget);
      expect(find.text('Score: 18/20 (90%)'), findsOneWidget);
      expect(find.text('Saved to quiz history.'), findsOneWidget);

      final saved = await historyStore.listSimulations(
        kind: ExamSimulationRecord.kindVocabQuiz,
      );
      expect(saved, hasLength(1));
      expect(saved.single.correct, 18);
      expect(saved.single.wrong, 2);
      expect(saved.single.totalQuestions, 20);
      expect(saved.single.passed, isTrue);
    },
  );
}
