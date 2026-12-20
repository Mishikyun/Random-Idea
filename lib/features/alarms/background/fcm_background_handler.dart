import '../../dailies/domain/daily_view_model.dart';
import '../application/local_alarm_scheduler.dart';

/// Parses silent high-priority FCM/APNs data payloads into typed relay requests.
class FcmRelayPayloadParser {
  const FcmRelayPayloadParser._();

  static AlarmRelayPayload? tryParse(Map<String, dynamic> data) {
    if (data['mode'] != 'alarm_relay') return null;

    final dailyId = data['daily_id'] as String?;
    final createdBy = data['created_by'] as String?;
    final scheduledAtRaw = data['scheduled_at'] as String?;
    if (dailyId == null ||
        dailyId.isEmpty ||
        createdBy == null ||
        scheduledAtRaw == null) {
      return null;
    }

    final scheduledAt = DateTime.tryParse(scheduledAtRaw);
    if (scheduledAt == null) return null;

    final action =
        data['action'] == 'cancel' ? RelayAction.cancel : RelayAction.upsert;

    return AlarmRelayPayload(
      action: action,
      dailyId: dailyId,
      groupId: (data['group_id'] as String?)?.isEmpty == true
          ? null
          : data['group_id'] as String?,
      createdBy: createdBy,
      alarmType: DailyAlarmType.fromDb((data['alarm_type'] as String?) ?? 'ping'),
      scheduledAt: scheduledAt.toUtc(),
      title: (data['title'] as String?) ?? 'Shared Daily',
      senderName: (data['sender_name'] as String?) ?? 'Group Member',
      noteText: data['note_text'] as String?,
      voiceClipPath: (data['voice_clip_path'] as String?)?.isEmpty == true
          ? null
          : data['voice_clip_path'] as String?,
      signedClipUrl: (data['signed_clip_url'] as String?)?.isEmpty == true
          ? null
          : data['signed_clip_url'] as String?,
      isEssential: data['is_essential'] == 'true',
    );
  }
}

/// Top-level entry point registered with FirebaseMessaging.onBackgroundMessage.
@pragma('vm:entry-point')
Future<void> sharedDailiesFcmBackgroundHandler(
  Map<String, dynamic> messageData, {
  Future<void> Function(AlarmRelayPayload payload)? onAlarmRelay,
}) async {
  final payload = FcmRelayPayloadParser.tryParse(messageData);
  if (payload != null && onAlarmRelay != null) {
    await onAlarmRelay(payload);
  }
}
