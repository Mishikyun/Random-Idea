import 'package:material_ui/material_ui.dart';

/// Motion & spacing tokens from docs/DESIGN.md.
/// Curves use strong ease-out; ease-in is banned.
@immutable
class AppMotion extends ThemeExtension<AppMotion> {
  const AppMotion({
    required this.pressDuration,
    required this.transitionDuration,
    required this.easeOutCurve,
    required this.pressScale,
    required this.enterScale,
  });

  final Duration pressDuration;
  final Duration transitionDuration;
  final Curve easeOutCurve;
  final double pressScale;
  final double enterScale;

  static const AppMotion standard = AppMotion(
    pressDuration: Duration(milliseconds: 80),
    transitionDuration: Duration(milliseconds: 200),
    easeOutCurve: Cubic(0.23, 1.0, 0.32, 1.0),
    pressScale: 0.97,
    enterScale: 0.95,
  );

  @override
  AppMotion copyWith({
    Duration? pressDuration,
    Duration? transitionDuration,
    Curve? easeOutCurve,
    double? pressScale,
    double? enterScale,
  }) {
    return AppMotion(
      pressDuration: pressDuration ?? this.pressDuration,
      transitionDuration: transitionDuration ?? this.transitionDuration,
      easeOutCurve: easeOutCurve ?? this.easeOutCurve,
      pressScale: pressScale ?? this.pressScale,
      enterScale: enterScale ?? this.enterScale,
    );
  }

  @override
  AppMotion lerp(covariant ThemeExtension<AppMotion>? other, double t) {
    if (other is! AppMotion) return this;
    return this;
  }
}

class AppSpacing {
  const AppSpacing._();

  static const double s1 = 4;
  static const double s2 = 8;
  static const double s3 = 12;
  static const double s4 = 16;
  static const double s5 = 20;
  static const double s6 = 24;
  static const double s8 = 32;

  static const double radiusMd = 12;
  static const double radiusLg = 16;
  static const double radiusXl = 24;
  static const double minTouchTarget = 44;
}
