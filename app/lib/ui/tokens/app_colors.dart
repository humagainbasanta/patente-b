// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:learning/learning.dart';

/// Immutable fill/ink/border triplet for semantic states.
///
/// Every semantic state in Patente Italiano pairs colour with an explicit icon,
/// text label, and border/shape cue — never colour alone.
@immutable
class SemanticTone {
  const SemanticTone({
    required this.fill,
    required this.ink,
    required this.border,
  });

  final Color fill;
  final Color ink;
  final Color border;

  static SemanticTone lerp(SemanticTone a, SemanticTone b, double t) =>
      SemanticTone(
        fill: Color.lerp(a.fill, b.fill, t) ?? a.fill,
        ink: Color.lerp(a.ink, b.ink, t) ?? a.ink,
        border: Color.lerp(a.border, b.border, t) ?? a.border,
      );

  @override
  bool operator ==(Object other) =>
      other is SemanticTone &&
      other.fill == fill &&
      other.ink == ink &&
      other.border == border;

  @override
  int get hashCode => Object.hash(fill, ink, border);
}

/// Calm Adriatic blue-teal, slate-indigo, and warm terracotta Material 3 colour
/// schemes specified in `docs/ui/DESIGN.md` §2.1.
abstract final class AppColorPalettes {
  static const ColorScheme light = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF0F5C6E),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFD4EEF4),
    onPrimaryContainer: Color(0xFF06323D),
    secondary: Color(0xFF394B72),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFDFE7F8),
    onSecondaryContainer: Color(0xFF162442),
    tertiary: Color(0xFF9A4D12),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFFCE7D6),
    onTertiaryContainer: Color(0xFF401C02),
    error: Color(0xFF8F1D24),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFDE8E8),
    onErrorContainer: Color(0xFF5E1015),
    surface: Color(0xFFFAF9F6),
    onSurface: Color(0xFF171D20),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF3F2EE),
    surfaceContainer: Color(0xFFECEBE6),
    surfaceContainerHigh: Color(0xFFE8E7E1),
    surfaceContainerHighest: Color(0xFFDFDED7),
    onSurfaceVariant: Color(0xFF48545B),
    outline: Color(0xFF6E7B82),
    outlineVariant: Color(0xFFCFD6DA),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF283035),
    onInverseSurface: Color(0xFFF1F4F6),
    inversePrimary: Color(0xFF74C7D8),
  );

  static const ColorScheme dark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF74C7D8),
    onPrimary: Color(0xFF003540),
    primaryContainer: Color(0xFF164B58),
    onPrimaryContainer: Color(0xFFD4EEF4),
    secondary: Color(0xFFB2C5F0),
    onSecondary: Color(0xFF162749),
    secondaryContainer: Color(0xFF27385C),
    onSecondaryContainer: Color(0xFFDFE7F8),
    tertiary: Color(0xFFF5B17A),
    onTertiary: Color(0xFF4A2000),
    tertiaryContainer: Color(0xFF69340B),
    onTertiaryContainer: Color(0xFFFCE7D6),
    error: Color(0xFFF7A1A6),
    onError: Color(0xFF560E14),
    errorContainer: Color(0xFF3E171A),
    onErrorContainer: Color(0xFFFDE8E8),
    surface: Color(0xFF121619),
    onSurface: Color(0xFFEAEFF2),
    surfaceContainerLowest: Color(0xFF0D1013),
    surfaceContainerLow: Color(0xFF1A2024),
    surfaceContainer: Color(0xFF1F262B),
    surfaceContainerHigh: Color(0xFF252C32),
    surfaceContainerHighest: Color(0xFF2F3840),
    onSurfaceVariant: Color(0xFFB4C0C7),
    outline: Color(0xFF89969E),
    outlineVariant: Color(0xFF394349),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFEAEFF2),
    onInverseSurface: Color(0xFF171D20),
    inversePrimary: Color(0xFF0F5C6E),
  );

  static const ColorScheme highContrastLight = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFF083C49),
    onPrimary: Color(0xFFFFFFFF),
    primaryContainer: Color(0xFFBCE6F0),
    onPrimaryContainer: Color(0xFF001D24),
    secondary: Color(0xFF1F2E4F),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFCEDBF5),
    onSecondaryContainer: Color(0xFF0B152B),
    tertiary: Color(0xFF6E3304),
    onTertiary: Color(0xFFFFFFFF),
    tertiaryContainer: Color(0xFFF7D7BC),
    onTertiaryContainer: Color(0xFF291000),
    error: Color(0xFF6B0F16),
    onError: Color(0xFFFFFFFF),
    errorContainer: Color(0xFFFAD4D6),
    onErrorContainer: Color(0xFF330408),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF000000),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFF4F5F7),
    surfaceContainer: Color(0xFFEBEEF2),
    surfaceContainerHigh: Color(0xFFE3E6EA),
    surfaceContainerHighest: Color(0xFFD5DAE0),
    onSurfaceVariant: Color(0xFF263036),
    outline: Color(0xFF3B464D),
    outlineVariant: Color(0xFF6E7B82),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFF121619),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFF9CE5F4),
  );

  static const ColorScheme highContrastDark = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFF9CE5F4),
    onPrimary: Color(0xFF001F26),
    primaryContainer: Color(0xFF0E3B46),
    onPrimaryContainer: Color(0xFFFFFFFF),
    secondary: Color(0xFFD2E0FF),
    onSecondary: Color(0xFF081630),
    secondaryContainer: Color(0xFF1C2A47),
    onSecondaryContainer: Color(0xFFFFFFFF),
    tertiary: Color(0xFFFFD0A8),
    onTertiary: Color(0xFF2B1100),
    tertiaryContainer: Color(0xFF4F2506),
    onTertiaryContainer: Color(0xFFFFFFFF),
    error: Color(0xFFFFB8BD),
    onError: Color(0xFF330408),
    errorContainer: Color(0xFF561419),
    onErrorContainer: Color(0xFFFFFFFF),
    surface: Color(0xFF0B0E10),
    onSurface: Color(0xFFFFFFFF),
    surfaceContainerLowest: Color(0xFF000000),
    surfaceContainerLow: Color(0xFF14191D),
    surfaceContainer: Color(0xFF192025),
    surfaceContainerHigh: Color(0xFF1E252B),
    surfaceContainerHighest: Color(0xFF29323A),
    onSurfaceVariant: Color(0xFFDCE4E8),
    outline: Color(0xFFB5C2CA),
    outlineVariant: Color(0xFF89969E),
    shadow: Color(0xFF000000),
    scrim: Color(0xFF000000),
    inverseSurface: Color(0xFFFFFFFF),
    onInverseSurface: Color(0xFF000000),
    inversePrimary: Color(0xFF083C49),
  );
}

/// Semantic feedback and mastery tokens exposed via [ThemeData.extension].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.correct,
    required this.warning,
    required this.incorrect,
    required this.skipped,
    required this.draft,
    required this.fallback,
    required this.masteryNew,
    required this.masteryLearning,
    required this.masteryPractising,
    required this.masteryStrong,
    required this.masteryNeedsReview,
  });

  final SemanticTone correct;
  final SemanticTone warning;
  final SemanticTone incorrect;
  final SemanticTone skipped;
  final SemanticTone draft;
  final SemanticTone fallback;
  final SemanticTone masteryNew;
  final SemanticTone masteryLearning;
  final SemanticTone masteryPractising;
  final SemanticTone masteryStrong;
  final SemanticTone masteryNeedsReview;

  static const AppSemanticColors light = AppSemanticColors(
    correct: SemanticTone(
      fill: Color(0xFFE2F4EA),
      ink: Color(0xFF135D38),
      border: Color(0xFF1E7E4E),
    ),
    warning: SemanticTone(
      fill: Color(0xFFFEF3DC),
      ink: Color(0xFF704700),
      border: Color(0xFFA86D00),
    ),
    incorrect: SemanticTone(
      fill: Color(0xFFFDE8E8),
      ink: Color(0xFF8F1D24),
      border: Color(0xFFC42B33),
    ),
    skipped: SemanticTone(
      fill: Color(0xFFE8EDF2),
      ink: Color(0xFF374752),
      border: Color(0xFF5A6E7C),
    ),
    draft: SemanticTone(
      fill: Color(0xFFFCE7D6),
      ink: Color(0xFF5C2B04),
      border: Color(0xFF9A4D12),
    ),
    fallback: SemanticTone(
      fill: Color(0xFFDFE7F8),
      ink: Color(0xFF162442),
      border: Color(0xFF394B72),
    ),
    masteryNew: SemanticTone(
      fill: Color(0xFFECEFF1),
      ink: Color(0xFF45525A),
      border: Color(0xFF6E7B82),
    ),
    masteryLearning: SemanticTone(
      fill: Color(0xFFDFE7F8),
      ink: Color(0xFF1D3563),
      border: Color(0xFF394B72),
    ),
    masteryPractising: SemanticTone(
      fill: Color(0xFFD4EEF4),
      ink: Color(0xFF084250),
      border: Color(0xFF0F5C6E),
    ),
    masteryStrong: SemanticTone(
      fill: Color(0xFFE2F4EA),
      ink: Color(0xFF135D38),
      border: Color(0xFF1E7E4E),
    ),
    masteryNeedsReview: SemanticTone(
      fill: Color(0xFFFCE7D6),
      ink: Color(0xFF6E3304),
      border: Color(0xFF9A4D12),
    ),
  );

  static const AppSemanticColors dark = AppSemanticColors(
    correct: SemanticTone(
      fill: Color(0xFF143625),
      ink: Color(0xFF8CE0B2),
      border: Color(0xFF4BC486),
    ),
    warning: SemanticTone(
      fill: Color(0xFF3B2A0C),
      ink: Color(0xFFF7CE7E),
      border: Color(0xFFDDA53E),
    ),
    incorrect: SemanticTone(
      fill: Color(0xFF3E171A),
      ink: Color(0xFFF7A1A6),
      border: Color(0xFFE56A72),
    ),
    skipped: SemanticTone(
      fill: Color(0xFF232D35),
      ink: Color(0xFFC2D0DA),
      border: Color(0xFF8CA0AE),
    ),
    draft: SemanticTone(
      fill: Color(0xFF442309),
      ink: Color(0xFFF7C397),
      border: Color(0xFFD98B4C),
    ),
    fallback: SemanticTone(
      fill: Color(0xFF22304D),
      ink: Color(0xFFC7D6F5),
      border: Color(0xFF7C97D4),
    ),
    masteryNew: SemanticTone(
      fill: Color(0xFF242B30),
      ink: Color(0xFFC5D0D6),
      border: Color(0xFF89969E),
    ),
    masteryLearning: SemanticTone(
      fill: Color(0xFF202F4D),
      ink: Color(0xFFB8CCF5),
      border: Color(0xFF7C97D4),
    ),
    masteryPractising: SemanticTone(
      fill: Color(0xFF143A44),
      ink: Color(0xFF8FD6E6),
      border: Color(0xFF74C7D8),
    ),
    masteryStrong: SemanticTone(
      fill: Color(0xFF143625),
      ink: Color(0xFF8CE0B2),
      border: Color(0xFF4BC486),
    ),
    masteryNeedsReview: SemanticTone(
      fill: Color(0xFF442309),
      ink: Color(0xFFF7C397),
      border: Color(0xFFD98B4C),
    ),
  );

  static const AppSemanticColors highContrastLight = AppSemanticColors(
    correct: SemanticTone(
      fill: Color(0xFFD7F0E2),
      ink: Color(0xFF0A3D23),
      border: Color(0xFF0F5E36),
    ),
    warning: SemanticTone(
      fill: Color(0xFFFCEBC7),
      ink: Color(0xFF4A2E00),
      border: Color(0xFF7A4E00),
    ),
    incorrect: SemanticTone(
      fill: Color(0xFFFAD4D6),
      ink: Color(0xFF610C12),
      border: Color(0xFF94141D),
    ),
    skipped: SemanticTone(
      fill: Color(0xFFDCE4EB),
      ink: Color(0xFF1E2B33),
      border: Color(0xFF3B4D59),
    ),
    draft: SemanticTone(
      fill: Color(0xFFF7D7BC),
      ink: Color(0xFF3A1800),
      border: Color(0xFF6E3304),
    ),
    fallback: SemanticTone(
      fill: Color(0xFFCEDBF5),
      ink: Color(0xFF0B152B),
      border: Color(0xFF1F2E4F),
    ),
    masteryNew: SemanticTone(
      fill: Color(0xFFE1E6EA),
      ink: Color(0xFF212B30),
      border: Color(0xFF3B464D),
    ),
    masteryLearning: SemanticTone(
      fill: Color(0xFFCEDBF5),
      ink: Color(0xFF0B152B),
      border: Color(0xFF1F2E4F),
    ),
    masteryPractising: SemanticTone(
      fill: Color(0xFFBCE6F0),
      ink: Color(0xFF001D24),
      border: Color(0xFF083C49),
    ),
    masteryStrong: SemanticTone(
      fill: Color(0xFFD7F0E2),
      ink: Color(0xFF0A3D23),
      border: Color(0xFF0F5E36),
    ),
    masteryNeedsReview: SemanticTone(
      fill: Color(0xFFF7D7BC),
      ink: Color(0xFF3A1800),
      border: Color(0xFF6E3304),
    ),
  );

  static const AppSemanticColors highContrastDark = AppSemanticColors(
    correct: SemanticTone(
      fill: Color(0xFF0E301F),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFF72E0A6),
    ),
    warning: SemanticTone(
      fill: Color(0xFF382506),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFFFD88A),
    ),
    incorrect: SemanticTone(
      fill: Color(0xFF471116),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFFF9BA1),
    ),
    skipped: SemanticTone(
      fill: Color(0xFF1B242B),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFB5C7D4),
    ),
    draft: SemanticTone(
      fill: Color(0xFF4A2306),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFFFC99B),
    ),
    fallback: SemanticTone(
      fill: Color(0xFF1C2A47),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFB5CCFA),
    ),
    masteryNew: SemanticTone(
      fill: Color(0xFF1D2429),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFB5C2CA),
    ),
    masteryLearning: SemanticTone(
      fill: Color(0xFF1C2A47),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFB5CCFA),
    ),
    masteryPractising: SemanticTone(
      fill: Color(0xFF0E3B46),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFF9CE5F4),
    ),
    masteryStrong: SemanticTone(
      fill: Color(0xFF0E301F),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFF72E0A6),
    ),
    masteryNeedsReview: SemanticTone(
      fill: Color(0xFF4A2306),
      ink: Color(0xFFFFFFFF),
      border: Color(0xFFFFC99B),
    ),
  );

  SemanticTone toneForMastery(MasteryLabel label) => switch (label) {
    MasteryLabel.newItem => masteryNew,
    MasteryLabel.learning => masteryLearning,
    MasteryLabel.practising => masteryPractising,
    MasteryLabel.strong => masteryStrong,
    MasteryLabel.needsReview => masteryNeedsReview,
  };

  @override
  AppSemanticColors copyWith({
    SemanticTone? correct,
    SemanticTone? warning,
    SemanticTone? incorrect,
    SemanticTone? skipped,
    SemanticTone? draft,
    SemanticTone? fallback,
    SemanticTone? masteryNew,
    SemanticTone? masteryLearning,
    SemanticTone? masteryPractising,
    SemanticTone? masteryStrong,
    SemanticTone? masteryNeedsReview,
  }) => AppSemanticColors(
    correct: correct ?? this.correct,
    warning: warning ?? this.warning,
    incorrect: incorrect ?? this.incorrect,
    skipped: skipped ?? this.skipped,
    draft: draft ?? this.draft,
    fallback: fallback ?? this.fallback,
    masteryNew: masteryNew ?? this.masteryNew,
    masteryLearning: masteryLearning ?? this.masteryLearning,
    masteryPractising: masteryPractising ?? this.masteryPractising,
    masteryStrong: masteryStrong ?? this.masteryStrong,
    masteryNeedsReview: masteryNeedsReview ?? this.masteryNeedsReview,
  );

  @override
  AppSemanticColors lerp(AppSemanticColors? other, double t) {
    if (other == null) return this;
    return AppSemanticColors(
      correct: SemanticTone.lerp(correct, other.correct, t),
      warning: SemanticTone.lerp(warning, other.warning, t),
      incorrect: SemanticTone.lerp(incorrect, other.incorrect, t),
      skipped: SemanticTone.lerp(skipped, other.skipped, t),
      draft: SemanticTone.lerp(draft, other.draft, t),
      fallback: SemanticTone.lerp(fallback, other.fallback, t),
      masteryNew: SemanticTone.lerp(masteryNew, other.masteryNew, t),
      masteryLearning: SemanticTone.lerp(
        masteryLearning,
        other.masteryLearning,
        t,
      ),
      masteryPractising: SemanticTone.lerp(
        masteryPractising,
        other.masteryPractising,
        t,
      ),
      masteryStrong: SemanticTone.lerp(masteryStrong, other.masteryStrong, t),
      masteryNeedsReview: SemanticTone.lerp(
        masteryNeedsReview,
        other.masteryNeedsReview,
        t,
      ),
    );
  }
}
