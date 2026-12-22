import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/learner_progress_snapshot.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/features/home/home_screen.dart';
import 'package:patente_italiano/features/home/learning_units.dart';
import 'package:patente_italiano/features/lesson/lesson_player_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

const _newLessonIds = [
  'les_signals_10',
  'les_priority_11',
  'les_speed_distance_12',
  'les_overtake_stop_13',
  'les_lights_safety_14',
  'les_docs_env_15',
];

void main() {
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
  });

  test('CNT-012 adds 6 new lessons (48 unique concepts, zero overlap, non-empty Nepali) grouped into Ministry chapters', () {
    expect(content.lessons.length, 15);
    expect(content.concepts.length, greaterThanOrEqualTo(119));

    final seenBeforeNew = <String>{};
    for (final lesson in content.lessons) {
      if (!_newLessonIds.contains(lesson.id)) {
        seenBeforeNew.addAll(lesson.conceptIds);
      }
    }

    final seenInNew = <String>{};
    for (var i = 0; i < _newLessonIds.length; i++) {
      final lesson = content.getLesson(_newLessonIds[i]);
      expect(lesson, isNotNull, reason: 'Missing ${_newLessonIds[i]}');
      expect(lesson!.order, 10 + i);
      expect(lesson.conceptIds.length, 8);
      expect(lesson.conceptIds.toSet().length, 8);
      expect(lesson.steps.length, 37);

      for (final cid in lesson.conceptIds) {
        expect(
          seenBeforeNew.contains(cid),
          isFalse,
          reason: '$cid reused from an earlier lesson',
        );
        expect(
          seenInNew.add(cid),
          isTrue,
          reason: '$cid duplicated across new lessons',
        );
        final concept = content.getConcept(cid)!;
        final ne = concept.meaning('ne');
        expect(ne.usedEnglishFallback, isFalse, reason: '$cid missing ne');
        expect(ne.text.trim(), isNotEmpty);
      }
    }
    expect(seenInNew.length, 48);

    final sorted = content.lessons.toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    final groups = LearningUnitsCatalog.groupLessons(sorted);
    expect(groups.map((g) => g.unit.id).toList(), [
      'unit_road_vehicles',
      'unit_exam_language',
      'unit_signals',
      'unit_priority',
      'unit_speed_distance',
      'unit_overtake_stop',
      'unit_lights_safety',
      'unit_docs_environment',
    ]);
    expect(groups.first.lessons.length, 4);
    expect(groups[1].lessons.length, 5);
    for (var i = 2; i < groups.length; i++) {
      expect(groups[i].lessons.length, 1);
    }
  });

  testWidgets(
    'CNT-012 Home renders Ministry chapters cleanly including at 200% text scale (360x800)',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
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
          child: MediaQuery(
            data: const MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(2.0),
            ),
            child: MaterialApp(
              locale: const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              theme: AppTheme.light(),
              home: const Scaffold(body: HomeScreen()),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const Key('home_unit_unit_road_vehicles')),
        findsOneWidget,
      );
      expect(find.textContaining('Strada e veicoli'), findsOneWidget);

      final lastUnit = find.byKey(const Key('home_unit_unit_docs_environment'));
      await tester.scrollUntilVisible(
        lastUnit,
        600,
        maxScrolls: 120,
        scrollable: find.descendant(
          of: find.byType(HomeScreen),
          matching: find.byType(Scrollable),
        ),
      );
      expect(lastUnit, findsOneWidget);
      expect(
        find.text('Chapter 8 · Patente, documenti e ambiente'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('CNT-012 all 6 new lessons (Lessons 10-15) play to completion', (
    tester,
  ) async {
    for (final lessonId in _newLessonIds) {
      final lesson = content.getLesson(lessonId)!;
      final store = InMemoryLearnerStore();
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 15));

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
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
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: LessonPlayerScreen(lessonId: lessonId),
          ),
        ),
      );
      await tester.pumpAndSettle();

      for (final step in lesson.steps) {
        switch (step.type) {
          case 'discover':
            await tester.tap(find.byKey(const Key('lesson_discover_continue')));
            await tester.pumpAndSettle();
          case 'choice':
          case 'listen_choice':
            final correctId = step.answer['correct_option_id'] as String;
            final option = find.byKey(Key('option_$correctId'));
            await tester.ensureVisible(option);
            await tester.tap(option);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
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
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
          case 'true_false':
            final val = step.answer['value'] as bool;
            final tfBtn = find.byKey(
              Key(val ? 'lesson_tf_true' : 'lesson_tf_false'),
            );
            await tester.ensureVisible(tfBtn);
            await tester.tap(tfBtn);
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('lesson_check_button')));
            await tester.pumpAndSettle();
            await tester.tap(find.byKey(const Key('feedback_continue_button')));
            await tester.pumpAndSettle();
          case 'order':
            final seq = (step.answer['accepted'] as List).first as List;
            for (final token in seq.cast<String>()) {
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

      expect(
        find.text('Session complete'),
        findsWidgets,
        reason: '$lessonId did not reach Session complete',
      );
      final saved = await store.session(
        LearnerProgressQueries.sessionIdForLesson(lessonId),
      );
      expect(saved?.cursor, lesson.steps.length);
    }
  });
}
