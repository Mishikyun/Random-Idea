import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';
import 'package:shared_dailies/features/alarms/engine/android_alarm_engine.dart';
import 'package:shared_dailies/features/alarms/engine/ios_alarm_engine.dart';

class _FakeAndroidBridge implements AndroidAlarmBridge {
  final List<int> setIds = <int>[];
  final List<int> stoppedIds = <int>[];

  @override
  Future<void> setExactAlarm({
    required int id,
    required DateTime dateTime,
    required String title,
    required String body,
    String? audioFilePath,
  }) async {
    setIds.add(id);
  }

  @override
  Future<void> stopAlarm(int id) async {
    stoppedIds.add(id);
  }
}

class _FakeMethodChannel implements AlarmMethodChannelClient {
  String? lastMethod;
  Map<String, dynamic>? lastArgs;

  @override
  Future<T?> invokeMethod<T>(String method, [Object? arguments]) async {
    lastMethod = method;
    lastArgs = arguments as Map<String, dynamic>?;
    return null;
  }
}

void main() {
  group('Alarm Engines & Path Validation', () {
    test('AlarmPathValidator rejects traversal and outside-root paths', () {
      expect(
        () => AlarmPathValidator.validateCanonicalPath(
          '/app/clips/../secret.m4a',
          allowedRoot: '/app/clips',
        ),
        throwsArgumentError,
      );

      expect(
        () => AlarmPathValidator.validateCanonicalPath(
          '/etc/passwd',
          allowedRoot: '/app/clips',
        ),
        throwsArgumentError,
      );

      final ok = AlarmPathValidator.validateCanonicalPath(
        '/app/clips/daily-1.m4a',
        allowedRoot: '/app/clips',
      );
      expect(ok, contains('daily-1.m4a'));
    });

    test('IosAlarmEngine branches between iOS 26+ AlarmKit and < 26 fallback',
        () async {
      final channel26 = _FakeMethodChannel();
      final engine26 = IosAlarmEngine(
        channel: channel26,
        osMajorVersion: 26,
        allowedAudioRoot: '/app/clips',
      );
      expect(engine26.engineType, AlarmEngineType.iosAlarmKit);

      await engine26.scheduleAlarm(
        ScheduledAlarmRequest(
          dailyId: 'd1',
          title: 'Wake up',
          senderName: 'Sam',
          scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
          audioFilePath: '/app/clips/d1.m4a',
          clipDurationMs: 12000,
        ),
      );
      expect(channel26.lastMethod, 'scheduleAlarm');
      expect(channel26.lastArgs?['expectedEngine'], 'ios_alarmkit');

      final channel18 = _FakeMethodChannel();
      final engine18 = IosAlarmEngine(
        channel: channel18,
        osMajorVersion: 18,
        allowedAudioRoot: '/app/clips',
      );
      expect(engine18.engineType, AlarmEngineType.iosTimeSensitiveFallback);
      await engine18.scheduleAlarm(
        ScheduledAlarmRequest(
          dailyId: 'd2',
          title: 'Wake up',
          senderName: 'Sam',
          scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
        ),
      );
      expect(
        channel18.lastArgs?['expectedEngine'],
        'ios_timesensitive_fallback',
      );
    });

    test('AndroidAlarmEngine schedules deterministically and re-registers boot',
        () async {
      final bridge = _FakeAndroidBridge();
      final engine = AndroidAlarmEngine(
        bridge: bridge,
        allowedAudioRoot: '/app/clips',
      );

      final req = ScheduledAlarmRequest(
        dailyId: 'daily-uuid-1',
        title: 'Train',
        senderName: 'Alex',
        scheduledAt: DateTime.utc(2026, 12, 21, 6, 30),
        audioFilePath: '/app/clips/daily-uuid-1.m4a',
        clipDurationMs: 10000,
      );

      final armedCount = await engine.rescheduleAllAfterBoot([req]);
      expect(armedCount, 1);
      expect(bridge.setIds.single, greaterThan(0));
      expect(
        bridge.setIds.single,
        AndroidAlarmEngine.computeNativeAlarmId('daily-uuid-1'),
      );
    });
  });
}
