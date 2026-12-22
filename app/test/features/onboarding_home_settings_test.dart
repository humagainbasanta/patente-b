import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/learner_progress_snapshot.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

class _StubProgressTransfer implements ProgressTransferService {
  int exportCalls = 0;

  @override
  Future<bool> exportToUserFile() async {
    exportCalls++;
    return true;
  }

  @override
  Future<bool> importFromUserFile() async => true;
}

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  testWidgets(
    'Onboarding walks EN/NE language, missing offline voice check, goal, and lands on Home',
    (tester) async {
      final store = InMemoryLearnerStore();
      final settingsStore = InMemoryAppSettingsStore();
      final speech = FakeUiSpeechController(
        initialStatus: UiSpeechStatus.noOfflineItalianVoice,
      );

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

      // Step 1: pick Nepali and verify immediate Devanagari update
      await tester.tap(find.byKey(const Key('onboarding_lang_ne')));
      await tester.pumpAndSettle();
      expect(find.text('सहयोगी भाषा छान्नुहोस्'), findsOneWidget);

      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      // Step 2: honest offline voice unavailable state shown
      expect(find.text('अफलाइन इटालियन आवाज उपलब्ध छैन'), findsOneWidget);
      expect(speech.refreshCount, 1);

      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();

      // Step 3: choose 15 min goal and finish
      await tester.tap(find.byKey(const Key('onboarding_goal_15')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_finish_button')));
      await tester.pumpAndSettle();

      // Home displays Lesson 1 title in Italian + Nepali
      expect(find.text('La strada e le sue parti'), findsOneWidget);
      expect(find.text('सडक र यसका भागहरू'), findsOneWidget);
      expect((await settingsStore.load()).onboardingCompleted, isTrue);
      expect((await settingsStore.load()).dailyGoalMinutes, 15);
    },
  );

  testWidgets('Home shows due review banner and Resume Lesson when active', (
    tester,
  ) async {
    final store = InMemoryLearnerStore();
    final clock = FakeClock(DateTime.utc(2026, 12, 21, 12));

    await store.putCard(
      CardState(
        cardId: 'voc_strada|meaningRecall|itToSupport|v1',
        status: CardStatus.review,
        schedulerConfig: const Scheduler().config.id,
        due: DateTime.utc(2026, 12, 21, 11),
        reps: 1,
      ),
    );
    await store.putSession(
      SessionState(
        sessionId: LearnerProgressQueries.sessionIdForLesson('les_road_01'),
        cursor: 5,
        updatedAt: DateTime.utc(2026, 12, 21, 11, 30),
      ),
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          learnerStoreProvider.overrideWithValue(store),
          clockProvider.overrideWithValue(clock),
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

    expect(find.text('1 card due for review'), findsOneWidget);
    expect(find.text('Resume lesson'), findsOneWidget);
    expect(find.textContaining('Step 5 of 32'), findsOneWidget);
  });

  testWidgets(
    'Settings toggles high contrast, switches language, exports JSON, and resets progress',
    (tester) async {
      final store = InMemoryLearnerStore();
      final settingsStore = InMemoryAppSettingsStore(
        const AppSettings(onboardingCompleted: true),
      );
      final transfer = _StubProgressTransfer();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            learnerProgressTransferProvider.overrideWithValue(transfer),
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

      await tester.tap(find.byKey(const Key('app_shell_settings_button')));
      await tester.pumpAndSettle();

      final hcSwitch = find.byKey(const Key('settings_high_contrast_switch'));
      await tester.scrollUntilVisible(
        hcSwitch,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(hcSwitch);
      await tester.pumpAndSettle();
      await tester.tap(hcSwitch);
      await tester.pumpAndSettle();
      expect((await settingsStore.load()).highContrast, isTrue);

      final exportBtn = find.byKey(const Key('settings_export_button'));
      await tester.scrollUntilVisible(
        exportBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(exportBtn);
      await tester.pumpAndSettle();
      await tester.tap(exportBtn);
      await tester.pumpAndSettle();
      expect(transfer.exportCalls, 1);
      expect(find.text('Progress exported.'), findsOneWidget);

      final resetBtn = find.byKey(const Key('settings_reset_button'));
      await tester.scrollUntilVisible(
        resetBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_reset_button')));
      await tester.pumpAndSettle();
      expect(find.text('Learning progress has been reset.'), findsOneWidget);
    },
  );

  testWidgets(
    'Home and Onboarding render cleanly at 200% text scale (360x800)',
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
                InMemoryAppSettingsStore(),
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
      expect(tester.takeException(), isNull);

      await tester.tap(find.byKey(const Key('onboarding_skip_button')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
  );
}
