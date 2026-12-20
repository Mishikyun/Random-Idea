import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;

enum AlarmEngineType {
  androidExact('android_exact'),
  iosAlarmKit('ios_alarmkit'),
  iosTimeSensitiveFallback('ios_timesensitive_fallback');

  const AlarmEngineType(this.dbValue);
  final String dbValue;
}

@immutable
class ScheduledAlarmRequest {
  const ScheduledAlarmRequest({
    required this.dailyId,
    required this.title,
    required this.senderName,
    required this.scheduledAt,
    this.groupId,
    this.noteText,
    this.fallbackNoteText,
    this.audioFilePath,
    this.clipDurationMs,
    this.snoozeCount = 0,
  });

  final String dailyId;
  final String? groupId;
  final String title;
  final String senderName;
  final String? noteText;
  final String? fallbackNoteText;
  final DateTime scheduledAt;
  final String? audioFilePath;
  final int? clipDurationMs;
  final int snoozeCount;
}

class AlarmPathValidator {
  const AlarmPathValidator._();

  /// Validates that [filePath] has no traversal segments and resides under [allowedRoot].
  static String validateCanonicalPath(
    String filePath, {
    required String allowedRoot,
  }) {
    if (filePath.trim().isEmpty || filePath.contains('..')) {
      throw ArgumentError.value(filePath, 'filePath', 'Path traversal rejected');
    }

    final normalizedRoot = p.normalize(p.absolute(allowedRoot));
    final normalizedTarget = p.normalize(p.absolute(filePath));

    if (!p.isWithin(normalizedRoot, normalizedTarget)) {
      throw ArgumentError.value(
        filePath,
        'filePath',
        'Audio path must stay within $normalizedRoot',
      );
    }
    return normalizedTarget;
  }
}
