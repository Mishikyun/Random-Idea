import 'package:flutter/foundation.dart';

import '../../alarms/application/local_alarm_scheduler.dart';
import '../../alarms/domain/alarm_models.dart';
import '../../alarms/engine/platform_alarm_engine.dart';
import '../../dailies/domain/daily_view_model.dart';
import '../domain/quiet_hours_evaluator.dart';

@immutable
class TrackedFutureAlarm {
  const TrackedFutureAlarm({
    required this.dailyId,
    required this.createdBy,
    required this.title,
    required this.senderName,
    required this.scheduledAt,
    required this.currentlyArmed,
    required this.downgradedByQuietHours,
    this.groupId,
    this.nativeAlarmId,
    this.noteText,
    this.fallbackNoteText,
    this.localAudioPath,
  });

  final String dailyId;
  final String? groupId;
  final String createdBy;
  final String title;
  final String senderName;
  final DateTime scheduledAt;
  final bool currentlyArmed;
  final bool downgradedByQuietHours;
  final int? nativeAlarmId;
  final String? noteText;
  final String? fallbackNoteText;
  final String? localAudioPath;
}

@immutable
class ReevaluationSummary {
  const ReevaluationSummary({
    required this.downgradedCount,
    required this.rearmedCount,
  });

  final int downgradedCount;
  final int rearmedCount;
}

/// Immediately re-evaluates locally scheduled future alarms when Quiet Hours
/// change or OS timezone drifts, and tears down alarms when Active Device switches.
class AlarmGuardrailReevaluator {
  AlarmGuardrailReevaluator({
    required PlatformAlarmEngine alarmEngine,
    required RecipientStatusSink statusSink,
    required RelayNotificationGateway notifications,
    DateTime Function(DateTime utcTime)? toRecipientLocalTime,
    DateTime Function()? nowProvider,
  })  : _alarmEngine = alarmEngine,
        _statusSink = statusSink,
        _notifications = notifications,
        _toRecipientLocalTime =
            toRecipientLocalTime ?? ((utc) => utc.toLocal()),
        _nowProvider = nowProvider ?? DateTime.now;

  final PlatformAlarmEngine _alarmEngine;
  final RecipientStatusSink _statusSink;
  final RelayNotificationGateway _notifications;
  final DateTime Function(DateTime utcTime) _toRecipientLocalTime;
  final DateTime Function() _nowProvider;

  Future<ReevaluationSummary> reconcileFutureAlarms({
    required String currentUserId,
    required List<TrackedFutureAlarm> futureAlarms,
    required String? quietHoursStart,
    required String? quietHoursEnd,
  }) async {
    final nowUtc = _nowProvider().toUtc();
    var downgraded = 0;
    var rearmed = 0;

    for (final alarm in futureAlarms) {
      if (alarm.scheduledAt.toUtc().isBefore(nowUtc)) continue;

      final isSelfScheduled = alarm.createdBy == currentUserId;
      final localTime = _toRecipientLocalTime(alarm.scheduledAt);
      final shouldDowngrade = QuietHoursEvaluator.shouldDowngrade(
        localTime: localTime,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
        isSelfScheduled: isSelfScheduled,
      );

      if (shouldDowngrade && alarm.currentlyArmed) {
        if (alarm.nativeAlarmId != null) {
          await _alarmEngine.cancelAlarm(
            dailyId: alarm.dailyId,
            nativeAlarmId: alarm.nativeAlarmId!,
          );
        }
        await _statusSink.updateRecipientStatus(
          dailyId: alarm.dailyId,
          userId: currentUserId,
          status: RecipientSyncStatus.synced,
          downgradedByQuietHours: true,
        );
        await _notifications.showQuietHoursSilentNotification(
          dailyId: alarm.dailyId,
          title: alarm.title,
          noteText: alarm.noteText,
        );
        downgraded++;
      } else if (!shouldDowngrade && alarm.downgradedByQuietHours) {
        final nativeId = await _alarmEngine.scheduleAlarm(
          ScheduledAlarmRequest(
            dailyId: alarm.dailyId,
            groupId: alarm.groupId,
            title: alarm.title,
            senderName: alarm.senderName,
            noteText: alarm.noteText,
            fallbackNoteText: alarm.fallbackNoteText,
            scheduledAt: alarm.scheduledAt,
            audioFilePath: alarm.localAudioPath,
          ),
        );
        await _statusSink.updateRecipientStatus(
          dailyId: alarm.dailyId,
          userId: currentUserId,
          status: RecipientSyncStatus.synced,
          downgradedByQuietHours: false,
          nativeAlarmId: nativeId,
          scheduledAt: alarm.scheduledAt,
          alarmEngineDbValue: _alarmEngine.engineType.dbValue,
        );
        rearmed++;
      }
    }

    return ReevaluationSummary(
      downgradedCount: downgraded,
      rearmedCount: rearmed,
    );
  }

  /// Cancels all armed local alarms when another phone becomes Active Alarm Device (ADR 0003).
  Future<int> teardownSupersededDeviceAlarms(
    List<TrackedFutureAlarm> localAlarms,
  ) async {
    var cancelled = 0;
    for (final alarm in localAlarms) {
      if (alarm.currentlyArmed && alarm.nativeAlarmId != null) {
        await _alarmEngine.cancelAlarm(
          dailyId: alarm.dailyId,
          nativeAlarmId: alarm.nativeAlarmId!,
        );
        cancelled++;
      }
    }
    return cancelled;
  }
}
