// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:patente_italiano/ui/ui.dart';

Widget _buildShowcaseApp({
  required UiSpeechController speech,
  Locale locale = const Locale('en'),
  ThemeData? theme,
  double textScale = 1.0,
  VoidCallback? onOpenSettings,
}) {
  return MaterialApp(
    locale: locale,
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    theme: theme ?? AppTheme.light(locale: locale),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context)
          .copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: AppShellShowcase(
      speechController: speech,
      onOpenSettings: onOpenSettings,
    ),
  );
}

void main() {
  testWidgets(
    'AppShell switches between NavigationBar (360dp) and NavigationRail (840dp)',
    (tester) async {
      final speech = FakeUiSpeechController();
      var settingsOpened = 0;

      // Compact 360dp phone -> NavigationBar
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        _buildShowcaseApp(
          speech: speech,
          onOpenSettings: () => settingsOpened++,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);

      // Tap Review destination and Settings icon
      await tester.tap(find.text('Review'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('app_shell_settings_button')));
      await tester.pumpAndSettle();
      expect(settingsOpened, equals(1));

      // Expanded 840dp tablet -> extended NavigationRail
      tester.view.physicalSize = const Size(840, 1180);
      await tester.pumpWidget(
        _buildShowcaseApp(
          speech: speech,
          theme: AppTheme.light(isExpanded: true),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsNothing);
      final rail = tester.widget<NavigationRail>(find.byType(NavigationRail));
      expect(rail.extended, isTrue);
    },
  );

  for (final locale in const [Locale('en'), Locale('ne'), Locale('it')]) {
    for (final size in const [Size(360, 800), Size(840, 1180)]) {
      testWidgets(
        'renders cleanly at 200% text scale (${locale.languageCode}, ${size.width.toInt()}x${size.height.toInt()})',
        (tester) async {
          final speech = FakeUiSpeechController(
            initialStatus: locale.languageCode == 'ne'
                ? UiSpeechStatus.noOfflineItalianVoice
                : UiSpeechStatus.ready,
          );
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.reset);

          await tester.pumpWidget(
            _buildShowcaseApp(
              speech: speech,
              locale: locale,
              theme: AppTheme.light(
                locale: locale,
                isExpanded: size.width >= AppBreakpoints.expandedMin,
              ),
              textScale: 2.0,
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          expect(find.text('la strada'), findsWidgets);
        },
      );
    }
  }

  testWidgets(
    'meets Android tap target, labelled target, and text contrast guidelines',
    (tester) async {
      final handle = tester.ensureSemantics();
      final speech = FakeUiSpeechController();
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final theme in [
        AppTheme.light(),
        AppTheme.dark(),
        AppTheme.highContrastLight(),
        AppTheme.highContrastDark(),
      ]) {
        await tester.pumpWidget(
          _buildShowcaseApp(speech: speech, theme: theme),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      handle.dispose();
    },
  );
}
