import 'package:material_ui/material_ui.dart';

/// Typography scale from docs/DESIGN.md.
/// Uses bundled/system fallbacks cleanly without runtime font network requests.
@immutable
class AppTypography extends ThemeExtension<AppTypography> {
  const AppTypography({
    required this.alarmHeadline,
    required this.screenTitle,
    required this.cardTitle,
    required this.bodyLarge,
    required this.bodyBase,
    required this.timeTabular,
    required this.labelBadge,
  });

  final TextStyle alarmHeadline;
  final TextStyle screenTitle;
  final TextStyle cardTitle;
  final TextStyle bodyLarge;
  final TextStyle bodyBase;
  final TextStyle timeTabular;
  final TextStyle labelBadge;

  static const List<String> _displayFallback = ['Inter', 'sans-serif'];
  static const List<String> _bodyFallback = ['sans-serif'];

  factory AppTypography.fromColors({
    required Color textPrimary,
    required Color textSecondary,
  }) {
    return AppTypography(
      alarmHeadline: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontFamilyFallback: _displayFallback,
        fontSize: 32,
        height: 38 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.64,
        color: textPrimary,
      ),
      screenTitle: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontFamilyFallback: _displayFallback,
        fontSize: 24,
        height: 30 / 24,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.48,
        color: textPrimary,
      ),
      cardTitle: TextStyle(
        fontFamily: 'Plus Jakarta Sans',
        fontFamilyFallback: _displayFallback,
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.18,
        color: textPrimary,
      ),
      bodyLarge: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _bodyFallback,
        fontSize: 18,
        height: 27 / 18,
        fontWeight: FontWeight.w400,
        color: textPrimary,
      ),
      bodyBase: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _bodyFallback,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: textPrimary,
      ),
      timeTabular: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _bodyFallback,
        fontSize: 15,
        height: 20 / 15,
        fontWeight: FontWeight.w600,
        fontFeatures: const [FontFeature.tabularFigures()],
        color: textPrimary,
      ),
      labelBadge: TextStyle(
        fontFamily: 'Inter',
        fontFamilyFallback: _bodyFallback,
        fontSize: 13,
        height: 18 / 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.13,
        color: textSecondary,
      ),
    );
  }

  @override
  AppTypography copyWith({
    TextStyle? alarmHeadline,
    TextStyle? screenTitle,
    TextStyle? cardTitle,
    TextStyle? bodyLarge,
    TextStyle? bodyBase,
    TextStyle? timeTabular,
    TextStyle? labelBadge,
  }) {
    return AppTypography(
      alarmHeadline: alarmHeadline ?? this.alarmHeadline,
      screenTitle: screenTitle ?? this.screenTitle,
      cardTitle: cardTitle ?? this.cardTitle,
      bodyLarge: bodyLarge ?? this.bodyLarge,
      bodyBase: bodyBase ?? this.bodyBase,
      timeTabular: timeTabular ?? this.timeTabular,
      labelBadge: labelBadge ?? this.labelBadge,
    );
  }

  @override
  AppTypography lerp(covariant ThemeExtension<AppTypography>? other, double t) {
    if (other is! AppTypography) return this;
    return AppTypography(
      alarmHeadline: TextStyle.lerp(alarmHeadline, other.alarmHeadline, t)!,
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      bodyLarge: TextStyle.lerp(bodyLarge, other.bodyLarge, t)!,
      bodyBase: TextStyle.lerp(bodyBase, other.bodyBase, t)!,
      timeTabular: TextStyle.lerp(timeTabular, other.timeTabular, t)!,
      labelBadge: TextStyle.lerp(labelBadge, other.labelBadge, t)!,
    );
  }
}
