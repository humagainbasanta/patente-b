import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/learner_progress_snapshot.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/features/lesson/lesson_player_screen.dart';
import 'package:patente_italiano/main.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  group('AG-005 ICU plurals (en / it / ne)', () {
    Future<AppLocalizations> loadL10n(Locale locale) =>
        AppLocalizations.delegate.load(locale);

    test('singular vs plural across English, Italian, and Nepali', () async {
      final en = await loadL10n(const Locale('en'));
      expect(en.homeDueTitle(1), '1 card due for review');
      expect(en.homeDueTitle(2), '2 cards due for review');
      expect(en.navDueBadgeSemantics(1), '1 card due for review');
      expect(en.navDueBadgeSemantics(5), '5 cards due for review');
      expect(en.homeGoalSummary(10, 1), 'Daily goal: 10 min · 1 review today');
      expect(en.homeGoalSummary(10, 3), 'Daily goal: 10 min · 3 reviews today');
      expect(en.homeConceptsPractised(1, 1), '1 of 1 word practised');
      expect(en.homeConceptsPractised(1, 8), '1 of 8 words practised');
      expect(
        en.lessonCompleteSummary(1, 1),
        'Completed 1 step · 1 independent recall',
      );
      expect(
        en.lessonCompleteSummary(32, 24),
        'Completed 32 steps · 24 independent recalls',
      );
      expect(en.reviewBookmarkedTitle(1), '1 saved word');
      expect(en.reviewBookmarkedTitle(4), '4 saved words');
      expect(en.examErrorCount(1), '1 error');
      expect(en.examErrorCount(3), '3 errors');
      expect(
        en.examFinishDialogBody(2, 3, 1),
        contains('1 (counts as an error)'),
      );
      expect(
        en.examFinishDialogBody(1, 3, 2),
        contains('2 (counted as errors)'),
      );

      final it = await loadL10n(const Locale('it'));
      expect(it.homeDueTitle(1), '1 scheda da ripassare');
      expect(it.homeDueTitle(2), '2 schede da ripassare');
      expect(it.homeGoalSummary(10, 1), 'Obiettivo: 10 min · 1 risposta oggi');
      expect(it.homeGoalSummary(10, 2), 'Obiettivo: 10 min · 2 risposte oggi');
      expect(it.reviewBookmarkedTitle(1), '1 parola salvata');
      expect(it.reviewBookmarkedTitle(3), '3 parole salvate');
      expect(it.examErrorCount(1), '1 errore');
      expect(it.examErrorCount(2), '2 errori');

      final ne = await loadL10n(const Locale('ne'));
      expect(ne.homeDueTitle(1), 'दोहोर्‍याउन बाँकी 1 कार्ड');
      expect(ne.homeDueTitle(2), 'दोहोर्‍याउन बाँकी 2 कार्डहरू');
      expect(ne.reviewBookmarkedTitle(1), '1 बचत गरिएको शब्द');
      expect(ne.reviewBookmarkedTitle(3), '3 बचत गरिएका शब्दहरू');
      expect(ne.examErrorCount(1), '1 गल्ती');
      expect(ne.examErrorCount(4), '4 गल्तीहरू');
    });
  });

  group('AG-005 primary action visible without scrolling on 360dp phone', () {
    void expectOnscreen(WidgetTester tester, Finder finder, String label) {
      expect(finder, findsOneWidget, reason: '$label should exist');
      final rect = tester.getRect(finder);
      expect(
        rect.top,
        greaterThanOrEqualTo(0),
        reason: '$label top should be >= 0 (was ${rect.top})',
      );
      expect(
        rect.bottom,
        lessThanOrEqualTo(800),
        reason:
            '$label bottom should be <= 800 without scrolling (was ${rect.bottom})',
      );
      expect(
        rect.left,
        greaterThanOrEqualTo(0),
        reason: '$label left should be >= 0',
      );
      expect(
        rect.right,
        lessThanOrEqualTo(360),
        reason: '$label right should be <= 360',
      );
    }

    for (final scale in const [1.0, 2.0]) {
      testWidgets(
        'Check and feedback Continue stay visible without scrolling on image_choice at ${scale}x',
        (tester) async {
          tester.view.physicalSize = const Size(360, 800);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          final store = InMemoryLearnerStore();
          final lesson = content.getLesson('les_road_01')!;
          final imageChoiceIndex = lesson.steps.indexWhere(
            (s) => s.type == 'image_choice',
          );
          expect(imageChoiceIndex, greaterThan(0));

          // Jump directly to image_choice via persisted session cursor.
          await store.putSession(
            SessionState(
              sessionId: LearnerProgressQueries.sessionIdForLesson(
                'les_road_01',
              ),
              cursor: imageChoiceIndex,
              updatedAt: DateTime.utc(2026, 12, 21, 12),
            ),
          );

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
              child: MaterialApp(
                locale: const Locale('en'),
                supportedLocales: AppLocalizations.supportedLocales,
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                theme: AppTheme.light(),
                builder: (context, child) => MediaQuery(
                  data: MediaQuery.of(context)
                      .copyWith(textScaler: TextScaler.linear(scale)),
                  child: child!,
                ),
                home: const LessonPlayerScreen(lessonId: 'les_road_01'),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expectOnscreen(
            tester,
            find.byKey(const Key('lesson_check_button')),
            'image_choice Check button at ${scale}x',
          );

          // Reveal answer to open the docked feedback sheet and verify Continue
          // is immediately visible without any scrolling.
          await tester.tap(find.byKey(const Key('lesson_show_answer_button')));
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expectOnscreen(
            tester,
            find.byKey(const Key('feedback_continue_button')),
            'feedback sheet Continue button at ${scale}x',
          );

          // Tapping Continue without scrolling advances cleanly.
          await tester.tap(find.byKey(const Key('feedback_continue_button')));
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        },
      );
    }
  });

  testWidgets(
    'AG-005 Settings "Reset progress" cancels safely and clears real SQLite progress on confirm',
    (tester) async {
      final tempDir = Directory.systemTemp.createTempSync('patente_reset_');
      addTearDown(() {
        if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
      });
      final db = LearnerDatabase(
        NativeDatabase(File('${tempDir.path}/learner.sqlite')),
      );
      addTearDown(db.close);

      final store = DriftLearnerStore(db);
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      await store.putCard(
        CardState(
          cardId: 'voc_strada|meaningRecall|itToSupport|v1',
          status: CardStatus.review,
          schedulerConfig: const Scheduler().config.id,
          due: DateTime.utc(2026, 12, 22, 10),
          reps: 2,
        ),
      );
      await store.putSession(
        SessionState(
          sessionId: LearnerProgressQueries.sessionIdForLesson('les_road_01'),
          cursor: 10,
          updatedAt: DateTime.utc(2026, 12, 22, 10),
        ),
      );

      final settingsStore = FileAppSettingsStore(
        directoryProvider: () async => tempDir,
      );
      await settingsStore.save(
        const AppSettings(
          onboardingCompleted: true,
          bookmarkedConceptIds: {'voc_strada'},
        ),
      );

      final container = ProviderContainer(
        overrides: [
          learnerDatabaseProvider.overrideWithValue(db),
          clockProvider.overrideWithValue(clock),
          contentRepositoryProvider.overrideWith((ref) async => content),
          appSettingsStoreProvider.overrideWithValue(settingsStore),
          uiSpeechControllerProvider.overrideWithValue(
            FakeUiSpeechController(),
          ),
        ],
      );
      addTearDown(container.dispose);
      await container.read(appSettingsProvider.future);
      await container.read(learnerProgressProvider.future);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Singular due count confirmed before reset.
      expect(find.text('1 card due for review'), findsOneWidget);

      await tester.tap(find.byKey(const Key('app_shell_settings_button')));
      await tester.pumpAndSettle();

      final resetBtn = find.byKey(const Key('settings_reset_button'));
      await tester.scrollUntilVisible(
        resetBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(resetBtn);
      await tester.pumpAndSettle();
      expect(find.text('Reset progress'), findsOneWidget);

      // Cancel keeps SQLite progress intact.
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(await store.dueCards(clock.nowUtc()), hasLength(1));

      // Confirm clears SQLite cards, sessions, and bookmarks.
      await tester.tap(resetBtn);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings_confirm_reset_button')));
      await tester.pumpAndSettle();

      expect(await store.dueCards(clock.nowUtc()), isEmpty);
      expect(
        await store.session(
          LearnerProgressQueries.sessionIdForLesson('les_road_01'),
        ),
        isNull,
      );
      expect((await settingsStore.load()).bookmarkedConceptIds, isEmpty);
      expect((await settingsStore.load()).onboardingCompleted, isTrue);
    },
  );
}
