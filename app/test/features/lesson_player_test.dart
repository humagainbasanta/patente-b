import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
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
    'Completes all 32 steps of Lesson 1 (incl. image_choice, audio, typed, order, confidence) through LearningService',
    (tester) async {
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 21, 10));
      final speech = FakeUiSpeechController();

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

      await tester.tap(find.byKey(const Key('home_lesson_cta_les_road_01')));
      await tester.pumpAndSettle();

      final lesson = content.getLesson('les_road_01')!;
      var imageChoiceSeen = 0;

      for (final step in lesson.steps) {
        switch (step.type) {
          case 'discover':
            await tester.tap(find.byKey(const Key('lesson_discover_continue')));
            await tester.pumpAndSettle();
          case 'choice' || 'image_choice' || 'listen_choice':
            if (step.type == 'image_choice') {
              imageChoiceSeen++;
              expect(find.byType(Image), findsNWidgets(4));
            }
            final correctId = step.answer['correct_option_id'] as String;
            final optFinder = find.byKey(Key('option_$correctId'));
            await tester.ensureVisible(optFinder);
            await tester.tap(optFinder);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            expect(find.text('Correct'), findsOneWidget);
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
            expect(find.text('Correct'), findsOneWidget);
            final knowWell = find.text('I know this well');
            await tester.ensureVisible(knowWell);
            await tester.tap(knowWell);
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
            expect(find.text('Correct'), findsOneWidget);
            final cont = find.text('Continue');
            await tester.ensureVisible(cont);
            await tester.tap(cont);
            await tester.pumpAndSettle();
        }
      }

      expect(imageChoiceSeen, 4);
      expect(find.text('Session complete'), findsWidgets);
      expect(find.textContaining('32 steps'), findsOneWidget);

      // Verify LearningService persisted scored cards in store.
      final stradaCard = await store.card(
        'voc_strada|meaningRecall|itToSupport|v1',
      );
      expect(stradaCard, isNotNull);
      expect(stradaCard!.reps, greaterThanOrEqualTo(1));
    },
  );

  testWidgets(
    'Undo restores prior step and compensates event via LearningService',
    (tester) async {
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

      await tester.tap(find.byKey(const Key('home_lesson_cta_les_road_01')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 32'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lesson_discover_continue')));
      await tester.pumpAndSettle();
      expect(find.text('2 / 32'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lesson_undo_button')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 32'), findsOneWidget);
      expect(find.text('Last answer undone.'), findsOneWidget);
    },
  );

  testWidgets(
    'Review Hub displays due items and launches a due review session',
    (tester) async {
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

      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('review_start_due_button')), findsOneWidget);

      await tester.tap(find.byKey(const Key('review_start_due_button')));
      await tester.pumpAndSettle();
      expect(find.text('1 / 1'), findsOneWidget);
    },
  );
}
