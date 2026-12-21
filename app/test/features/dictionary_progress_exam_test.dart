import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  testWidgets(
    'Dictionary searches, plays audio, bookmarks, and opens concept detail',
    (tester) async {
      final store = InMemoryLearnerStore();
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );
      final speech = FakeUiSpeechController();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Dictionary'));
      await tester.pumpAndSettle();

      expect(find.text('la strada'), findsOneWidget);
      await tester.tap(find.byKey(const Key('dict_audio_voc_strada')));
      await tester.pump();
      expect(speech.spokenHistory.last.text, 'la strada');

      await tester.tap(find.byKey(const Key('dict_bookmark_voc_strada')));
      await tester.pumpAndSettle();
      expect(
        (await settingsStore.load()).bookmarkedConceptIds,
        contains('voc_strada'),
      );

      // Filter by Saved
      await tester.tap(find.byKey(const Key('dict_filter_saved')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dict_item_voc_strada')), findsOneWidget);
      expect(find.byKey(const Key('dict_item_voc_corsia')), findsNothing);

      // Search in Italian
      await tester.tap(find.byKey(const Key('dict_filter_all')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('dictionary_search_input')),
        'incrocio',
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('dict_item_voc_incrocio')), findsOneWidget);

      // Open detail
      await tester.tap(find.byKey(const Key('dict_item_voc_incrocio')));
      await tester.pumpAndSettle();
      final detailScroll = find.byType(Scrollable).last;
      await tester.scrollUntilVisible(
        find.textContaining('gli incroci'),
        200,
        scrollable: detailScroll,
      );
      expect(find.textContaining('gli incroci'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Vedo un incrocio.'),
        200,
        scrollable: detailScroll,
      );
      expect(find.text('Vedo un incrocio.'), findsOneWidget);
    },
  );

  testWidgets('Progress shows mastery distribution and readiness disclaimer', (
    tester,
  ) async {
    final store = InMemoryLearnerStore();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerStoreProvider.overrideWithValue(store),
          contentRepositoryProvider.overrideWith((ref) async => content),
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

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('Word mastery breakdown'), findsOneWidget);
    final progressScroll = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
      find.text('Exam readiness estimate'),
      200,
      scrollable: progressScroll,
    );
    expect(find.text('Exam readiness estimate'), findsOneWidget);
    expect(find.textContaining('not a guarantee'), findsOneWidget);
  });

  testWidgets(
    'Exam UI shell shows draft practice banner, runs Vero/Falso with timer, and displays post-submit review',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 21, 14));
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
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

      expect(
        find.textContaining('does not yet include the 30-question official'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('exam_start_preview_button')));
      await tester.pumpAndSettle();

      // Timer visible, Italian statement shown, answer all 3 preview questions
      expect(find.byKey(const Key('exam_timer_text')), findsOneWidget);

      // Q1: Il semaforo regola il traffico. -> Vero
      await tester.tap(find.byKey(const Key('exam_vero_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
      await tester.pumpAndSettle();

      // Q2: La corsia è tutta la strada. -> Falso
      await tester.tap(find.byKey(const Key('exam_falso_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
      await tester.pumpAndSettle();

      // Q3: Il pedone cammina sul marciapiede. -> Vero
      await tester.tap(find.byKey(const Key('exam_vero_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_confirm_submit_button')));
      await tester.pumpAndSettle();

      expect(find.text('Passed'), findsOneWidget);
      expect(find.text('Post-submit review'), findsOneWidget);
      expect((await settingsStore.load()).examHistory, hasLength(1));
    },
  );

  testWidgets(
    'Dictionary, Progress, and Exam render cleanly at 200% scale (360x800)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final store = InMemoryLearnerStore();
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 800),
            textScaler: TextScaler.linear(2.0),
          ),
          child: ProviderScope(
            overrides: [
              learnerStoreProvider.overrideWithValue(store),
              contentRepositoryProvider.overrideWith((ref) async => content),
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
        ),
      );
      await tester.pumpAndSettle();

      for (final tab in const ['Dictionary', 'Exam', 'Progress']) {
        await tester.ensureVisible(find.text(tab));
        await tester.tap(find.text(tab));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: 'overflow on $tab');
      }
    },
  );
}
