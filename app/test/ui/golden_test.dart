@Tags(['golden'])
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:patente_italiano/ui/ui.dart';

/// Golden comparator with a small pixel-diff tolerance (2%) so goldens verify
/// real layout, responsive breakpoints, themes, and widgets on both macOS
/// (local ARM64) and Ubuntu Linux CI (x86_64) without failing on minor Skia
/// anti-aliasing differences.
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

  setUpAll(() {
    if (previousComparator is LocalFileComparator) {
      goldenFileComparator = _TolerantGoldenComparator(
        previousComparator.basedir.resolve('golden_test.dart'),
        maxDiffPercent: 0.02,
      );
    }
  });

  tearDownAll(() {
    goldenFileComparator = previousComparator;
  });

  Future<void> pumpGolden(
    WidgetTester tester, {
    required Size size,
    required ThemeData theme,
    required Locale locale,
    required String goldenName,
    UiSpeechStatus speechStatus = UiSpeechStatus.ready,
  }) async {
    final speech = FakeUiSpeechController(initialStatus: speechStatus);
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: locale,
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: theme,
        home: AppShellShowcase(speechController: speech),
      ),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$goldenName.png'),
    );
  }

  testWidgets('360dp compact phone — Light EN', (tester) async {
    await pumpGolden(
      tester,
      size: const Size(360, 800),
      theme: AppTheme.light(),
      locale: const Locale('en'),
      goldenName: 'shell_360_light_en',
    );
  });

  testWidgets('360dp compact phone — Dark EN', (tester) async {
    await pumpGolden(
      tester,
      size: const Size(360, 800),
      theme: AppTheme.dark(),
      locale: const Locale('en'),
      goldenName: 'shell_360_dark_en',
    );
  });

  testWidgets('360dp compact phone — High-Contrast Light EN', (tester) async {
    await pumpGolden(
      tester,
      size: const Size(360, 800),
      theme: AppTheme.highContrastLight(),
      locale: const Locale('en'),
      goldenName: 'shell_360_hc_light_en',
    );
  });

  testWidgets('360dp compact phone — Light NE (Devanagari + fallback chip)', (
    tester,
  ) async {
    await pumpGolden(
      tester,
      size: const Size(360, 800),
      theme: AppTheme.light(locale: const Locale('ne')),
      locale: const Locale('ne'),
      speechStatus: UiSpeechStatus.noOfflineItalianVoice,
      goldenName: 'shell_360_light_ne',
    );
  });

  testWidgets('840dp tablet — Light EN', (tester) async {
    await pumpGolden(
      tester,
      size: const Size(840, 1180),
      theme: AppTheme.light(isExpanded: true),
      locale: const Locale('en'),
      goldenName: 'shell_840_light_en',
    );
  });

  testWidgets('840dp tablet — Dark EN', (tester) async {
    await pumpGolden(
      tester,
      size: const Size(840, 1180),
      theme: AppTheme.dark(isExpanded: true),
      locale: const Locale('en'),
      goldenName: 'shell_840_dark_en',
    );
  });
}
