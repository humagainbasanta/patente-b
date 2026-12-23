import 'dart:convert';
import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/db/drift_learner_store.dart';
import 'package:patente_italiano/core/db/exam_history_store.dart';
import 'package:patente_italiano/core/db/learner_database.dart';
import 'package:patente_italiano/features/exam/exam_history_detail_screen.dart';
import 'package:patente_italiano/features/exam/exam_screen.dart';
import 'package:patente_italiano/features/progress/progress_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

OfficialQuizRepository _fixture() {
  final chaptersJson = jsonEncode({
    'license': 'CC BY 3.0',
    'attribution': OfficialQuizRepository.attribution,
    'chapters': [
      {
        'id': 'ch_s1',
        'order': 1,
        'group': 'signs',
        'source_name': 'Segnali di pericolo',
        'title_it': 'Segnali di pericolo',
        'title_en': 'Warning signs',
        'title_ne': 'खतराका सङ्केतहरू',
        'review': 'draft',
      },
      {
        'id': 'ch_r1',
        'order': 2,
        'group': 'rules',
        'source_name': 'Norme sulla strada',
        'title_it': 'Norme sulla strada',
        'title_en': 'Road rules',
        'title_ne': 'सडक नियम',
        'review': 'draft',
      },
    ],
  });
  final questions = [
    for (var i = 1; i <= 30; i++)
      {
        'id': 9300 + i,
        'quesito_id': 400 + i,
        'chapter': i <= 15 ? 'Segnali di pericolo' : 'Norme sulla strada',
        'text': 'Domanda numero $i sulla strada con il conducente.',
        'answer': true,
        'figure': null,
        'page': 1,
      },
  ];
  return OfficialQuizRepository.fromJsonStrings(
    quizJson: jsonEncode({'questions': questions}),
    chaptersJson: chaptersJson,
  );
}

void main() {
  late ContentRepository content;
  late OfficialQuizRepository fixture;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    fixture = _fixture();
  });

  test('AG-011B DriftExamHistoryStore persists simulations and chapter sessions newest-first and computes first-5 vs last-5 trend stats', () async {
    final db = LearnerDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final store = DriftExamHistoryStore(db);
    final base = DateTime.utc(2026, 12, 1, 10);

    // Insert 7 simulations with improving scores (60% -> 100%).
    final scores = [18, 20, 21, 22, 24, 28, 30]; // 60, 67, 70, 73, 80, 93, 100
    for (var i = 0; i < scores.length; i++) {
      final correct = scores[i];
      final wrong = 30 - correct;
      await store.saveSimulation(
        ExamSimulationRecord(
          completedAtUtc: base.add(Duration(days: i)),
          duration: Duration(minutes: 5 + i, seconds: 15),
          totalQuestions: 30,
          correct: correct,
          wrong: wrong,
          unanswered: 0,
          errors: wrong,
          passed: wrong <= 3,
          wrongQuestionIds: [for (var j = 0; j < wrong; j++) 9301 + j],
        ),
      );
    }

    final listed = await store.listSimulations();
    expect(listed, hasLength(7));
    // Newest first!
    expect(listed.first.correct, 30);
    expect(listed.first.passed, isTrue);
    expect(listed.last.correct, 18);
    expect(listed.last.wrongQuestionIds, hasLength(12));

    final stats = ExamTrendStats.fromNewestFirst(listed)!;
    expect(stats.windowSize, 5);
    // First 5: (60 + 66.67 + 70 + 73.33 + 80) / 5 = 70%
    expect(stats.firstWindowAvgPercent, 70);
    // Last 5: (70 + 73.33 + 80 + 93.33 + 100) / 5 = 83.33% -> 83%
    expect(stats.lastWindowAvgPercent, 83);
    expect(stats.deltaPercent, 13);

    // Chapter practice sessions newest-first.
    await store.saveChapterSession(
      ChapterPracticeRecord(
        chapterId: 'ch_s1',
        completedAtUtc: base,
        answered: 5,
        correct: 3,
        wrong: 2,
      ),
    );
    await store.saveChapterSession(
      ChapterPracticeRecord(
        chapterId: 'ch_s1',
        completedAtUtc: base.add(const Duration(days: 1)),
        answered: 5,
        correct: 5,
        wrong: 0,
      ),
    );
    final sessions = await store.listChapterSessions(chapterId: 'ch_s1');
    expect(sessions, hasLength(2));
    expect(sessions.first.roundedPercentCorrect, 100);
    expect(sessions.last.roundedPercentCorrect, 60);
  });

  testWidgets(
    'AG-011B Exam tab shows History card with CustomPainter trend chart, first-5 vs last-5 average, tap-to-review mistakes, and chapter session trend',
    (tester) async {
      final db = LearnerDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final clock = FakeClock(DateTime.utc(2026, 12, 22, 12));
      final historyStore = DriftExamHistoryStore(db);

      // Seed 6 prior simulations in Drift (chronological: 60%, 67%, 70%, 73%, 80%, 93%).
      final seededCorrect = [18, 20, 21, 22, 24, 28];
      for (var i = 0; i < seededCorrect.length; i++) {
        final c = seededCorrect[i];
        final w = 30 - c;
        await historyStore.saveSimulation(
          ExamSimulationRecord(
            completedAtUtc: DateTime.utc(2026, 12, 10 + i, 9),
            duration: const Duration(minutes: 7, seconds: 30),
            totalQuestions: 30,
            correct: c,
            wrong: w,
            unanswered: 0,
            errors: w,
            passed: w <= 3,
            wrongQuestionIds: [for (var k = 0; k < w; k++) 9301 + k],
          ),
        );
      }

      Future<void> pumpHome(Widget home) => tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            learnerDatabaseProvider.overrideWithValue(db),
            learnerStoreProvider.overrideWithValue(DriftLearnerStore(db)),
            clockProvider.overrideWithValue(clock),
            contentRepositoryProvider.overrideWith((ref) async => content),
            officialQuizRepositoryProvider.overrideWith((ref) async => fixture),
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
            home: Scaffold(body: home),
          ),
        ),
      );

      await pumpHome(const ProgressScreen());
      await tester.pumpAndSettle();

      // History card, CustomPainter trend chart, and First 5 vs Last 5 summary render.
      expect(find.byKey(const Key('exam_history_card')), findsOneWidget);
      expect(find.byKey(const Key('exam_trend_chart')), findsOneWidget);
      expect(find.byKey(const Key('exam_trend_summary')), findsOneWidget);
      expect(
        find.text('First 5 avg: 70% · Last 5 avg: 77% (+7%)'),
        findsOneWidget,
      );

      // Tap newest history entry (id=6, 28/30 = 93%, 2 mistakes) to review wrong answers!
      final newestItem = find.byKey(const Key('exam_history_item_6'));
      await tester.ensureVisible(newestItem);
      await tester.pumpAndSettle();
      await tester.tap(newestItem);
      await tester.pumpAndSettle();

      expect(find.byType(ExamHistoryDetailScreen), findsOneWidget);
      expect(find.text('Mistakes (2)'), findsOneWidget);
      expect(find.byKey(const Key('exam_mistake_9301')), findsOneWidget);
      expect(find.byKey(const Key('exam_mistake_9302')), findsOneWidget);

      // Return, then open the Exam tab for chapter practice.
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await pumpHome(ExamScreen(random: Random(7)));
      await tester.pumpAndSettle();

      // Run a chapter practice session (1 wrong, 1 right = 50%), exit, and verify trend on chapter row!
      final chapterCard = find.byKey(const Key('exam_chapter_ch_s1'));
      await tester.scrollUntilVisible(
        chapterCard,
        300,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(chapterCard);
      await tester.pumpAndSettle();
      await tester.tap(chapterCard);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_practice_falso_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_practice_next_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_practice_vero_button')));
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('exam_practice_back_button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      // Do a second chapter session (1 right = 100%) to see 50% -> 100% over time!
      clock.advance(const Duration(minutes: 5));
      await tester.scrollUntilVisible(
        chapterCard,
        300,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(chapterCard);
      await tester.pumpAndSettle();
      await tester.tap(chapterCard);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_practice_vero_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_practice_back_button')));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pumpAndSettle();

      final savedSessions = await tester.runAsync(
        () => historyStore.listChapterSessions(chapterId: 'ch_s1'),
      );
      expect(savedSessions, hasLength(2));

      final trendFinder = find.byKey(const Key('exam_chapter_trend_ch_s1'));
      await tester.scrollUntilVisible(
        chapterCard,
        300,
        scrollable: find.descendant(
          of: find.byType(ExamScreen),
          matching: find.byType(Scrollable),
        ),
      );
      await tester.ensureVisible(chapterCard);
      await tester.pumpAndSettle();
      expect(trendFinder, findsOneWidget);
      expect(find.text('2 sessions: 50% → 100%'), findsOneWidget);
    },
  );
}
