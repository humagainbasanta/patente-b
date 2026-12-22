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
import 'package:patente_italiano/features/exam/exam_simulation_screen.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

OfficialQuizRepository _build30Fixture() {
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
        'id': 9100 + i,
        'quesito_id': 200 + i,
        'chapter': i <= 15 ? 'Segnali di pericolo' : 'Norme sulla strada',
        'text': 'Domanda di simulazione numero $i sulla strada.',
        'answer': true,
        'figure': null,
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
  late OfficialQuizRepository fixture;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    fixture = _build30Fixture();
  });

  testWidgets(
    'AG-011A End exam button, back button, and system back confirm before scoring early with unanswered count',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith((ref) async => fixture),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Navigate to Exam tab and start 30-question simulation.
      await tester.tap(find.text('Exam'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_start_simulation_button')));
      await tester.pumpAndSettle();

      expect(find.byType(ExamSimulationScreen), findsOneWidget);
      expect(find.byKey(const Key('exam_end_button')), findsOneWidget);
      expect(find.text('End exam'), findsOneWidget);
      expect(find.byKey(const Key('exam_sim_back_button')), findsOneWidget);

      // Answer 5 questions: 4 correct (Vero), 1 wrong (Falso); leave 25 unanswered.
      for (var i = 0; i < 5; i++) {
        await tester.tap(
          find.byKey(Key(i == 0 ? 'exam_falso_button' : 'exam_vero_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
        await tester.pumpAndSettle();
      }
      expect(find.text('Question 6 of 30'), findsOneWidget);

      // 1. Tapping End exam in the AppBar opens confirm dialog; Continue exam keeps running.
      await tester.tap(find.byKey(const Key('exam_end_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exam_end_confirm_dialog')), findsOneWidget);
      expect(find.text('End the exam?'), findsOneWidget);
      expect(
        find.textContaining('Your answers so far will be scored.'),
        findsOneWidget,
      );
      expect(find.text('Continue exam'), findsOneWidget);
      expect(find.text('End and see result'), findsOneWidget);

      await tester.tap(find.byKey(const Key('exam_continue_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ExamSimulationScreen), findsOneWidget);
      expect(find.text('Question 6 of 30'), findsOneWidget);

      // 2. Tapping the AppBar back button asks before ending (never exits silently).
      await tester.tap(find.byKey(const Key('exam_sim_back_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('exam_end_confirm_dialog')), findsOneWidget);
      await tester.tap(find.byKey(const Key('exam_continue_button')));
      await tester.pumpAndSettle();
      expect(find.byType(ExamSimulationScreen), findsOneWidget);
      expect(find.text('Question 6 of 30'), findsOneWidget);

      // 3. System back gesture also asks before ending and never exits silently.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExamSimulationScreen), findsOneWidget);
      expect(find.byKey(const Key('exam_end_confirm_dialog')), findsOneWidget);

      // Confirm ending early -> scores 4 correct, 1 wrong, 25 unanswered (26 errors).
      await tester.tap(find.byKey(const Key('exam_confirm_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Not passed'), findsOneWidget);
      expect(find.text('Correct: 4/30'), findsOneWidget);
      expect(find.text('1 wrong'), findsOneWidget);
      expect(
        find.byKey(const Key('exam_result_unanswered_text')),
        findsOneWidget,
      );
      expect(find.text('25 unanswered (counted as wrong)'), findsOneWidget);
      expect(find.text('Mistakes (26)'), findsOneWidget);

      // Saved to history with exact unanswered count.
      final history = (await settingsStore.load()).examHistory;
      expect(history, hasLength(1));
      expect(history.first['correct'], 4);
      expect(history.first['wrong'], 1);
      expect(history.first['unanswered'], 25);
      expect(history.first['errors'], 26);
      expect(history.first['passed'], isFalse);

      // System back on the result screen pops cleanly back to the Exam hub.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byType(ExamSimulationScreen), findsNothing);
      expect(find.byKey(const Key('exam_chapters_list')), findsOneWidget);
    },
  );

  testWidgets(
    'AG-011A Running simulation, end dialog, and result screen render cleanly at 200% text scale on 360x800 phone',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final locale in [const Locale('en'), const Locale('ne')]) {
        await tester.pumpWidget(
          ProviderScope(
            key: UniqueKey(),
            overrides: [
              learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
              clockProvider.overrideWithValue(
                FakeClock(DateTime.utc(2026, 12, 22, 12)),
              ),
              contentRepositoryProvider.overrideWith((ref) async => content),
              officialQuizRepositoryProvider.overrideWith(
                (ref) async => fixture,
              ),
              appSettingsStoreProvider.overrideWithValue(
                InMemoryAppSettingsStore(
                  AppSettings(
                    onboardingCompleted: true,
                    supportLocaleCode: locale.languageCode,
                  ),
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
                locale: locale,
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.light(locale: locale),
                home: Scaffold(body: ExamScreen(random: Random(11))),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final startBtn = find.byKey(const Key('exam_start_simulation_button'));
        await tester.ensureVisible(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();
        expect(find.byType(ExamSimulationScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('exam_end_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final confirmBtn = find.byKey(const Key('exam_confirm_submit_button'));
        await tester.ensureVisible(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('exam_result_unanswered_text')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
