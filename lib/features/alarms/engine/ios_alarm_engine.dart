import 'package:flutter/services.dart';

import '../../../core/config/app_config.dart';
import '../domain/alarm_models.dart';
import 'android_alarm_engine.dart';
import 'platform_alarm_engine.dart';

abstract interface class AlarmMethodChannelClient {
  Future<T?> invokeMethod<T>(String method, [Object? arguments]);
}

class FlutterAlarmMethodChannelClient implements AlarmMethodChannelClient {
  FlutterAlarmMethodChannelClient({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(AppConfig.alarmKitChannel);

  final MethodChannel _channel;

  @override
  Future<T?> invokeMethod<T>(String method, [Object? arguments]) =>
      _channel.invokeMethod<T>(method, arguments);
}

class IosAlarmEngine implements PlatformAlarmEngine {
  IosAlarmEngine({
    required AlarmMethodChannelClient channel,
    required int osMajorVersion,
    required String allowedAudioRoot,
  })  : _channel = channel,
        _osMajorVersion = osMajorVersion,
        _allowedAudioRoot = allowedAudioRoot;

  final AlarmMethodChannelClient _channel;
  final int _osMajorVersion;
  final String _allowedAudioRoot;

  @override
  AlarmEngineType get engineType => _osMajorVersion >= 26
      ? AlarmEngineType.iosAlarmKit
      : AlarmEngineType.iosTimeSensitiveFallback;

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

    await _channel.invokeMethod<Map<Object?, Object?>>(
      'scheduleAlarm',
      <String, dynamic>{
        'dailyId': request.dailyId,
        'title': request.title,
        'senderName': request.senderName,
        'noteText': request.noteText,
        'scheduledAtMs': request.scheduledAt.toUtc().millisecondsSinceEpoch.toDouble(),
        'audioFilePath': validatedPath,
        'expectedEngine': engineType.dbValue,
      },
    );

    return AndroidAlarmEngine.computeNativeAlarmId(request.dailyId);
  }

  @override
  Future<void> cancelAlarm({
    required String dailyId,
    required int nativeAlarmId,
  }) async {
    await _channel.invokeMethod<bool>(
      'cancelAlarm',
      <String, dynamic>{'dailyId': dailyId},
    );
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
