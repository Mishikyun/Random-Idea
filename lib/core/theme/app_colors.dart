import 'package:material_ui/material_ui.dart';

/// Semantic Warm & Tactile color tokens from docs/DESIGN.md (WCAG 2.2 AA verified).
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.bgCanvas,
    required this.bgSurface,
    required this.bgSurfaceElevated,
    required this.textPrimary,
    required this.textSecondary,
    required this.borderHairline,
    required this.borderControl,
    required this.accentPrimary,
    required this.accentPrimaryOn,
    required this.statusSynced,
    required this.statusWarning,
    required this.statusDanger,
    required this.batteryFullSend,
    required this.batteryNormal,
    required this.batterySurvival,
    required this.alarmScrim,
  });

  final Color bgCanvas;
  final Color bgSurface;
  final Color bgSurfaceElevated;
  final Color textPrimary;
  final Color textSecondary;
  final Color borderHairline;
  final Color borderControl;
  final Color accentPrimary;
  final Color accentPrimaryOn;
  final Color statusSynced;
  final Color statusWarning;
  final Color statusDanger;
  final Color batteryFullSend;
  final Color batteryNormal;
  final Color batterySurvival;
  final Color alarmScrim;

  static const AppColors light = AppColors(
    bgCanvas: Color(0xFFFAF7F2),
    bgSurface: Color(0xFFFFFFFF),
    bgSurfaceElevated: Color(0xFFF3EDE3),
    textPrimary: Color(0xFF1F1B18),
    textSecondary: Color(0xFF635B53),
    borderHairline: Color(0xFFE6DED2),
    borderControl: Color(0xFF8C8177),
    accentPrimary: Color(0xFFB44821),
    accentPrimaryOn: Color(0xFFFFFFFF),
    statusSynced: Color(0xFF287051),
    statusWarning: Color(0xFF9E5914),
    statusDanger: Color(0xFFC23B3B),
    batteryFullSend: Color(0xFF287051),
    batteryNormal: Color(0xFF9A5D12),
    batterySurvival: Color(0xFF6D5B8E),
    alarmScrim: Color(0xFF161412),
  );

  static const AppColors dark = AppColors(
    bgCanvas: Color(0xFF161412),
    bgSurface: Color(0xFF211E1B),
    bgSurfaceElevated: Color(0xFF2B2723),
    textPrimary: Color(0xFFF5EFE8),
    textSecondary: Color(0xFFB8AEA3),
    borderHairline: Color(0xFF36302B),
    borderControl: Color(0xFF7A7269),
    accentPrimary: Color(0xFFE87D55),
    accentPrimaryOn: Color(0xFF161412),
    statusSynced: Color(0xFF52B788),
    statusWarning: Color(0xFFE09F3E),
    statusDanger: Color(0xFFE56B6F),
    batteryFullSend: Color(0xFF52B788),
    batteryNormal: Color(0xFFE09F3E),
    batterySurvival: Color(0xFFA594C9),
    alarmScrim: Color(0xFF12100E),
  );

  @override
  AppColors copyWith({
    Color? bgCanvas,
    Color? bgSurface,
    Color? bgSurfaceElevated,
    Color? textPrimary,
    Color? textSecondary,
    Color? borderHairline,
    Color? borderControl,
    Color? accentPrimary,
    Color? accentPrimaryOn,
    Color? statusSynced,
    Color? statusWarning,
    Color? statusDanger,
    Color? batteryFullSend,
    Color? batteryNormal,
    Color? batterySurvival,
    Color? alarmScrim,
  }) {
    return AppColors(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      bgSurface: bgSurface ?? this.bgSurface,
      bgSurfaceElevated: bgSurfaceElevated ?? this.bgSurfaceElevated,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      borderHairline: borderHairline ?? this.borderHairline,
      borderControl: borderControl ?? this.borderControl,
      accentPrimary: accentPrimary ?? this.accentPrimary,
      accentPrimaryOn: accentPrimaryOn ?? this.accentPrimaryOn,
      statusSynced: statusSynced ?? this.statusSynced,
      statusWarning: statusWarning ?? this.statusWarning,
      statusDanger: statusDanger ?? this.statusDanger,
      batteryFullSend: batteryFullSend ?? this.batteryFullSend,
      batteryNormal: batteryNormal ?? this.batteryNormal,
      batterySurvival: batterySurvival ?? this.batterySurvival,
      alarmScrim: alarmScrim ?? this.alarmScrim,
    );
  }

  @override
  AppColors lerp(covariant ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) return this;
    return AppColors(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t)!,
      bgSurfaceElevated:
          Color.lerp(bgSurfaceElevated, other.bgSurfaceElevated, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      borderHairline: Color.lerp(borderHairline, other.borderHairline, t)!,
      borderControl: Color.lerp(borderControl, other.borderControl, t)!,
      accentPrimary: Color.lerp(accentPrimary, other.accentPrimary, t)!,
      accentPrimaryOn: Color.lerp(accentPrimaryOn, other.accentPrimaryOn, t)!,
      statusSynced: Color.lerp(statusSynced, other.statusSynced, t)!,
      statusWarning: Color.lerp(statusWarning, other.statusWarning, t)!,
      statusDanger: Color.lerp(statusDanger, other.statusDanger, t)!,
      batteryFullSend: Color.lerp(batteryFullSend, other.batteryFullSend, t)!,
      batteryNormal: Color.lerp(batteryNormal, other.batteryNormal, t)!,
      batterySurvival: Color.lerp(batterySurvival, other.batterySurvival, t)!,
      alarmScrim: Color.lerp(alarmScrim, other.alarmScrim, t)!,
    );
  }
}
