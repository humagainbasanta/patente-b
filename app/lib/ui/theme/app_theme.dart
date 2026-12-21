// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_motion.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Material 3 theme factory for Patente Italiano (`docs/ui/DESIGN.md` §2).
abstract final class AppTheme {
  static ThemeData light({
    Locale? locale,
    bool isExpanded = false,
    bool reduceMotion = false,
  }) => _build(
    colorScheme: AppColorPalettes.light,
    semanticColors: AppSemanticColors.light,
    locale: locale,
    isExpanded: isExpanded,
    reduceMotion: reduceMotion,
  );

  static ThemeData dark({
    Locale? locale,
    bool isExpanded = false,
    bool reduceMotion = false,
  }) => _build(
    colorScheme: AppColorPalettes.dark,
    semanticColors: AppSemanticColors.dark,
    locale: locale,
    isExpanded: isExpanded,
    reduceMotion: reduceMotion,
  );

  static ThemeData highContrastLight({
    Locale? locale,
    bool isExpanded = false,
    bool reduceMotion = false,
  }) => _build(
    colorScheme: AppColorPalettes.highContrastLight,
    semanticColors: AppSemanticColors.highContrastLight,
    locale: locale,
    isExpanded: isExpanded,
    reduceMotion: reduceMotion,
  );

  static ThemeData highContrastDark({
    Locale? locale,
    bool isExpanded = false,
    bool reduceMotion = false,
  }) => _build(
    colorScheme: AppColorPalettes.highContrastDark,
    semanticColors: AppSemanticColors.highContrastDark,
    locale: locale,
    isExpanded: isExpanded,
    reduceMotion: reduceMotion,
  );

  static ThemeData _build({
    required ColorScheme colorScheme,
    required AppSemanticColors semanticColors,
    required Locale? locale,
    required bool isExpanded,
    required bool reduceMotion,
  }) {
    final typography = AppTypography.create(
      onSurface: colorScheme.onSurface,
      onSurfaceVariant: colorScheme.onSurfaceVariant,
      isExpanded: isExpanded,
      isDevanagari: AppTypography.isDevanagariLocale(locale),
    );
    final motion = AppMotion(reduceMotionOverride: reduceMotion);
    final textTheme = typography.toMaterialTextTheme();

    final buttonPadding = const EdgeInsets.symmetric(
      horizontal: AppSpacing.space4,
      vertical: AppSpacing.space3,
    );
    final minButtonSize = const Size(
      AppTouchTargets.minSize,
      AppTouchTargets.minSize,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: typography.title,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainerLow,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.cardBorder,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: minButtonSize,
          padding: buttonPadding,
          textStyle: typography.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: minButtonSize,
          padding: buttonPadding,
          textStyle: typography.labelLarge,
          side: BorderSide(color: colorScheme.outline),
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: minButtonSize,
          padding: buttonPadding,
          textStyle: typography.labelLarge,
          shape: const RoundedRectangleBorder(
            borderRadius: AppRadii.buttonBorder,
          ),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: minButtonSize),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space4,
          vertical: AppSpacing.space3,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.cardBorder,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardBorder,
          borderSide: BorderSide(color: colorScheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.cardBorder,
          borderSide: BorderSide(color: colorScheme.primary, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.chipBorder,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
        labelStyle: typography.caption.copyWith(color: colorScheme.onSurface),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space2,
          vertical: AppSpacing.space1,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.sheetTopBorder,
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected
                ? colorScheme.onPrimaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return typography.caption.copyWith(
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        indicatorColor: colorScheme.primaryContainer,
        selectedIconTheme: IconThemeData(color: colorScheme.onPrimaryContainer),
        unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
        selectedLabelTextStyle: typography.caption.copyWith(
          fontWeight: FontWeight.w600,
          color: colorScheme.onSurface,
        ),
        unselectedLabelTextStyle: typography.caption.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      pageTransitionsTheme: reduceMotion
          ? const PageTransitionsTheme(
              builders: {
                TargetPlatform.android: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.iOS: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.macOS: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.linux: _NoAnimationPageTransitionsBuilder(),
                TargetPlatform.windows: _NoAnimationPageTransitionsBuilder(),
              },
            )
          : const PageTransitionsTheme(),
      extensions: [semanticColors, typography, motion],
    );
  }
}

class _NoAnimationPageTransitionsBuilder extends PageTransitionsBuilder {
  const _NoAnimationPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}

/// Convenient accessors for Patente Italiano theme extensions.
extension AppThemeContext on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;

  AppTypography get appTypography =>
      Theme.of(this).extension<AppTypography>() ??
      AppTypography.create(
        onSurface: Theme.of(this).colorScheme.onSurface,
        onSurfaceVariant: Theme.of(this).colorScheme.onSurfaceVariant,
      );

  AppMotion get appMotion =>
      Theme.of(this).extension<AppMotion>() ?? const AppMotion();
}
