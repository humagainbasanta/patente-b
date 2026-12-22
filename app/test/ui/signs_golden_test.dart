@Tags(['golden'])
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/app/app_settings.dart';
import 'package:patente_italiano/app/providers.dart';
import 'package:patente_italiano/core/content/content_repository.dart';
import 'package:patente_italiano/core/content/official_quiz_repository.dart';
import 'package:patente_italiano/core/content/signs_repository.dart';
import 'package:patente_italiano/features/signs/signs_screen.dart';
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
  late OfficialQuizRepository official;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    content = await ContentRepository.load();
    official = await OfficialQuizRepository.load();
    if (previousComparator is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        previousComparator.basedir.resolve('signs_golden_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  testWidgets('SIG-001 Signs grid — 360dp compact phone Light EN', (
    tester,
  ) async {
    final fig1 = official.questions
        .firstWhere((q) => q.figure != null)
        .figureAssetPath!;
    final fig2 = official.questions
        .firstWhere((q) => q.figure != null && q.figureAssetPath != fig1)
        .figureAssetPath!;

    final fixture = SignsRepository.fromJsonString(
      jsonEncode({
        'format': 1,
        'signs': [
          {
            'id': 'sig_curva_a_destra',
            'file': 'curva_a_destra.png',
            'asset_path_override': fig1,
            'kind': 'warning',
            'name_it': 'Curva a destra',
            'meaning_en': 'Right bend ahead',
            'meaning_ne': 'अगाडि दायाँ मोड',
            'review': 'draft',
            'license': 'CC BY-SA 4.0',
            'license_url': 'https://creativecommons.org/licenses/by-sa/4.0/',
            'author': 'Gigillo83',
            'source': 'https://commons.wikimedia.org/',
            'quiz_ids': [1, 2, 3],
          },
          {
            'id': 'sig_dosso',
            'file': 'dosso.png',
            'asset_path_override': fig2,
            'kind': 'warning',
            'name_it': 'Dosso',
            'meaning_en': 'Hump / blind crest',
            'meaning_ne': 'उकालो डाँडा',
            'review': 'draft',
            'license': 'Public domain',
            'license_url': 'https://creativecommons.org/publicdomain/mark/1.0/',
            'author': 'MIT',
            'source': 'https://commons.wikimedia.org/',
            'quiz_ids': [4],
          },
          {
            'id': 'sig_dare_precedenza',
            'file': 'dare_precedenza.png',
            'asset_path_override': fig1,
            'kind': 'priority',
            'name_it': 'Dare precedenza',
            'meaning_en': 'Give way / yield',
            'meaning_ne': 'प्राथमिकता दिनुहोस्',
            'review': 'draft',
            'license': 'Public domain',
            'license_url': 'https://creativecommons.org/publicdomain/mark/1.0/',
            'author': 'MIT',
            'source': 'https://commons.wikimedia.org/',
            'quiz_ids': [5, 6],
          },
        ],
      }),
    );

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
          officialQuizRepositoryProvider.overrideWith((ref) async => official),
          signsRepositoryProvider.overrideWith((ref) async => fixture),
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
          home: const SignsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(SignsScreen),
      matchesGoldenFile('goldens/signs_grid_compact_light_en.png'),
    );
  });
}
