@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/db/exam_history_store.dart';
import 'package:patente_italiano/features/exam/exam_screen.dart';
import 'package:patente_italiano/ui/ui.dart';

class _TolerantGoldenComparator extends LocalFileComparator {
  _TolerantGoldenComparator(super.testFile, {required this.maxDiffPercent});

  final double maxDiffPercent;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final result = await GoldenFileComparator.compareLists(
      imageBytes,
      await getGoldenBytes(golden),
    );
    if (!result.passed && result.diffPercent <= maxDiffPercent) {
      return true;
    }
    if (!result.passed) {
      final error = await generateFailureOutput(result, golden, basedir);
      throw FlutterError(error);
    }
    return true;
  }
}

OfficialQuizRepository _goldenFixture() {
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
    ],
  });
  final questions = [
    for (var i = 1; i <= 30; i++)
      {
        'id': 9400 + i,
        'quesito_id': 500 + i,
        'chapter': 'Segnali di pericolo',
        'text': 'Domanda $i sulla strada.',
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
  final previousComparator = goldenFileComparator;
  late ContentRepository content;
  late OfficialQuizRepository fixture;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    fixture = _goldenFixture();
    if (previousComparator is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        previousComparator.basedir.resolve('exam_history_golden_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  testWidgets(
    'AG-011B Exam History card and CustomPainter trend chart — 360dp Light EN',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final scores = [18, 21, 24, 26, 28, 29];
      final historyStore = InMemoryExamHistoryStore(
        initialSimulations: [
          for (var i = 0; i < scores.length; i++)
            ExamSimulationRecord(
              id: i + 1,
              completedAtUtc: DateTime.utc(2026, 12, 10 + i, 12),
              duration: Duration(minutes: 6 + i, seconds: 15),
              totalQuestions: 30,
              correct: scores[i],
              wrong: 30 - scores[i],
              unanswered: 0,
              errors: 30 - scores[i],
              passed: (30 - scores[i]) <= 3,
              wrongQuestionIds: [
                for (var k = 0; k < 30 - scores[i]; k++) 9401 + k,
              ],
            ),
        ],
        initialChapterSessions: [
          ChapterPracticeRecord(
            id: 1,
            chapterId: 'ch_s1',
            completedAtUtc: DateTime.utc(2026, 12, 20, 10),
            answered: 10,
            correct: 6,
            wrong: 4,
          ),
          ChapterPracticeRecord(
            id: 2,
            chapterId: 'ch_s1',
            completedAtUtc: DateTime.utc(2026, 12, 21, 10),
            answered: 10,
            correct: 9,
            wrong: 1,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            learnerStoreProvider.overrideWithValue(InMemoryLearnerStore()),
            examHistoryStoreProvider.overrideWithValue(historyStore),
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
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: Scaffold(body: ExamScreen(random: Random(7))),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byKey(const Key('exam_history_card')),
        matchesGoldenFile('goldens/exam_history_trend_light_en.png'),
      );
    },
  );
}
