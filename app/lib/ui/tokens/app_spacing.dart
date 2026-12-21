// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// 8dp spacing rhythm specified in `docs/ui/DESIGN.md` §2.3.
abstract final class AppSpacing {
  static const double space1 = 4;
  static const double space2 = 8;
  static const double space3 = 12;
  static const double space4 = 16;
  static const double space5 = 24;
  static const double space6 = 32;
}

/// Corner radii for calm, high-clarity bordered surfaces.
abstract final class AppRadii {
  static const double chip = 8;
  static const double card = 12;
  static const double button = 12;
  static const double sheet = 20;
  static const double pill = 20;

  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius buttonBorder = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius chipBorder = BorderRadius.all(
    Radius.circular(chip),
  );
  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
  static const BorderRadius sheetTopBorder = BorderRadius.vertical(
    top: Radius.circular(sheet),
  );
}

/// Accessibility touch-target baselines (48dp minimum).
abstract final class AppTouchTargets {
  static const double minSize = 48;
  static const double minOptionHeight = 56;
  static const double minExamChoiceHeight = 60;
  static const double minAdjacentGap = 8;
}

/// Responsive window classes for phone (`360dp`), medium (`600dp`), and
/// expanded tablet (`840dp+`).
enum WindowClass {
  compact,
  medium,
  expanded;

  static WindowClass fromWidth(double width) {
    if (width >= AppBreakpoints.expandedMin) return WindowClass.expanded;
    if (width >= AppBreakpoints.mediumMin) return WindowClass.medium;
    return WindowClass.compact;
  }

  static WindowClass of(BuildContext context) =>
      fromWidth(MediaQuery.sizeOf(context).width);
}

abstract final class AppBreakpoints {
  static const double mediumMin = 600;
  static const double expandedMin = 840;
  static const double maxFocusedContentWidth = 640;
  static const double maxExamContentWidth = 680;
}
