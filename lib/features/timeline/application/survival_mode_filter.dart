import '../../auth/domain/user_profile.dart';
import '../../dailies/domain/daily_view_model.dart';

/// Pure Survival Mode helpers (visual/fallback-only per ADR 0004).
class SurvivalModeFilter {
  const SurvivalModeFilter._();

  static bool isDimmedInSurvival(DailyViewModel daily, BatteryMode mode) {
    return mode == BatteryMode.survival && !daily.isEssential;
  }

  static String? effectiveNote(DailyViewModel daily, BatteryMode mode) {
    if (mode == BatteryMode.survival &&
        daily.fallbackNoteText != null &&
        daily.fallbackNoteText!.trim().isNotEmpty) {
      return daily.fallbackNoteText;
    }
    return daily.noteText;
  }
}
