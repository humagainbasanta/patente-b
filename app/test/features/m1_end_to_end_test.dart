import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/learner_progress_snapshot.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

/// End-to-end M1 acceptance test:
/// Fresh offline launch -> Onboarding -> complete Lesson 1 end to end (with
/// bundled pictures & audio/no-voice state, feedback, confidence) -> due
/// reviews, dictionary & progress -> close and reopen app over real SQLite +
/// settings file -> progress & onboarding state intact.
void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  testWidgets(
    'M1 vertical slice: onboarding -> Lesson 1 -> due reviews & progress -> kill & reopen keeps progress',
    (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('patente_m1_e2e_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final dbFile = File('${tempDir.path}/patente_learner.sqlite');
      final clock = FakeClock(DateTime.utc(2026, 12, 21, 9, 0));
      final speech = FakeUiSpeechController();

      // --- Session 1: fresh install ---
      final db1 = LearnerDatabase(NativeDatabase(dbFile));
      final settingsStore1 = FileAppSettingsStore(
        directoryProvider: () async => tempDir,
      );

      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('app_run_1'),
          overrides: [
            learnerDatabaseProvider.overrideWithValue(db1),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            appSettingsStoreProvider.overrideWithValue(settingsStore1),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Onboarding
      expect(find.text('Learn Italian for Patente B'), findsOneWidget);
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('onboarding_finish_button')));
      await tester.pumpAndSettle();

      // 2. Home -> start Lesson 1
      expect(find.text('La strada e le sue parti'), findsOneWidget);
      await tester.tap(find.byKey(const Key('home_lesson_cta_les_road_01')));
      await tester.pumpAndSettle();

      // 3. Complete all 32 steps of Lesson 1
      final lesson = content.getLesson('les_road_01')!;
      var picturesVerified = 0;
      for (final step in lesson.steps) {
        switch (step.type) {
          case 'discover':
            // Verify bundled image renders on discover card and test Italian audio
            expect(find.byType(Image), findsOneWidget);
            picturesVerified++;
            if (picturesVerified == 1) {
              // Auto-play pronunciation speaks the new discover word automatically once.
              expect(speech.spokenHistory.last.text, 'la strada');
              await tester.ensureVisible(find.text('Stop'));
              await tester.pumpAndSettle();
              await tester.tap(find.text('Stop'));
              await tester.pump();
              expect(find.text('Listen again'), findsOneWidget);
              await tester.tap(find.text('Listen again'));
              await tester.pump();
              expect(speech.spokenHistory.last.text, 'la strada');
              await tester.tap(find.text('Stop'));
              await tester.pump();
            }
            await tester.tap(find.byKey(const Key('lesson_discover_continue')));
            await tester.pumpAndSettle();
          case 'choice' || 'image_choice' || 'listen_choice':
            if (step.type == 'image_choice') {
              expect(find.byType(Image), findsNWidgets(4));
              picturesVerified += 4;
            }
            final correctId = step.answer['correct_option_id'] as String;
            final opt = find.byKey(Key('option_$correctId'));
            await tester.ensureVisible(opt);
            await tester.tap(opt);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            final understand = find.text('I understand this');
            await tester.ensureVisible(understand);
            await tester.tap(understand);
            await tester.pumpAndSettle();
          case 'typed':
            final accepted = (step.answer['accepted'] as List).first as String;
            await tester.enterText(
              find.byKey(const Key('lesson_typed_input')),
              accepted,
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            final understand = find.text('I understand this');
            await tester.ensureVisible(understand);
            await tester.tap(understand);
            await tester.pumpAndSettle();
          case 'true_false':
            final expected = step.answer['value'] as bool;
            final btn = find.byKey(
              Key(expected ? 'lesson_tf_true' : 'lesson_tf_false'),
            );
            await tester.ensureVisible(btn);
            await tester.tap(btn);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            final understand = find.text('I understand this');
            await tester.ensureVisible(understand);
            await tester.tap(understand);
            await tester.pumpAndSettle();
          case 'order':
            final expectedSeq =
                ((step.answer['accepted'] as List).first as List)
                    .cast<String>();
            for (final token in expectedSeq) {
              final tokenBtn = find.byKey(Key('bank_token_$token'));
              await tester.ensureVisible(tokenBtn);
              await tester.tap(tokenBtn);
              await tester.pumpAndSettle();
            }
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            final cont = find.text('Continue');
            await tester.ensureVisible(cont);
            await tester.tap(cont);
            await tester.pumpAndSettle();
        }
      }

      // 8 discover + 4*4 image_choice = 24 picture renders verified
      expect(picturesVerified, 24);
      expect(find.text('Session complete'), findsWidgets);

      // Return home and unmount ("kill app")
      await tester.tap(find.byKey(const Key('lesson_back_home_button')));
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db1.close();

      // --- Session 2: reopen app 2 days later over same SQLite + settings files ---
      final reopenedClock = FakeClock(DateTime.utc(2026, 12, 23, 9, 0));
      final db2 = LearnerDatabase(NativeDatabase(dbFile));
      addTearDown(db2.close);
      final settingsStore2 = FileAppSettingsStore(
        directoryProvider: () async => tempDir,
      );

      // Verify SQLite persistence directly before pumping reopened UI
      final reopenedStore = DriftLearnerStore(db2);
      final dueAfterReopen = await reopenedStore.dueCards(
        reopenedClock.nowUtc(),
      );
      expect(dueAfterReopen, isNotEmpty);
      final persistedSession = await reopenedStore.session(
        LearnerProgressQueries.sessionIdForLesson('les_road_01'),
      );
      expect(persistedSession, isNotNull);
      expect(persistedSession!.cursor, 32);

      // Pump reopened app with honest no-offline-voice state
      final noVoiceSpeech = FakeUiSpeechController(
        initialStatus: UiSpeechStatus.noOfflineItalianVoice,
      );
      final container2 = ProviderContainer(
        overrides: [
          learnerDatabaseProvider.overrideWithValue(db2),
          clockProvider.overrideWithValue(reopenedClock),
          contentRepositoryProvider.overrideWith((ref) async => content),
          appSettingsStoreProvider.overrideWithValue(settingsStore2),
          uiSpeechControllerProvider.overrideWithValue(noVoiceSpeech),
        ],
      );
      addTearDown(container2.dispose);
      await container2.read(appSettingsProvider.future);
      await container2.read(learnerProgressProvider.future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: const ValueKey('app_run_2'),
          container: container2,
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Skips onboarding, lands directly on Home showing Lesson 1 completed + due reviews
      expect(find.byKey(const Key('home_review_now_button')), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Practise again'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('La strada e le sue parti'), findsOneWidget);
      expect(find.text('Practise again'), findsOneWidget);

      // Review tab shows due reviews
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review_start_due_button')), findsOneWidget);

      // Progress tab shows non-zero due count and mastery breakdown
      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('Word mastery breakdown'), findsOneWidget);
      expect(find.text('${dueAfterReopen.length}'), findsWidgets);

      // Dictionary lists Lesson 1 words and shows honest no-voice state in detail
      await tester.tap(find.text('Dictionary'));
      await tester.pumpAndSettle();
      expect(find.text('la strada'), findsOneWidget);
      await tester.tap(find.byKey(const Key('dict_item_voc_strada')));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Offline Italian voice unavailable'),
        200,
        scrollable: find.byType(Scrollable).last,
      );
      expect(find.text('Offline Italian voice unavailable'), findsWidgets);
    },
  );
}
