import '../../../core/config/app_config.dart';
import '../domain/alarm_models.dart';
import 'platform_alarm_engine.dart';

/// Abstraction over the Android `alarm` plugin for unit testability.
abstract interface class AndroidAlarmBridge {
  Future<void> setExactAlarm({
    required int id,
    required DateTime dateTime,
    required String title,
    required String body,
    String? audioFilePath,
  });

  Future<void> stopAlarm(int id);
}

class AndroidAlarmEngine implements PlatformAlarmEngine {
  AndroidAlarmEngine({
    required AndroidAlarmBridge bridge,
    required String allowedAudioRoot,
  })  : _bridge = bridge,
        _allowedAudioRoot = allowedAudioRoot;

  final AndroidAlarmBridge _bridge;
  final String _allowedAudioRoot;

  @override
  AlarmEngineType get engineType => AlarmEngineType.androidExact;

  /// Deterministic positive 31-bit integer ID derived from UUID/dailyId.
  static int computeNativeAlarmId(String dailyId) {
    var hash = 0x811c9dc5;
    for (final unit in dailyId.codeUnits) {
      hash ^= unit;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    return hash == 0 ? 1 : hash;
  }

  @override
  Future<int> scheduleAlarm(ScheduledAlarmRequest request) async {
    String? validatedPath;
    if (request.audioFilePath != null) {
      validatedPath = AlarmPathValidator.validateCanonicalPath(
        request.audioFilePath!,
        allowedRoot: _allowedAudioRoot,
      );
    }
    if (request.clipDurationMs != null &&
        request.clipDurationMs! > AppConfig.maxVoiceDurationMs) {
      throw ArgumentError('Voice clip duration exceeds 15,000 ms cap');
    }

    final alarmId = computeNativeAlarmId(request.dailyId);
    await _bridge.setExactAlarm(
      id: alarmId,
      dateTime: request.scheduledAt,
      title: request.title,
      body: request.noteText ?? 'Voice alarm from ${request.senderName}',
      audioFilePath: validatedPath,
    );
    return alarmId;
  }

  @override
  Future<void> cancelAlarm({
    required String dailyId,
    required int nativeAlarmId,
  }) {
    return _bridge.stopAlarm(nativeAlarmId);
  }

  @override
  Future<int> rescheduleAllAfterBoot(
    List<ScheduledAlarmRequest> futureAlarms,
  ) async {
    var armed = 0;
    for (final req in futureAlarms) {
      await scheduleAlarm(req);
      armed++;
    }
    return armed;
  }
}
