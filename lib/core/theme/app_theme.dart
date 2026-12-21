import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'app_motion.dart';
import 'app_typography.dart';

class AppTheme {
  const AppTheme._();

  static ThemeData light() => _build(Brightness.light, AppColors.light);

  static ThemeData dark() => _build(Brightness.dark, AppColors.dark);

  static ThemeData _build(Brightness brightness, AppColors colors) {
    final typography = AppTypography.fromColors(
      textPrimary: colors.textPrimary,
      textSecondary: colors.textSecondary,
    );

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accentPrimary,
      onPrimary: colors.accentPrimaryOn,
      secondary: colors.batterySurvival,
      onSecondary: colors.accentPrimaryOn,
      error: colors.statusDanger,
      onError: brightness == Brightness.dark ? colors.bgCanvas : Colors.white,
      surface: colors.bgSurface,
      onSurface: colors.textPrimary,
      outline: colors.borderControl,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.bgCanvas,
      dividerColor: colors.borderHairline,
      appBarTheme: AppBarTheme(
        backgroundColor: colors.bgCanvas,
        foregroundColor: colors.textPrimary,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: colors.bgSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
          side: BorderSide(color: colors.borderHairline),
        ),
      ),
      textTheme: TextTheme(
        headlineMedium: typography.screenTitle,
        titleMedium: typography.cardTitle,
        bodyLarge: typography.bodyLarge,
        bodyMedium: typography.bodyBase,
        labelMedium: typography.labelBadge,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.bgSurfaceElevated,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.borderControl),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.borderControl),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
          borderSide: BorderSide(color: colors.accentPrimary, width: 1.5),
        ),
      ),
      extensions: <ThemeExtension<dynamic>>[
        colors,
        typography,
        AppMotion.standard,
      ],
    );
  }
}

extension AppThemeX on BuildContext {
  AppColors get appColors => Theme.of(this).extension<AppColors>()!;
  AppTypography get appTypography =>
      Theme.of(this).extension<AppTypography>()!;
  AppMotion get appMotion => Theme.of(this).extension<AppMotion>()!;
}
