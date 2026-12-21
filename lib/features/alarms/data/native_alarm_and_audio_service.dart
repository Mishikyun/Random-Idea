import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Abstraction for arming/canceling real OS alarms and checking notification launches.
abstract interface class NativeAlarmService {
  Future<void> scheduleAlarm({
    required int id,
    required DateTime scheduledAt,
    required String dailyId,
    required String title,
    required String body,
    String? audioPath,
  });

  Future<void> cancelAlarm(int id);
  Future<String?> consumeLaunchAlarmDailyId();
}

class MethodChannelNativeAlarmService implements NativeAlarmService {
  const MethodChannelNativeAlarmService({
    MethodChannel channel = const MethodChannel('com.shareddailies/alarms'),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<void> scheduleAlarm({
    required int id,
    required DateTime scheduledAt,
    required String dailyId,
    required String title,
    required String body,
    String? audioPath,
  }) async {
    try {
      await _channel.invokeMethod<void>('scheduleAlarm', <String, dynamic>{
        'id': id,
        'triggerAtMs': scheduledAt.toUtc().millisecondsSinceEpoch,
        'dailyId': dailyId,
        'title': title,
        'body': body,
        'audioPath': audioPath,
      });
    } on MissingPluginException {
      // Safe no-op in widget tests / non-Android runtimes.
    } on PlatformException {
      // Best-effort native scheduling.
    }
  }

  @override
  Future<void> cancelAlarm(int id) async {
    try {
      await _channel.invokeMethod<void>('cancelAlarm', <String, dynamic>{
        'id': id,
      });
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Ignore missing platform handlers.
    }
  }

  @override
  Future<String?> consumeLaunchAlarmDailyId() async {
    try {
      return await _channel.invokeMethod<String>('consumeLaunchAlarmDailyId');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }
}

@immutable
class RecordedVoiceClip {
  const RecordedVoiceClip({
    required this.filePath,
    required this.durationMs,
  });

  final String filePath;
  final int durationMs;
}

/// Abstraction over native voice clip recording & playback.
abstract interface class NativeVoiceAudioService {
  Future<bool> startRecording();
  Future<RecordedVoiceClip?> stopRecording();
  Future<void> cancelRecording(String? filePath);
  Future<void> playFile(String filePath);
  Future<void> stopPlayback();
}

class MethodChannelNativeVoiceAudioService implements NativeVoiceAudioService {
  const MethodChannelNativeVoiceAudioService({
    MethodChannel channel = const MethodChannel('com.shareddailies/audio'),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<bool> startRecording() async {
    try {
      final ok = await _channel.invokeMethod<bool>('startRecording');
      return ok == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<RecordedVoiceClip?> stopRecording() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'stopRecording',
      );
      if (result == null) return null;
      final path = result['path'] as String?;
      final durationMs = (result['durationMs'] as num?)?.toInt();
      if (path == null || durationMs == null) return null;
      return RecordedVoiceClip(filePath: path, durationMs: durationMs);
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  @override
  Future<void> cancelRecording(String? filePath) async {
    try {
      await _channel.invokeMethod<void>('cancelRecording', <String, dynamic>{
        'path': filePath,
      });
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Safe ignore.
    }
  }

  @override
  Future<void> playFile(String filePath) async {
    try {
      await _channel.invokeMethod<void>('playFile', <String, dynamic>{
        'path': filePath,
      });
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Safe ignore.
    }
  }

  @override
  Future<void> stopPlayback() async {
    try {
      await _channel.invokeMethod<void>('stopPlayback');
    } on MissingPluginException {
      // Safe no-op in tests.
    } on PlatformException {
      // Safe ignore.
    }
  }
}
