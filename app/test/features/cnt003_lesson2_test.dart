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

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  testWidgets(
    'CNT-003 Lesson 2 (les_users_02) unlocks after Lesson 1 and plays all 37 steps to completion',
    (tester) async {
      final lesson1 = content.getLesson('les_road_01')!;
      final lesson2 = content.getLesson('les_users_02')!;
      expect(lesson2.order, 2);
      expect(lesson2.conceptIds, hasLength(8));
      expect(lesson2.steps, hasLength(37));
      expect(
        lesson2.steps.where((s) => s.type == 'image_choice'),
        isEmpty,
        reason: 'No image_choice steps until reviewed images exist',
      );

      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 10));
      final speech = FakeUiSpeechController();

      // Mark Lesson 1 complete so Lesson 2 unlocks on Home.
      await store.putSession(
        SessionState(
          sessionId: LearnerProgressQueries.sessionIdForLesson(lesson1.id),
          cursor: lesson1.steps.length,
          updatedAt: clock.nowUtc(),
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
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: const PatenteItalianoApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Scroll to Lesson 2 CTA on Home and start it.
      final cta2 = find.byKey(const Key('home_lesson_cta_les_users_02'));
      await tester.scrollUntilVisible(
        cta2,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(cta2);
      await tester.pumpAndSettle();
      expect(find.text('Gli utenti della strada e i veicoli'), findsOneWidget);

      await tester.tap(cta2);
      await tester.pumpAndSettle();
      expect(find.text('1 / 37'), findsOneWidget);

      final countsByType = <String, int>{};
      for (final step in lesson2.steps) {
        countsByType[step.type] = (countsByType[step.type] ?? 0) + 1;
        switch (step.type) {
          case 'discover':
            await tester.tap(find.byKey(const Key('lesson_discover_continue')));
            await tester.pumpAndSettle();
          case 'choice' || 'listen_choice':
            final correctId = step.answer['correct_option_id'] as String;
            final opt = find.byKey(Key('option_$correctId'));
            await tester.ensureVisible(opt);
            await tester.tap(opt);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            expect(find.text('Correct'), findsOneWidget);
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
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
            expect(find.text('Correct'), findsOneWidget);
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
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
            expect(find.text('Correct'), findsOneWidget);
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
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
            expect(find.text('Correct'), findsOneWidget);
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
        }
      }

      expect(countsByType, {
        'discover': 8,
        'choice': 8,
        'listen_choice': 8,
        'typed': 8,
        'true_false': 3,
        'order': 2,
      });
      expect(find.text('Session complete'), findsWidgets);
      expect(find.textContaining('37 steps'), findsOneWidget);

      final session = await store.session(
        LearnerProgressQueries.sessionIdForLesson('les_users_02'),
      );
      expect(session?.cursor, 37);
      final autobusCard = await store.card(
        'voc_autobus|production|supportToIt|v1',
      );
      expect(autobusCard, isNotNull);
      expect(autobusCard!.reps, greaterThanOrEqualTo(1));
    },
  );
}
