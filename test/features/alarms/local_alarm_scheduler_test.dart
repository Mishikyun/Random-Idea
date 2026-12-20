import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/features/alarms/application/local_alarm_scheduler.dart';
import 'package:shared_dailies/features/alarms/background/fcm_background_handler.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';
import 'package:shared_dailies/features/alarms/engine/platform_alarm_engine.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';

class _FakeAlarmEngine implements PlatformAlarmEngine {
  final List<ScheduledAlarmRequest> scheduled = <ScheduledAlarmRequest>[];
  final List<int> cancelled = <int>[];

  @override
  AlarmEngineType get engineType => AlarmEngineType.androidExact;

  @override
  Future<void> cancelAlarm({
    required String dailyId,
    required int nativeAlarmId,
  }) async {
    cancelled.add(nativeAlarmId);
  }

  @override
  Future<int> rescheduleAllAfterBoot(
    List<ScheduledAlarmRequest> futureAlarms,
  ) async =>
      0;

  @override
  Future<int> scheduleAlarm(ScheduledAlarmRequest request) async {
    scheduled.add(request);
    return 101;
  }
}

class _FakeNotifications implements RelayNotificationGateway {
  int approvals = 0;
  int quietSilents = 0;

  @override
  Future<void> showApprovalRequiredNotification({
    required String dailyId,
    required String title,
    required String senderName,
  }) async {
    approvals++;
  }

  @override
  Future<void> showQuietHoursSilentNotification({
    required String dailyId,
    required String title,
    required String? noteText,
  }) async {
    quietSilents++;
  }
}

class _RecordingStatusSink implements RecipientStatusSink {
  RecipientSyncStatus? lastStatus;
  bool? lastDowngraded;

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
    lastStatus = status;
    lastDowngraded = downgradedByQuietHours;
  }
}

void main() {
  group('LocalAlarmScheduler & FcmRelayPayloadParser', () {
    late _FakeAlarmEngine engine;
    late _FakeNotifications notifications;
    late _RecordingStatusSink sink;

    setUp(() {
      engine = _FakeAlarmEngine();
      notifications = _FakeNotifications();
      sink = _RecordingStatusSink();
    });

    LocalAlarmScheduler makeScheduler({bool failDownload = false}) {
      return LocalAlarmScheduler(
        alarmEngine: engine,
        notifications: notifications,
        statusSink: sink,
        toRecipientLocalTime: (utc) => utc,
        cacheClip: ({
          required dailyId,
          required remotePath,
          required signedUrl,
          required scheduledAt,
          groupId,
        }) async {
          if (failDownload) throw Exception('403 or timeout');
          return '/app/clips/$dailyId.m4a';
        },
      );
    }

    test('scheduleSelfAlarm bypasses FCM and arms locally as synced', () async {
      final scheduler = makeScheduler();
      final nativeId = await scheduler.scheduleSelfAlarm(
        userId: 'u1',
        request: ScheduledAlarmRequest(
          dailyId: 'd-self',
          title: 'Self wake',
          senderName: 'Me',
          scheduledAt: DateTime.utc(2026, 12, 21, 23, 30),
        ),
      );

      expect(nativeId, 101);
      expect(engine.scheduled, hasLength(1));
      expect(sink.lastStatus, RecipientSyncStatus.synced);
      expect(sink.lastDowngraded, isFalse);
    });

    test('non-direct sender enters awaitingApproval and cancels prior alarm',
        () async {
      final scheduler = makeScheduler();
      final status = await scheduler.processRelayMessage(
        payload: AlarmRelayPayload(
          action: RelayAction.upsert,
          dailyId: 'd1',
          groupId: 'g1',
          createdBy: 'sender-1',
          alarmType: DailyAlarmType.voiceAlarm,
          scheduledAt: DateTime.utc(2026, 12, 21, 9, 0),
          title: 'Coffee',
          senderName: 'Sam',
        ),
        guardrails: const RecipientGuardrailContext(
          currentUserId: 'recipient-1',
          allowDirectAlarms: false,
          existingNativeAlarmId: 55,
        ),
      );

      expect(engine.cancelled, [55]);
      expect(status, RecipientSyncStatus.awaitingApproval);
      expect(notifications.approvals, 1);
      expect(engine.scheduled, isEmpty);
    });

    test('Quiet Hours strictly downgrades even Essential shared alarms, but exempts self',
        () async {
      final scheduler = makeScheduler();

      // Incoming Essential alarm at 23:30 inside 22:30 -> 07:00 Quiet Hours -> downgraded
      final sharedStatus = await scheduler.processRelayMessage(
        payload: AlarmRelayPayload(
          action: RelayAction.upsert,
          dailyId: 'd-qh',
          groupId: 'g1',
          createdBy: 'sender-1',
          alarmType: DailyAlarmType.voiceAlarm,
          scheduledAt: DateTime.utc(2026, 12, 21, 23, 30),
          title: 'Flight',
          senderName: 'Sam',
          isEssential: true,
        ),
        guardrails: const RecipientGuardrailContext(
          currentUserId: 'recipient-1',
          allowDirectAlarms: true,
          quietHoursStart: '22:30',
          quietHoursEnd: '07:00',
        ),
      );

      expect(sharedStatus, RecipientSyncStatus.synced);
      expect(sink.lastDowngraded, isTrue);
      expect(notifications.quietSilents, 1);
      expect(engine.scheduled, isEmpty);

      // Self-scheduled alarm at 23:30 inside same Quiet Hours -> still arms!
      await scheduler.processRelayMessage(
        payload: AlarmRelayPayload(
          action: RelayAction.upsert,
          dailyId: 'd-self-qh',
          createdBy: 'recipient-1',
          alarmType: DailyAlarmType.ping,
          scheduledAt: DateTime.utc(2026, 12, 21, 23, 30),
          title: 'Own reminder',
          senderName: 'Me',
        ),
        guardrails: const RecipientGuardrailContext(
          currentUserId: 'recipient-1',
          allowDirectAlarms: true,
          quietHoursStart: '22:30',
          quietHoursEnd: '07:00',
        ),
      );

      expect(engine.scheduled, hasLength(1));
      expect(sink.lastDowngraded, isFalse);
    });

    test('audio download failure falls back to chime so alarm still schedules',
        () async {
      final scheduler = makeScheduler(failDownload: true);
      final parsed = FcmRelayPayloadParser.tryParse(<String, dynamic>{
        'mode': 'alarm_relay',
        'action': 'upsert',
        'daily_id': 'd-fallback',
        'group_id': 'g1',
        'created_by': 'sender-1',
        'alarm_type': 'voice_alarm',
        'scheduled_at': '2026-12-21T08:00:00Z',
        'voice_clip_path': 'g1/d-fallback/a.m4a',
        'signed_clip_url': 'https://signed.example/a',
      })!;

      final status = await scheduler.processRelayMessage(
        payload: parsed,
        guardrails: const RecipientGuardrailContext(
          currentUserId: 'recipient-1',
          allowDirectAlarms: true,
        ),
      );

      expect(status, RecipientSyncStatus.synced);
      expect(engine.scheduled.single.audioFilePath, isNull);
    });
  });
}
