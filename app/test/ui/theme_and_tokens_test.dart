import 'dart:math' as math;

// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:learning/learning.dart';
import 'package:patente_italiano/ui/ui.dart';

double _relativeLuminance(Color c) {
  double linear(double channel) => channel <= 0.03928
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * linear(c.r) + 0.7152 * linear(c.g) + 0.0722 * linear(c.b);
}

double _contrastRatio(Color a, Color b) {
  final la = _relativeLuminance(a);
  final lb = _relativeLuminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  group('WCAG colour contrast guarantees', () {
    void checkPalette(
      String label,
      ColorScheme scheme,
      AppSemanticColors semantic, {
      required double minTextContrast,
    }) {
      expect(
        _contrastRatio(scheme.primary, scheme.surface),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label primary on surface',
      );
      expect(
        _contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onPrimary on primary',
      );
      expect(
        _contrastRatio(scheme.onPrimaryContainer, scheme.primaryContainer),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onPrimaryContainer on primaryContainer',
      );
      expect(
        _contrastRatio(scheme.secondary, scheme.surface),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label secondary on surface',
      );
      expect(
        _contrastRatio(scheme.onSecondaryContainer, scheme.secondaryContainer),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onSecondaryContainer on secondaryContainer',
      );
      expect(
        _contrastRatio(scheme.tertiary, scheme.surface),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label tertiary on surface',
      );
      expect(
        _contrastRatio(scheme.onTertiaryContainer, scheme.tertiaryContainer),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onTertiaryContainer on tertiaryContainer',
      );
      expect(
        _contrastRatio(scheme.onSurface, scheme.surface),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onSurface on surface',
      );
      expect(
        _contrastRatio(scheme.onSurfaceVariant, scheme.surface),
        greaterThanOrEqualTo(minTextContrast),
        reason: '$label onSurfaceVariant on surface',
      );
      expect(
        _contrastRatio(scheme.outline, scheme.surface),
        greaterThanOrEqualTo(3.0),
        reason: '$label outline on surface',
      );

      final tones = {
        'correct': semantic.correct,
        'warning': semantic.warning,
        'incorrect': semantic.incorrect,
        'skipped': semantic.skipped,
        'draft': semantic.draft,
        'fallback': semantic.fallback,
        for (final m in MasteryLabel.values) m.name: semantic.toneForMastery(m),
      };
      for (final entry in tones.entries) {
        expect(
          _contrastRatio(entry.value.ink, entry.value.fill),
          greaterThanOrEqualTo(minTextContrast),
          reason: '$label semantic ${entry.key} ink on fill',
        );
      }
    }

    test('Light and Dark themes meet WCAG AA (>= 4.5:1)', () {
      checkPalette(
        'light',
        AppColorPalettes.light,
        AppSemanticColors.light,
        minTextContrast: 4.5,
      );
      checkPalette(
        'dark',
        AppColorPalettes.dark,
        AppSemanticColors.dark,
        minTextContrast: 4.5,
      );
    });

    test('High-Contrast Light and Dark themes meet WCAG AAA (>= 7.0:1)', () {
      checkPalette(
        'highContrastLight',
        AppColorPalettes.highContrastLight,
        AppSemanticColors.highContrastLight,
        minTextContrast: 7.0,
      );
      checkPalette(
        'highContrastDark',
        AppColorPalettes.highContrastDark,
        AppSemanticColors.highContrastDark,
        minTextContrast: 7.0,
      );
    });
  });

  group('Typography & Devanagari rules', () {
    test(
      'Nepali locale boosts line height and includes Devanagari fallback',
      () {
        final enTheme = AppTheme.light(locale: const Locale('en'));
        final neTheme = AppTheme.light(locale: const Locale('ne'));
        final enTypo = enTheme.extension<AppTypography>()!;
        final neTypo = neTheme.extension<AppTypography>()!;

        expect(
          neTypo.bodyLarge.fontFamilyFallback,
          contains('Noto Sans Devanagari'),
        );
        expect(
          neTypo.bodyLarge.height,
          closeTo(
            enTypo.bodyLarge.height! + AppTypography.devanagariHeightBoost,
            0.001,
          ),
        );
        expect(neTypo.caption.fontSize, greaterThanOrEqualTo(13));
      },
    );

    test('forText detects Devanagari runs even inside English UI', () {
      final base = AppTypography.create(
        onSurface: Colors.black,
        onSurfaceVariant: Colors.black54,
      ).bodyLarge;
      final latin = AppTypography.forText(base, 'la strada');
      final devanagari = AppTypography.forText(base, 'सवारी चल्ने सडकको भाग');

      expect(latin.height, equals(base.height));
      expect(devanagari.height, greaterThan(base.height!));
      expect(devanagari.fontFamilyFallback, contains('Noto Sans Devanagari'));
    });

    test('tabular adds FontFeature.tabularFigures()', () {
      final styled = AppTypography.tabular(const TextStyle(fontSize: 16));
      expect(styled.fontFeatures, contains(const FontFeature.tabularFigures()));
    });
  });

  group('Motion tokens', () {
    testWidgets(
      'returns Duration.zero when system or override reduces motion',
      (tester) async {
        late Duration systemReduced;
        late Duration overrideReduced;
        late Duration normal;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Builder(
              builder: (context) {
                normal = context.appMotion.effectiveDuration(
                  context,
                  context.appMotion.standard,
                );
                return MediaQuery(
                  data: const MediaQueryData(disableAnimations: true),
                  child: Builder(
                    builder: (reducedContext) {
                      systemReduced = reducedContext.appMotion
                          .effectiveDuration(
                            reducedContext,
                            reducedContext.appMotion.standard,
                          );
                      return Theme(
                        data: AppTheme.light(reduceMotion: true),
                        child: Builder(
                          builder: (overrideContext) {
                            overrideReduced = overrideContext.appMotion
                                .effectiveDuration(
                                  overrideContext,
                                  overrideContext.appMotion.standard,
                                );
                            return const SizedBox.shrink();
                          },
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );

        expect(normal, equals(const Duration(milliseconds: 200)));
        expect(systemReduced, equals(Duration.zero));
        expect(overrideReduced, equals(Duration.zero));
      },
    );
  });

  group('LocalizedString fallback resolution', () {
    const withNepali = LocalizedString(
      it: 'La strada e le sue parti',
      en: 'The road and its parts',
      ne: 'सडक र यसका भागहरू',
    );
    const missingNepali = LocalizedString(
      en: 'The carriageway is where vehicles drive.',
      ne: '   ',
    );

    test('uses Nepali when present without fallback flag', () {
      final r = withNepali.resolveForSupportLocale(const Locale('ne'));
      expect(r.text, equals('सडक र यसका भागहरू'));
      expect(r.isEnglishFallback, isFalse);
    });

    test('falls back to marked English when Nepali is missing or blank', () {
      final r = missingNepali.resolveForSupportLocale(const Locale('ne'));
      expect(r.text, equals('The carriageway is where vehicles drive.'));
      expect(r.isEnglishFallback, isTrue);
      expect(r.resolvedLocale, equals(const Locale('en')));
    });

    test('uses English directly when English locale is active', () {
      final r = missingNepali.resolveForSupportLocale(const Locale('en'));
      expect(r.isEnglishFallback, isFalse);
    });
  });
}
