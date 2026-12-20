import 'package:flutter/foundation.dart';

import '../../dailies/domain/daily_view_model.dart';
import '../../guardrails/domain/quiet_hours_evaluator.dart';
import '../domain/alarm_models.dart';
import '../engine/platform_alarm_engine.dart';

enum RelayAction { upsert, cancel }

@immutable
class AlarmRelayPayload {
  const AlarmRelayPayload({
    required this.action,
    required this.dailyId,
    required this.createdBy,
    required this.alarmType,
    required this.scheduledAt,
    required this.title,
    required this.senderName,
    this.groupId,
    this.noteText,
    this.fallbackNoteText,
    this.voiceClipPath,
    this.signedClipUrl,
    this.isEssential = false,
  });

  final RelayAction action;
  final String dailyId;
  final String? groupId;
  final String createdBy;
  final DailyAlarmType alarmType;
  final DateTime scheduledAt;
  final String title;
  final String senderName;
  final String? noteText;
  final String? fallbackNoteText;
  final String? voiceClipPath;
  final String? signedClipUrl;
  final bool isEssential;
}

@immutable
class RecipientGuardrailContext {
  const RecipientGuardrailContext({
    required this.currentUserId,
    required this.allowDirectAlarms,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.existingNativeAlarmId,
  });

  final String currentUserId;
  final bool allowDirectAlarms;
  final String? quietHoursStart;
  final String? quietHoursEnd;
  final int? existingNativeAlarmId;
}

abstract interface class RelayNotificationGateway {
  Future<void> showApprovalRequiredNotification({
    required String dailyId,
    required String title,
    required String senderName,
  });

  Future<void> showQuietHoursSilentNotification({
    required String dailyId,
    required String title,
    required String? noteText,
  });
}

abstract interface class RecipientStatusSink {
  Future<void> updateRecipientStatus({
    required String dailyId,
    required String userId,
    required RecipientSyncStatus status,
    required bool downgradedByQuietHours,
    int? nativeAlarmId,
    DateTime? scheduledAt,
    String? alarmEngineDbValue,
  });
}

typedef ClipCacheFetcher = Future<String> Function({
  required String dailyId,
  required String remotePath,
  required String signedUrl,
  required DateTime scheduledAt,
  String? groupId,
});

/// Coordinates self-recipient local arming and incoming FCM alarm relay decisions.
class LocalAlarmScheduler {
  LocalAlarmScheduler({
    required PlatformAlarmEngine alarmEngine,
    required RelayNotificationGateway notifications,
    required RecipientStatusSink statusSink,
    required ClipCacheFetcher cacheClip,
    DateTime Function(DateTime utcTime)? toRecipientLocalTime,
  })  : _alarmEngine = alarmEngine,
        _notifications = notifications,
        _statusSink = statusSink,
        _cacheClip = cacheClip,
        _toRecipientLocalTime =
            toRecipientLocalTime ?? ((utc) => utc.toLocal());

  final PlatformAlarmEngine _alarmEngine;
  final RelayNotificationGateway _notifications;
  final RecipientStatusSink _statusSink;
  final ClipCacheFetcher _cacheClip;
  final DateTime Function(DateTime utcTime) _toRecipientLocalTime;

  /// Fast path for Personal Dailies and creator self-recipient Shared Dailies (no FCM).
  Future<int> scheduleSelfAlarm({
    required String userId,
    required ScheduledAlarmRequest request,
  }) async {
    final nativeId = await _alarmEngine.scheduleAlarm(request);
    await _statusSink.updateRecipientStatus(
      dailyId: request.dailyId,
      userId: userId,
      status: RecipientSyncStatus.synced,
      downgradedByQuietHours: false,
      nativeAlarmId: nativeId,
      scheduledAt: request.scheduledAt,
      alarmEngineDbValue: _alarmEngine.engineType.dbValue,
    );
    return nativeId;
  }

  /// Processes a remote FCM/APNs alarm relay payload on the recipient device.
  Future<RecipientSyncStatus> processRelayMessage({
    required AlarmRelayPayload payload,
    required RecipientGuardrailContext guardrails,
  }) async {
    // Cancel stale or deleted alarm first
    if (payload.action == RelayAction.cancel ||
        payload.alarmType == DailyAlarmType.silent) {
      if (guardrails.existingNativeAlarmId != null) {
        await _alarmEngine.cancelAlarm(
          dailyId: payload.dailyId,
          nativeAlarmId: guardrails.existingNativeAlarmId!,
        );
      }
      return RecipientSyncStatus.synced;
    }

    if (guardrails.existingNativeAlarmId != null) {
      await _alarmEngine.cancelAlarm(
        dailyId: payload.dailyId,
        nativeAlarmId: guardrails.existingNativeAlarmId!,
      );
    }

    final isSelfScheduled = payload.createdBy == guardrails.currentUserId;

    // 1. Per-sender Alarm Permission check
    if (!isSelfScheduled && !guardrails.allowDirectAlarms) {
      await _statusSink.updateRecipientStatus(
        dailyId: payload.dailyId,
        userId: guardrails.currentUserId,
        status: RecipientSyncStatus.awaitingApproval,
        downgradedByQuietHours: false,
      );
      await _notifications.showApprovalRequiredNotification(
        dailyId: payload.dailyId,
        title: payload.title,
        senderName: payload.senderName,
      );
      return RecipientSyncStatus.awaitingApproval;
    }

    // 2. Strict Quiet Hours check (ADR 0005: no Essential bypass; Q15: self exempt)
    final recipientLocalTime = _toRecipientLocalTime(payload.scheduledAt);
    final inQuietHours = QuietHoursEvaluator.shouldDowngrade(
      localTime: recipientLocalTime,
      quietHoursStart: guardrails.quietHoursStart,
      quietHoursEnd: guardrails.quietHoursEnd,
      isSelfScheduled: isSelfScheduled,
    );

    if (inQuietHours) {
      await _statusSink.updateRecipientStatus(
        dailyId: payload.dailyId,
        userId: guardrails.currentUserId,
        status: RecipientSyncStatus.synced,
        downgradedByQuietHours: true,
      );
      await _notifications.showQuietHoursSilentNotification(
        dailyId: payload.dailyId,
        title: payload.title,
        noteText: payload.noteText,
      );
      return RecipientSyncStatus.synced;
    }

    // 3. Cache voice clip locally (fallback to bundled chime on download failure)
    String? localAudioPath;
    if (payload.alarmType == DailyAlarmType.voiceAlarm &&
        payload.voiceClipPath != null &&
        payload.signedClipUrl != null &&
        payload.signedClipUrl!.isNotEmpty) {
      try {
        localAudioPath = await _cacheClip(
          dailyId: payload.dailyId,
          remotePath: payload.voiceClipPath!,
          signedUrl: payload.signedClipUrl!,
          scheduledAt: payload.scheduledAt,
          groupId: payload.groupId,
        );
      } catch (_) {
        localAudioPath = null; // Chime fallback so alarm never silently fails
      }
    }

    // 4. Arm native OS alarm and confirm delivery
    final nativeId = await _alarmEngine.scheduleAlarm(
      ScheduledAlarmRequest(
        dailyId: payload.dailyId,
        groupId: payload.groupId,
        title: payload.title,
        senderName: payload.senderName,
        noteText: payload.noteText,
        fallbackNoteText: payload.fallbackNoteText,
        scheduledAt: payload.scheduledAt,
        audioFilePath: localAudioPath,
      ),
    );

    await _statusSink.updateRecipientStatus(
      dailyId: payload.dailyId,
      userId: guardrails.currentUserId,
      status: RecipientSyncStatus.synced,
      downgradedByQuietHours: false,
      nativeAlarmId: nativeId,
      scheduledAt: payload.scheduledAt,
      alarmEngineDbValue: _alarmEngine.engineType.dbValue,
    );

    return RecipientSyncStatus.synced;
  }
}
