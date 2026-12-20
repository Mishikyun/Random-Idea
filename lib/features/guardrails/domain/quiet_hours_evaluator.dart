/// Pure evaluator for personal Quiet Hours (ADR 0005 & Q15).
class QuietHoursEvaluator {
  const QuietHoursEvaluator._();

  static int? _toMinutes(String? hhmm) {
    if (hhmm == null || hhmm.trim().isEmpty) return null;
    final parts = hhmm.trim().split(':');
    if (parts.length < 2) return null;
    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return null;
    }
    return hour * 60 + minute;
  }

  /// Evaluates whether an incoming alert at [localHourMinute] should be downgraded.
  /// - Self-scheduled alarms (`isSelfScheduled == true`) are NEVER silenced.
  /// - Alerts from other Members inside [quietHoursStart, quietHoursEnd) are
  ///   STRICTLY downgraded even if marked Essential (zero sender bypass).
  static bool shouldDowngrade({
    required DateTime localTime,
    required String? quietHoursStart,
    required String? quietHoursEnd,
    required bool isSelfScheduled,
  }) {
    if (isSelfScheduled) return false;

    final startMin = _toMinutes(quietHoursStart);
    final endMin = _toMinutes(quietHoursEnd);
    if (startMin == null || endMin == null || startMin == endMin) {
      return false;
    }

    final targetMin = localTime.hour * 60 + localTime.minute;
    if (startMin < endMin) {
      return targetMin >= startMin && targetMin < endMin;
    }
    // Overnight wraparound (e.g., 22:30 -> 07:00)
    return targetMin >= startMin || targetMin < endMin;
  }
}
