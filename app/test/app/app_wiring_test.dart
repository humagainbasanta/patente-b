import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/app/speech_controller_adapter.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/core/speech/speech_service.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

class _NoVoiceBackend implements TtsBackend {
  @override
  Future<bool> setVoice(ItalianVoice voice) async => false;
  @override
  Future<void> setSpeechRate(double pluginRate) async {}
  @override
  Future<bool> speak(String text) async => false;
  @override
  Future<void> stop() async {}
  @override
  Future<List<Map<String, Object?>>> voices() async => const [
    {'name': 'online-it', 'locale': 'it-IT', 'network_required': '1'},
  ];
}

void main() {
  test('FileAppSettingsStore persists and reloads preferences', () async {
    final dir = await Directory.systemTemp.createTemp('patente_settings_test');
    addTearDown(() => dir.delete(recursive: true));

    final store = FileAppSettingsStore(directoryProvider: () async => dir);
    expect((await store.load()).onboardingCompleted, isFalse);

    const saved = AppSettings(
      onboardingCompleted: true,
      supportLocaleCode: 'ne',
      dailyGoalMinutes: 15,
      defaultSpeechRate: 0.75,
      highContrast: true,
      reduceMotion: true,
      bookmarkedConceptIds: {'voc_strada', 'voc_corsia'},
    );
    await store.save(saved);

    final reloaded = await FileAppSettingsStore(
      directoryProvider: () async => dir,
    ).load();
    expect(reloaded.onboardingCompleted, isTrue);
    expect(reloaded.supportLocaleCode, 'ne');
    expect(reloaded.dailyGoalMinutes, 15);
    expect(reloaded.defaultSpeechRate, 0.75);
    expect(reloaded.highContrast, isTrue);
    expect(reloaded.reduceMotion, isTrue);
    expect(reloaded.bookmarkedConceptIds, {'voc_strada', 'voc_corsia'});
  });

  test(
    'SpeechServiceUiAdapter surfaces noOfflineItalianVoice honestly',
    () async {
      final adapter = SpeechServiceUiAdapter(
        FlutterSpeechService(backend: _NoVoiceBackend()),
      );
      addTearDown(adapter.dispose);

      final status = await adapter.refreshStatus();
      expect(status, UiSpeechStatus.noOfflineItalianVoice);
      await adapter.speak('la strada');
      expect(adapter.status, UiSpeechStatus.noOfflineItalianVoice);
    },
  );

  testWidgets(
    'go_router gates onboarding, enters AppShell, switches tabs, and opens Settings',
    (tester) async {
      final content = await tester.runAsync(ContentRepository.load);
      final db = LearnerDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final settingsStore = InMemoryAppSettingsStore();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerDatabaseProvider.overrideWithValue(db),
            contentRepositoryProvider.overrideWith((ref) async => content!),
            appSettingsStoreProvider.overrideWithValue(settingsStore),
            uiSpeechControllerProvider.overrideWithValue(
              FakeUiSpeechController(),
            ),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Fresh launch lands on onboarding.
      expect(find.byKey(const Key('onboarding_skip_button')), findsOneWidget);
      await tester.tap(find.byKey(const Key('onboarding_skip_button')));
      await tester.pumpAndSettle();

      // Now inside AppShell on Learn tab with bundled Lesson 1 loaded.
      expect(find.byType(AppShell), findsOneWidget);
      expect(find.text('La strada e le sue parti'), findsOneWidget);
      expect(find.byType(DraftBadge), findsOneWidget);

      // Switch to Dictionary tab and open Settings.
      await tester.tap(find.text('Dictionary'));
      await tester.pumpAndSettle();
      expect(find.text('Dictionary'), findsWidgets);

      await tester.tap(find.byKey(const Key('app_shell_settings_button')));
      await tester.pumpAndSettle();
      expect(find.text('Settings'), findsWidgets);
    },
  );
}
