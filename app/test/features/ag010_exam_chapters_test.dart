import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/features/exam/exam_screen.dart';
import 'package:patente_italiano/features/exam/exam_word_helper.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

/// Builds a compact 30-question official quiz fixture spanning chapters with
/// predictable answers (all `true`) so pass/fail boundaries (3 vs 4 errors)
/// and timer expiry are tested deterministically.
OfficialQuizRepository _buildDeterministic30Fixture(
  OfficialQuizRepository realRepo,
) {
  final sampleFigure = realRepo.questions
      .firstWhere((q) => q.figure != null)
      .figure!;
  final chaptersJson = jsonEncode({
    'license': 'CC BY 3.0',
    'attribution': OfficialQuizRepository.attribution,
    'chapters': [
      {
        'id': 'ch_s1',
        'order': 1,
        'group': 'signs',
        'source_name': 'Segnali di pericolo',
        'title_it': 'Segnali di pericolo',
        'title_en': 'Warning signs',
        'title_ne': 'खतराका सङ्केतहरू',
        'review': 'draft',
      },
      {
        'id': 'ch_r1',
        'order': 2,
        'group': 'rules',
        'source_name': 'Norme sulla strada',
        'title_it': 'Norme sulla strada',
        'title_en': 'Road rules',
        'title_ne': 'सडक नियम',
        'review': 'draft',
      },
    ],
  });
  final questions = [
    for (var i = 1; i <= 30; i++)
      {
        'id': 9000 + i,
        'quesito_id': 100 + i,
        'chapter': i <= 15 ? 'Segnali di pericolo' : 'Norme sulla strada',
        'text': i == 1
            ? 'Il conducente deve fermarsi al semaforo rosso sulla carreggiata.'
            : 'Domanda di prova numero $i sulla strada con il conducente.',
        'answer': true,
        'figure': i == 1 ? sampleFigure : null,
        'page': 1,
      },
  ];
  return OfficialQuizRepository.fromJsonStrings(
    quizJson: jsonEncode({'questions': questions}),
    chaptersJson: chaptersJson,
  );
}

void main() {
  late ContentRepository content;
  late OfficialQuizRepository realOfficial;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    realOfficial = await OfficialQuizRepository.load();
  });

  test('AG-010 soft readiness gating prefers questions with studied vocabulary while keeping unstudied later', () {
    final qStudied = const OfficialQuizQuestion(
      id: 2,
      quesitoId: 2,
      chapterId: 'ch_1',
      chapterSourceName: 'Test',
      text: 'Il conducente deve fermarsi al semaforo sulla strada.',
      answer: true,
    );
    final qUnstudied = const OfficialQuizQuestion(
      id: 1,
      quesitoId: 1,
      chapterId: 'ch_1',
      chapterSourceName: 'Test',
      text: 'Una frase senza parole studiate.',
      answer: false,
    );

    final ranked = ExamWordHelper.rankQuestionsByReadiness(
      questions: [qUnstudied, qStudied],
      vocabulary: content.concepts,
      studiedConceptIds: {'voc_conducente', 'voc_strada', 'voc_semaforo'},
    );
    expect(ranked, hasLength(2));
    expect(ranked.first.id, qStudied.id);
    expect(ranked.last.id, qUnstudied.id);
  });

  testWidgets(
    'AG-010 Chapters list groups 9 signs and 16 rules chapters with question counts and progress',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => realOfficial,
            ),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exam'));
      await tester.pumpAndSettle();

      expect(find.text('Traffic signs & signals · 9 chapters'), findsOneWidget);
      expect(
        find.byKey(const Key('exam_chapter_ch_01_pericolo')),
        findsOneWidget,
      );
      expect(find.text('658 questions · 0% correct'), findsOneWidget);

      final rulesHeading = find.byKey(const Key('exam_rules_group_heading'));
      await tester.scrollUntilVisible(
        rulesHeading,
        300,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.text('Rules, vehicles & safety · 16 chapters'),
        findsOneWidget,
      );

      final lastChapter = find.byKey(const Key('exam_chapter_ch_25_meccanica'));
      await tester.scrollUntilVisible(
        lastChapter,
        400,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(lastChapter, findsOneWidget);
    },
  );

  testWidgets(
    'AG-010 Chapter practice zooms figures, shows tappable word help, and routes wrong answers into Needs practice',
    (tester) async {
      final fixture = _buildDeterministic30Fixture(realOfficial);
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith((ref) async => fixture),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Exam'));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_chapter_ch_s1')));
      await tester.pumpAndSettle();

      // Question 1 has an official figure; tap to zoom dialog works.
      expect(find.byKey(const Key('exam_figure_tap_target')), findsOneWidget);
      await tester.tap(find.byKey(const Key('exam_figure_tap_target')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exam_figure_zoom_dialog')), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      // Answer Falso (wrong, since fixture answer is true).
      await tester.tap(find.byKey(const Key('exam_practice_falso_button')));
      await tester.pumpAndSettle();

      expect(find.text('Not quite'), findsOneWidget);
      expect(find.text('Correct answer: Vero'), findsOneWidget);
      expect(find.byKey(const Key('exam_word_help_row')), findsOneWidget);

      // Tap a known word chip to verify EN/NE meaning bottom sheet.
      final conducenteChip = find.byKey(
        const Key('word_help_chip_voc_conducente'),
      );
      await tester.ensureVisible(conducenteChip);
      await tester.tap(conducenteChip);
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('word_help_sheet_voc_conducente')),
        findsOneWidget,
      );
      expect(find.text('driver'), findsOneWidget);
      expect(find.text('चालक'), findsOneWidget);
      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();

      // Return to chapters, then check Review Hub -> Needs practice!
      await tester.tap(find.byKey(const Key('exam_practice_back_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('review_needs_practice_card')),
        findsOneWidget,
      );
      expect(find.text('1 card needs extra practice'), findsOneWidget);
      expect(find.text('Quiz #9001'), findsOneWidget);

      // Launch Needs practice session and answer the official quiz question correctly.
      await tester.tap(find.byKey(const Key('review_start_struggling_button')));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Il conducente deve fermarsi al semaforo rosso sulla carreggiata.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('lesson_tf_true')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lesson_check_button')));
      await tester.pumpAndSettle();
      expect(find.text('Correct'), findsOneWidget);
    },
  );

  testWidgets(
    'AG-010 Exam tab and chapter practice render cleanly at 200% text scale on 360x800 phone',
    (tester) async {
      final fixture = _buildDeterministic30Fixture(realOfficial);
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith((ref) async => fixture),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: Scaffold(body: ExamScreen(random: Random(7))),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Open Chapter 1 practice at 200% text scale and answer Falso to inspect feedback + Word help.
      final chapterCard = find.byKey(const Key('exam_chapter_ch_s1'));
      await tester.scrollUntilVisible(
        chapterCard,
        200,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(chapterCard);
      await tester.pumpAndSettle();
      await tester.tap(chapterCard);
      await tester.pumpAndSettle();

      final falsoBtn = find.byKey(const Key('exam_practice_falso_button'));
      await tester.ensureVisible(falsoBtn);
      await tester.pumpAndSettle();
      await tester.tap(falsoBtn);
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('exam_word_help_row')), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'AG-010 Exam simulation passes with 3 errors, fails with 4 errors, and auto-submits when 20-minute timer expires',
    (tester) async {
      final fixture = _buildDeterministic30Fixture(realOfficial);

      Future<void> runMockWithErrors(int errorCount) async {
        final store = InMemoryLearnerStore();
        final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
        final settingsStore = InMemoryAppSettingsStore(
          const AppSettings(onboardingCompleted: true),
        );

        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              learnerStoreProvider.overrideWithValue(store),
              clockProvider.overrideWithValue(clock),
              contentRepositoryProvider.overrideWith((ref) async => content),
              officialQuizRepositoryProvider.overrideWith(
                (ref) async => fixture,
              ),
              appSettingsStoreProvider.overrideWithValue(settingsStore),
              uiSpeechControllerProvider.overrideWithValue(
                FakeUiSpeechController(),
              ),
            ],
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: Scaffold(body: ExamScreen(random: Random(7))),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('exam_start_simulation_button')));
        await tester.pumpAndSettle();
        expect(find.text('20:00'), findsOneWidget);

        for (var i = 0; i < 30; i++) {
          final pickFalse = i < errorCount;
          await tester.tap(
            find.byKey(
              Key(pickFalse ? 'exam_falso_button' : 'exam_vero_button'),
            ),
          );
          await tester.pumpAndSettle();
          await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.byKey(const Key('exam_confirm_submit_button')));
        await tester.pumpAndSettle();

        if (errorCount <= 3) {
          expect(find.text('Passed'), findsOneWidget);
        } else {
          expect(find.text('Not passed'), findsOneWidget);
        }
        expect(find.text('Mistakes ($errorCount)'), findsOneWidget);
        expect((await settingsStore.load()).examHistory, hasLength(1));
        expect(
          (await settingsStore.load()).examHistory.first['passed'],
          errorCount <= 3,
        );
      }

      // 3 errors -> PASS
      await runMockWithErrors(3);
      // 4 errors -> FAIL
      await runMockWithErrors(4);

      // Timer expiry auto-submits after 20 minutes.
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith((ref) async => fixture),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: Scaffold(body: ExamScreen(random: Random(7))),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_start_simulation_button')));
      await tester.pumpAndSettle();

      clock.advance(const Duration(minutes: 20, seconds: 1));
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.text('Not passed'), findsOneWidget);
      expect(find.text('Mistakes (30)'), findsOneWidget);
    },
  );
}
