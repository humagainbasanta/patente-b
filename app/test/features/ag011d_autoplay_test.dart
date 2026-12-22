import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/features/lesson/lesson_player_screen.dart';
import 'package:patente_italiano/features/settings/settings_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  testWidgets(
    'AG-011D Discover cards auto-play once automatically, show Listen again, and do not replay on rebuilds or returning to same card',
    (tester) async {
      final speech = FakeUiSpeechController();
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );
      final themeNotifier = ValueNotifier<ThemeData>(AppTheme.light());
      addTearDown(themeNotifier.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: ValueListenableBuilder<ThemeData>(
            valueListenable: themeNotifier,
            builder: (_, theme, _) => MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: theme,
              home: const LessonPlayerScreen(lessonId: 'les_road_01'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1 (discover: la strada) auto-played once automatically!
      expect(speech.spokenHistory, hasLength(1));
      expect(speech.spokenHistory.single.text, 'la strada');

      // Stop playback -> button now reads "Listen again".
      await tester.ensureVisible(find.text('Stop'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Stop'));
      await tester.pumpAndSettle();
      expect(find.text('Listen again'), findsOneWidget);

      // Rebuilding the tree must NOT trigger auto-play again!
      themeNotifier.value = AppTheme.dark();
      await tester.pumpAndSettle();
      expect(speech.spokenHistory, hasLength(1));
    },
  );

  testWidgets(
    'AG-011D AudioControlBar does not auto-play again when returning to a previously played key in shared playedKeys',
    (tester) async {
      final speech = FakeUiSpeechController();
      final playedKeys = <String>{};
      final wordNotifier = ValueNotifier<String>('la strada');
      addTearDown(wordNotifier.dispose);

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: AppTheme.light(),
          home: Scaffold(
            body: ValueListenableBuilder<String>(
              valueListenable: wordNotifier,
              builder: (_, word, _) => AudioControlBar(
                controller: speech,
                italianText: word,
                autoPlay: true,
                autoPlayKey: 'card:$word',
                playedKeys: playedKeys,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(speech.spokenHistory.map((h) => h.text).toList(), ['la strada']);

      // Advance to card 2 -> auto-plays card 2 once.
      await speech.stop();
      wordNotifier.value = 'la corsia';
      await tester.pumpAndSettle();
      expect(speech.spokenHistory.map((h) => h.text).toList(), [
        'la strada',
        'la corsia',
      ]);

      // Return to card 1 -> must NOT auto-play again, and still shows "Listen again".
      await speech.stop();
      wordNotifier.value = 'la strada';
      await tester.pumpAndSettle();
      expect(speech.spokenHistory.map((h) => h.text).toList(), [
        'la strada',
        'la corsia',
      ]);
      expect(find.text('Listen again'), findsOneWidget);
    },
  );

  testWidgets(
    'AG-011D Settings switch "Play words automatically" defaults to on and disables auto-play when turned off',
    (tester) async {
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );
      final speech = FakeUiSpeechController();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const SettingsScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final toggle = find.byKey(const Key('settings_auto_play_switch'));
      await tester.scrollUntilVisible(
        toggle,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Play words automatically'), findsOneWidget);
      expect((await settingsStore.load()).autoPlayAudio, isTrue);

      // Toggle off and verify persistence.
      await tester.ensureVisible(toggle);
      await tester.pumpAndSettle();
      await tester.tap(toggle);
      await tester.pumpAndSettle();
      expect((await settingsStore.load()).autoPlayAudio, isFalse);

      // Now open a discover card with autoPlayAudio == false -> does NOT auto-play, reads "Listen".
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const LessonPlayerScreen(lessonId: 'les_road_01'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(speech.spokenHistory, isEmpty);
      expect(find.text('Listen'), findsOneWidget);
    },
  );
}
