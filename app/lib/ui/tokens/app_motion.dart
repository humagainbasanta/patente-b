// ignore: deprecated_member_use
import 'package:flutter/material.dart';

/// Calm motion tokens that honour both system `disableAnimations` and an
/// in-app "Reduce motion" override (`docs/ui/DESIGN.md` §2.3).
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    this.standard = const Duration(milliseconds: 200),
    this.quick = const Duration(milliseconds: 150),
    this.curve = Curves.easeOutCubic,
    this.reduceMotionOverride = false,
  });

  final Duration standard;
  final Duration quick;
  final Curve curve;
  final bool reduceMotionOverride;

  bool shouldReduceMotion(BuildContext context) =>
      reduceMotionOverride || MediaQuery.disableAnimationsOf(context);

  Duration effectiveDuration(BuildContext context, Duration base) =>
      shouldReduceMotion(context) ? Duration.zero : base;

  @override
  AppMotion copyWith({
    Duration? standard,
    Duration? quick,
    Curve? curve,
    bool? reduceMotionOverride,
  }) => AppMotion(
    standard: standard ?? this.standard,
    quick: quick ?? this.quick,
    curve: curve ?? this.curve,
    reduceMotionOverride: reduceMotionOverride ?? this.reduceMotionOverride,
  );

  @override
  AppMotion lerp(AppMotion? other, double t) {
    if (other == null) return this;
    return t < 0.5 ? this : other;
  }
}
