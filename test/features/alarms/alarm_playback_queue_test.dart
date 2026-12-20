import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/features/alarms/application/alarm_playback_controller.dart';
import 'package:shared_dailies/features/alarms/application/alarm_playback_queue.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';

class _FakeAudioDriver implements AlarmAudioDriver {
  final List<String?> played = <String?>[];
  int stopCalls = 0;

  @override
  Future<void> playChimeThenLoopClip(String? localAudioPath) async {
    played.add(localAudioPath);
  }

  @override
  Future<void> stop() async {
    stopCalls++;
  }
}

void main() {
  group('AlarmPlaybackQueue & AlarmPlaybackController', () {
    test('queues same-minute overlapping alarms FIFO and deduplicates dailyId',
        () async {
      final driver = _FakeAudioDriver();
      final queue = AlarmPlaybackQueue();
      final dismissed = <String>[];
      final controller = AlarmPlaybackController(
        audioDriver: driver,
        queue: queue,
        onDismissed: (id) async => dismissed.add(id),
      );
      addTearDown(controller.dispose);

      final a1 = ScheduledAlarmRequest(
        dailyId: 'd1',
        title: 'First',
        senderName: 'Sam',
        scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
        audioFilePath: '/clips/d1.m4a',
      );
      final a2 = ScheduledAlarmRequest(
        dailyId: 'd2',
        title: 'Second',
        senderName: 'Alex',
        scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
        audioFilePath: '/clips/d2.m4a',
      );

      await controller.triggerAlarm(a1);
      await controller.triggerAlarm(a1); // duplicate ignored
      await controller.triggerAlarm(a2);

      expect(controller.activeAlarm?.dailyId, 'd1');
      expect(controller.queuedCount, 1);
      expect(driver.played, ['/clips/d1.m4a']);

      await controller.dismiss();
      expect(dismissed, ['d1']);
      expect(controller.activeAlarm?.dailyId, 'd2');
      expect(controller.queuedCount, 0);
      expect(driver.played, ['/clips/d1.m4a', '/clips/d2.m4a']);
    });

    test('60s ring timeout stops audio, marks missed, and advances queue',
        () async {
      final driver = _FakeAudioDriver();
      final queue = AlarmPlaybackQueue();
      final missed = <String>[];
      final controller = AlarmPlaybackController(
        audioDriver: driver,
        queue: queue,
        ringTimeout: const Duration(milliseconds: 30),
        onMissed: (id) async => missed.add(id),
      );
      addTearDown(controller.dispose);

      await controller.triggerAlarm(
        ScheduledAlarmRequest(
          dailyId: 'd-miss',
          title: 'Missed me',
          senderName: 'Sam',
          scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
        ),
      );

      await Future<void>.delayed(const Duration(milliseconds: 80));

      expect(missed, ['d-miss']);
      expect(driver.stopCalls, 1);
      expect(controller.activeAlarm, isNull);
    });

    test('enforces max 3 snoozes of 10m each', () async {
      final driver = _FakeAudioDriver();
      final queue = AlarmPlaybackQueue();
      AlarmSnoozeResult? lastSnooze;
      final now = DateTime.utc(2026, 12, 21, 7, 0);

      final controller = AlarmPlaybackController(
        audioDriver: driver,
        queue: queue,
        nowProvider: () => now,
        onSnoozeScheduled: (res) async => lastSnooze = res,
      );
      addTearDown(controller.dispose);

      await controller.triggerAlarm(
        ScheduledAlarmRequest(
          dailyId: 'd-snooze',
          title: 'Wake',
          senderName: 'Sam',
          scheduledAt: now,
          snoozeCount: 2,
        ),
      );

      expect(controller.canSnooze, isTrue);
      final res = await controller.snooze();
      expect(res?.newSnoozeCount, 3);
      expect(lastSnooze?.snoozedUntil, now.add(const Duration(minutes: 10)));

      // Re-trigger at snoozeCount == 3 -> snooze blocked
      await controller.triggerAlarm(
        ScheduledAlarmRequest(
          dailyId: 'd-snooze',
          title: 'Wake',
          senderName: 'Sam',
          scheduledAt: now,
          snoozeCount: 3,
        ),
      );
      expect(controller.canSnooze, isFalse);
      expect(await controller.snooze(), isNull);
    });
  });
}
