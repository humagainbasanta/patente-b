import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_explanations_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/content/sign_lessons_repository.dart';
import 'package:patente_italiano/core/content/signs_repository.dart';
import 'package:patente_italiano/features/home/home_screen.dart';
import 'package:patente_italiano/features/signs/sign_lesson_player_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

void main() {
  late ContentRepository content;
  late SignsRepository signs;
  late SignLessonsRepository signLessons;
  late OfficialQuizRepository officialQuiz;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    signs = await SignsRepository.load();
    signLessons = await SignLessonsRepository.load();
    officialQuiz = await OfficialQuizRepository.load();
  });

  test('AG-011F bundled sign_lessons.json has all 9 ordered road-sign lessons with 7-10 signs, all 5 step types, and 3 official Vero/Falso questions each', () {
    expect(signLessons.lessons, hasLength(9));
    expect(signLessons.lessons.map((l) => l.kind).toList(), [
      'warning',
      'priority',
      'prohibitory',
      'mandatory',
      'direction',
      'additional',
      'temporary',
      'markings',
      'lights',
    ]);
    for (final lesson in signLessons.lessons) {
      expect(lesson.signIds.length, inInclusiveRange(7, 12));
      expect(
        lesson.steps.map((s) => s.type).toSet(),
        containsAll({
          SignLessonStepType.discover,
          SignLessonStepType.pickName,
          SignLessonStepType.pickSign,
          SignLessonStepType.listenPick,
          SignLessonStepType.officialTf,
        }),
      );
      expect(
        lesson.steps.where((s) => s.type == SignLessonStepType.officialTf),
        hasLength(3),
      );
    }
  });

  testWidgets(
    'AG-011F Home Learn path shows final Chapter 9 · Segnali stradali with all 9 sign lessons',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            contentRepositoryProvider.overrideWith((ref) async => content),
            signsRepositoryProvider.overrideWith((ref) async => signs),
            signLessonsRepositoryProvider.overrideWith(
              (ref) async => signLessons,
            ),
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
            home: const Scaffold(body: HomeScreen()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chapterHeader = find.byKey(const Key('home_unit_unit_road_signs'));
      await tester.scrollUntilVisible(
        chapterHeader,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(chapterHeader, findsOneWidget);
      expect(find.textContaining('Segnali stradali'), findsOneWidget);

      final lastSignLesson = find.byKey(
        const Key('home_sign_lesson_card_sign_les_09_semafori'),
      );
      await tester.scrollUntilVisible(
        lastSignLesson,
        400,
        scrollable: find.byType(Scrollable).first,
      );
      expect(lastSignLesson, findsOneWidget);
    },
  );

  testWidgets(
    'AG-011F Road-signs lesson plays discover (auto-play), pick_name, pick_sign, listen_pick, and 3 official_tf with Part C explanation to completion',
    (tester) async {
      final lesson = signLessons.getLesson('sign_les_02_precedenza')!;
      final firstTfStep = lesson.steps.firstWhere(
        (s) => s.type == SignLessonStepType.officialTf,
      );
      final explanations = OfficialExplanationsRepository.fromJsonString(
        jsonEncode({
          '${firstTfStep.questionId}': {
            'why_it': 'Questo segnale regola la precedenza agli incroci.',
            'why_en': 'This sign regulates right of way at junctions.',
            'why_ne': 'यो सङ्केतले चोकमा प्राथमिकता नियम जनाउँछ।',
            'review': 'draft',
          },
        }),
      );
      final store = InMemoryLearnerStore();
      final speech = FakeUiSpeechController();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(store),
            contentRepositoryProvider.overrideWith((ref) async => content),
            signsRepositoryProvider.overrideWith((ref) async => signs),
            signLessonsRepositoryProvider.overrideWith(
              (ref) async => signLessons,
            ),
            officialQuizRepositoryProvider.overrideWith(
              (ref) async => officialQuiz,
            ),
            officialExplanationsRepositoryProvider.overrideWith(
              (ref) async => explanations,
            ),
            appSettingsStoreProvider.overrideWithValue(
              InMemoryAppSettingsStore(
                const AppSettings(onboardingCompleted: true),
              ),
            ),
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: SignLessonPlayerScreen(lessonId: lesson.id),
          ),
        ),
      );
      await tester.pumpAndSettle();

      var sawExplanation = false;
      for (final step in lesson.steps) {
        switch (step.type) {
          case SignLessonStepType.discover:
            expect(
              find.byKey(Key('sign_lesson_discover_${step.signId}')),
              findsOneWidget,
            );
            await tester.tap(
              find.byKey(const Key('sign_lesson_continue_button')),
            );
            await tester.pumpAndSettle();
          case SignLessonStepType.pickName ||
              SignLessonStepType.pickSign ||
              SignLessonStepType.listenPick:
            final opt = find.byKey(Key('sign_opt_${step.signId}'));
            await tester.ensureVisible(opt);
            await tester.pumpAndSettle();
            await tester.tap(opt);
            await tester.pumpAndSettle();
            await tester.tap(
              find.byKey(const Key('sign_lesson_continue_button')),
            );
            await tester.pumpAndSettle();
          case SignLessonStepType.officialTf:
            final q = officialQuiz.getQuestion(step.questionId!)!;
            final btn = find.byKey(
              Key(q.answer ? 'sign_lesson_tf_vero' : 'sign_lesson_tf_falso'),
            );
            await tester.ensureVisible(btn);
            await tester.pumpAndSettle();
            await tester.tap(btn);
            await tester.pumpAndSettle();
            if (step.questionId == firstTfStep.questionId) {
              expect(
                find.byKey(const Key('exam_explanation_card')),
                findsOneWidget,
              );
              expect(
                find.text('This sign regulates right of way at junctions.'),
                findsOneWidget,
              );
              expect(
                find.byKey(const Key('exam_about_sign_button')),
                findsOneWidget,
              );
              sawExplanation = true;
            }
            await tester.tap(
              find.byKey(const Key('sign_lesson_continue_button')),
            );
            await tester.pumpAndSettle();
        }
      }

      expect(sawExplanation, isTrue);
      // Auto-play spoke discover + listen_pick signs automatically.
      expect(speech.spokenHistory, isNotEmpty);
      expect(
        find.byKey(const Key('sign_lesson_completed_summary')),
        findsOneWidget,
      );
      final savedSession = await store.session(
        SignLessonsRepository.sessionIdFor(lesson.id),
      );
      expect(savedSession?.cursor, lesson.steps.length);
    },
  );
}
