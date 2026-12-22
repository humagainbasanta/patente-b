@Tags(['golden'])
library;

import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/features/lesson/lesson_player_screen.dart';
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

void main() {
  final previousComparator = goldenFileComparator;
  late ContentRepository content;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    if (previousComparator is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        previousComparator.basedir.resolve('word_card_golden_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  testWidgets(
    'IMG-002 Vocabulary card with approved picture — 360dp compact phone Light EN',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final speech = FakeUiSpeechController();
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
            uiSpeechControllerProvider.overrideWithValue(speech),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('en'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            theme: AppTheme.light(),
            home: const LessonPlayerScreen(lessonId: 'les_users_02'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Finish the automatic one-shot pronunciation so the button settles to "Listen again".
      await speech.stop();
      await tester.pumpAndSettle();

      // Precache the approved FLUX.2 word picture (JPEG) so it paints in the golden.
      await tester.runAsync(() async {
        final ctx = tester.element(find.byType(ConceptMediaFrame));
        await precacheImage(
          const AssetImage('assets/media/words/img_noun_veicolo.jpg'),
          ctx,
        );
      });
      await tester.pumpAndSettle();

      await expectLater(
        find.byType(LessonPlayerScreen),
        matchesGoldenFile('goldens/word_card_with_picture_light_en.png'),
      );
    },
  );
}
