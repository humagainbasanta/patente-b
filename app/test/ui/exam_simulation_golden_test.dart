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
import 'package:patente_italiano/features/exam/exam_simulation_screen.dart';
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
        'id': 9200 + i,
        'quesito_id': 300 + i,
        'chapter': 'Segnali di pericolo',
        'text': 'Il conducente deve rallentare in prossimità di un incrocio sulla strada.',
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
        previousComparator.basedir.resolve('exam_simulation_golden_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  testWidgets(
    'AG-011A Simulation AppBar with End exam and early-end result screen — 360dp Light EN',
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
            clockProvider.overrideWithValue(
              FakeClock(DateTime.utc(2026, 12, 22, 12)),
            ),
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
            home: ExamSimulationScreen(
              officialQuiz: fixture,
              random: Random(7),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/exam_sim_running_light_en.png'),
      );

      // Answer 2 questions, then end early to capture the result screen with unanswered count.
      await tester.tap(find.byKey(const Key('exam_vero_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_next_or_finish_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_falso_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_end_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('exam_confirm_submit_button')));
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/exam_sim_result_unanswered_light_en.png'),
      );
    },
  );
}
