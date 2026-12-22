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
    'CNT-005 Lesson 3 (les_places_03) introduces 8 unique concepts and plays all 37 steps to completion',
    (tester) async {
      final lesson3 = content.getLesson('les_places_03')!;
      expect(lesson3.order, 3);
      expect(lesson3.conceptIds, hasLength(8));
      expect(lesson3.steps, hasLength(37));
      expect(lesson3.steps.where((s) => s.type == 'image_choice'), isEmpty);

      // Verify none of Lesson 3's concepts are reused from any earlier lesson.
      final priorConcepts = {
        for (final l in content.lessons)
          if (l.order < lesson3.order) ...l.conceptIds,
      };
      expect(lesson3.conceptIds.toSet().intersection(priorConcepts), isEmpty);

      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 10));
      for (final prior in content.lessons.where((l) => l.order < 3)) {
        await store.putSession(
          SessionState(
            sessionId: LearnerProgressQueries.sessionIdForLesson(prior.id),
            cursor: prior.steps.length,
            updatedAt: clock.nowUtc(),
          ),
        );
      }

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

      final cta = find.byKey(const Key('home_lesson_cta_les_places_03'));
      await tester.scrollUntilVisible(
        cta,
        250,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.ensureVisible(cta);
      await tester.pumpAndSettle();
      await tester.tap(cta);
      await tester.pumpAndSettle();
      expect(find.text('1 / 37'), findsOneWidget);

      for (final step in lesson3.steps) {
        switch (step.type) {
          case 'discover':
            await tester.tap(find.byKey(const Key('lesson_discover_continue')));
            await tester.pumpAndSettle();
          case 'choice' || 'listen_choice':
            final opt = find.byKey(
              Key('option_${step.answer['correct_option_id']}'),
            );
            await tester.ensureVisible(opt);
            await tester.tap(opt);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
          case 'typed':
            await tester.enterText(
              find.byKey(const Key('lesson_typed_input')),
              (step.answer['accepted'] as List).first as String,
            );
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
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
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
          case 'order':
            for (final token
                in ((step.answer['accepted'] as List).first as List)
                    .cast<String>()) {
              final tokenBtn = find.byKey(Key('bank_token_$token'));
              await tester.ensureVisible(tokenBtn);
              await tester.tap(tokenBtn);
              await tester.pumpAndSettle();
            }
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
        }
      }

      expect(find.text('Session complete'), findsWidgets);
      final session = await store.session(
        LearnerProgressQueries.sessionIdForLesson('les_places_03'),
      );
      expect(session?.cursor, 37);
    },
  );
}
