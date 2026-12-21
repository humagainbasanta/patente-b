// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Typography scale with Devanagari (`ne`) line-height headroom and 200% text
/// scaling support (`docs/ui/DESIGN.md` §2.2).
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.italianPrompt,
    required this.italianSentence,
    required this.headline,
    required this.title,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.labelLarge,
    required this.caption,
  });

  /// System fallbacks ensuring clean Devanagari shaping on Android API 26+.
  static const List<String> devanagariFontFallbacks = [
    'Noto Sans Devanagari',
    'Noto Sans',
  ];

  /// Keeps upper and lower Devanagari matras from clipping inside containers.
  static const TextHeightBehavior devanagariTextHeightBehavior =
      TextHeightBehavior(
        applyHeightToFirstAscent: true,
        applyHeightToLastDescent: true,
      );

  /// Extra line-height boost applied to Devanagari text runs.
  static const double devanagariHeightBoost = 0.15;

  final TextStyle italianPrompt;
  final TextStyle italianSentence;
  final TextStyle headline;
  final TextStyle title;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle labelLarge;
  final TextStyle caption;

  /// Returns true when [text] contains any Devanagari Unicode code point
  /// (`U+0900..U+097F`).
  static bool containsDevanagari(String text) {
    for (final unit in text.codeUnits) {
      if (unit >= 0x0900 && unit <= 0x097F) return true;
    }
    return false;
  }

  static bool isDevanagariLocale(Locale? locale) =>
      locale?.languageCode == 'ne';

  /// Adds tabular figures for timers, due counters, and scores.
  static TextStyle tabular(TextStyle style) =>
      style.copyWith(fontFeatures: const [FontFeature.tabularFigures()]);

  /// Adjusts [style] for Devanagari script if needed, even inside an English UI.
  static TextStyle forText(TextStyle style, String text) {
    if (!containsDevanagari(text)) return style;
    final currentHeight = style.height ?? 1.4;
    final minDevanagariHeight = currentHeight < 1.55
        ? currentHeight + devanagariHeightBoost
        : currentHeight;
    return style.copyWith(
      height: minDevanagariHeight,
      fontFamilyFallback: devanagariFontFallbacks,
    );
  }

  factory AppTypography.create({
    required Color onSurface,
    required Color onSurfaceVariant,
    bool isExpanded = false,
    bool isDevanagari = false,
  }) {
    final boost = isDevanagari ? devanagariHeightBoost : 0.0;
    return AppTypography(
      italianPrompt: TextStyle(
        fontSize: isExpanded ? 34 : 28,
        fontWeight: FontWeight.w600,
        height: 1.25,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      italianSentence: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w500,
        height: 1.40,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      headline: TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.30 + boost,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      title: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.35 + boost,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.50 + boost,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      bodyMedium: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.50 + boost,
        color: onSurfaceVariant,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      labelLarge: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w600,
        height: 1.30 + boost,
        color: onSurface,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
      caption: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        height: 1.40 + boost,
        color: onSurfaceVariant,
        fontFamilyFallback: devanagariFontFallbacks,
      ),
    );
  }

  TextTheme toMaterialTextTheme() => TextTheme(
    displaySmall: italianPrompt,
    headlineSmall: headline,
    titleLarge: title,
    titleMedium: title.copyWith(fontSize: 16),
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    labelLarge: labelLarge,
    labelMedium: caption,
    labelSmall: caption,
  );

  @override
  AppTypography copyWith({
    TextStyle? italianPrompt,
    TextStyle? italianSentence,
    TextStyle? headline,
    TextStyle? title,
    TextStyle? bodyLarge,
    TextStyle? bodyMedium,
    TextStyle? labelLarge,
    TextStyle? caption,
  }) => AppTypography(
    italianPrompt: italianPrompt ?? this.italianPrompt,
    italianSentence: italianSentence ?? this.italianSentence,
    headline: headline ?? this.headline,
    title: title ?? this.title,
    bodyLarge: bodyLarge ?? this.bodyLarge,
    bodyMedium: bodyMedium ?? this.bodyMedium,
    labelLarge: labelLarge ?? this.labelLarge,
    caption: caption ?? this.caption,
  );

  @override
  AppTypography lerp(AppTypography? other, double t) {
    if (other == null) return this;
    return AppTypography(
      italianPrompt:
          TextStyle.lerp(italianPrompt, other.italianPrompt, t) ??
          italianPrompt,
      italianSentence:
          TextStyle.lerp(italianSentence, other.italianSentence, t) ??
          italianSentence,
      headline: TextStyle.lerp(headline, other.headline, t) ?? headline,
      title: TextStyle.lerp(title, other.title, t) ?? title,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t) ?? bodyLarge,
      bodyMedium: TextStyle.lerp(bodyMedium, other.bodyMedium, t) ?? bodyMedium,
      labelLarge: TextStyle.lerp(labelLarge, other.labelLarge, t) ?? labelLarge,
      caption: TextStyle.lerp(caption, other.caption, t) ?? caption,
    );
  }
}
