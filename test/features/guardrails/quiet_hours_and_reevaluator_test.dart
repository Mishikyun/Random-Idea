import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/features/alarms/application/local_alarm_scheduler.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';
import 'package:shared_dailies/features/alarms/engine/platform_alarm_engine.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/guardrails/application/alarm_guardrail_reevaluator.dart';

class _FakeEngine implements PlatformAlarmEngine {
  final List<String> scheduledIds = <String>[];
  final List<int> cancelledIds = <int>[];

  @override
  AlarmEngineType get engineType => AlarmEngineType.androidExact;

  @override
  Future<void> cancelAlarm({
    required String dailyId,
    required int nativeAlarmId,
  }) async {
    cancelledIds.add(nativeAlarmId);
  }

  @override
  Future<int> rescheduleAllAfterBoot(
    List<ScheduledAlarmRequest> futureAlarms,
  ) async =>
      0;

  @override
  Future<int> scheduleAlarm(ScheduledAlarmRequest request) async {
    scheduledIds.add(request.dailyId);
    return 777;
  }
}

class _FakeSink implements RecipientStatusSink {
  final Map<String, bool> downgradedById = <String, bool>{};

  @override
  Future<void> updateRecipientStatus({
    required String dailyId,
    required String userId,
    required RecipientSyncStatus status,
    required bool downgradedByQuietHours,
    int? nativeAlarmId,
    DateTime? scheduledAt,
    String? alarmEngineDbValue,
  }) async {
    downgradedById[dailyId] = downgradedByQuietHours;
  }
}

class _FakeNotifier implements RelayNotificationGateway {
  int quietSilents = 0;

  @override
  Future<void> showApprovalRequiredNotification({
    required String dailyId,
    required String title,
    required String senderName,
  }) async {}

  @override
  Future<void> showQuietHoursSilentNotification({
    required String dailyId,
    required String title,
    required String? noteText,
  }) async {
    quietSilents++;
  }
}

void main() {
  group('AlarmGuardrailReevaluator', () {
    test('reconcileFutureAlarms downgrades newly covered and rearms uncovered',
        () async {
      final engine = _FakeEngine();
      final sink = _FakeSink();
      final notifier = _FakeNotifier();
      final now = DateTime.utc(2026, 12, 20, 20, 0);

      final reevaluator = AlarmGuardrailReevaluator(
        alarmEngine: engine,
        statusSink: sink,
        notifications: notifier,
        toRecipientLocalTime: (utc) => utc,
        nowProvider: () => now,
      );

      final result = await reevaluator.reconcileFutureAlarms(
        currentUserId: 'me',
        quietHoursStart: '22:00',
        quietHoursEnd: '07:00',
        futureAlarms: [
          // Incoming alarm at 23:00 -> now inside 22:00..07:00 -> downgrade
          TrackedFutureAlarm(
            dailyId: 'd-in-qh',
            createdBy: 'partner',
            title: 'Late ping',
            senderName: 'Sam',
            scheduledAt: DateTime.utc(2026, 12, 20, 23, 0),
            currentlyArmed: true,
            downgradedByQuietHours: false,
            nativeAlarmId: 10,
          ),
          // Self-scheduled alarm at 23:30 -> stays armed!
          TrackedFutureAlarm(
            dailyId: 'd-self',
            createdBy: 'me',
            title: 'My own alarm',
            senderName: 'Me',
            scheduledAt: DateTime.utc(2026, 12, 20, 23, 30),
            currentlyArmed: true,
            downgradedByQuietHours: false,
            nativeAlarmId: 11,
          ),
          // Previously downgraded alarm at 07:30 -> now outside Quiet Hours -> re-arm!
          TrackedFutureAlarm(
            dailyId: 'd-uncovered',
            createdBy: 'partner',
            title: 'Morning coffee',
            senderName: 'Sam',
            scheduledAt: DateTime.utc(2026, 12, 21, 7, 30),
            currentlyArmed: false,
            downgradedByQuietHours: true,
          ),
        ],
      );

      expect(result.downgradedCount, 1);
      expect(result.rearmedCount, 1);
      expect(engine.cancelledIds, [10]);
      expect(engine.scheduledIds, ['d-uncovered']);
      expect(sink.downgradedById['d-in-qh'], isTrue);
      expect(sink.downgradedById['d-uncovered'], isFalse);
      expect(notifier.quietSilents, 1);
    });

    test('teardownSupersededDeviceAlarms cancels all armed local alarms',
        () async {
      final engine = _FakeEngine();
      final reevaluator = AlarmGuardrailReevaluator(
        alarmEngine: engine,
        statusSink: _FakeSink(),
        notifications: _FakeNotifier(),
      );

      final count = await reevaluator.teardownSupersededDeviceAlarms([
        TrackedFutureAlarm(
          dailyId: 'd1',
          createdBy: 'partner',
          title: 'Wake',
          senderName: 'Sam',
          scheduledAt: DateTime.utc(2026, 12, 21, 7, 0),
          currentlyArmed: true,
          downgradedByQuietHours: false,
          nativeAlarmId: 501,
        ),
      ]);

      expect(count, 1);
      expect(engine.cancelledIds, [501]);
    });
  });
}
