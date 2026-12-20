import 'package:flutter/foundation.dart';

enum DailyAlarmType {
  silent('silent', 'Silent'),
  ping('ping', 'Ping'),
  voiceAlarm('voice_alarm', 'Voice Alarm');

  const DailyAlarmType(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static DailyAlarmType fromDb(String value) {
    return DailyAlarmType.values.firstWhere(
      (type) => type.dbValue == value,
      orElse: () => DailyAlarmType.ping,
    );
  }
}

enum RecipientSyncStatus {
  pending('pending', 'Waiting for connection...'),
  awaitingApproval('awaiting_approval', 'Pending approval'),
  synced('synced', 'Synced to their phone ✓'),
  missed('missed', 'Missed'),
  dismissed('dismissed', 'Dismissed ✓'),
  declined('declined', 'Declined');

  const RecipientSyncStatus(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static RecipientSyncStatus fromDb(String value) {
    return RecipientSyncStatus.values.firstWhere(
      (status) => status.dbValue == value,
      orElse: () => RecipientSyncStatus.pending,
    );
  }
}

@immutable
class DailyRecipientStatus {
  const DailyRecipientStatus({
    required this.userId,
    required this.displayName,
    required this.syncStatus,
    this.downgradedByQuietHours = false,
  });

  final String userId;
  final String displayName;
  final RecipientSyncStatus syncStatus;
  final bool downgradedByQuietHours;

  String get displayLabel {
    if (syncStatus == RecipientSyncStatus.synced && downgradedByQuietHours) {
      return 'Quiet Hours (Silent)';
    }
    return syncStatus.label;
  }
}

@immutable
class DailyChecklistEntry {
  const DailyChecklistEntry({
    required this.id,
    required this.label,
    required this.isCompleted,
  });

  final String id;
  final String label;
  final bool isCompleted;
}

@immutable
class DailyQuickReplyEntry {
  const DailyQuickReplyEntry({
    required this.senderName,
    required this.message,
  });

  final String senderName;
  final String message;
}

@immutable
class DailyViewModel {
  const DailyViewModel({
    required this.id,
    required this.title,
    required this.scheduledAt,
    required this.alarmType,
    required this.isCreator,
    this.groupId,
    this.groupName,
    this.creatorName,
    this.createdByDeleted = false,
    this.noteText,
    this.fallbackNoteText,
    this.isEssential = false,
    this.hasRetainedVoiceClip = false,
    this.hadVoiceClipExpired = false,
    this.checklistItems = const <DailyChecklistEntry>[],
    this.recipients = const <DailyRecipientStatus>[],
    this.latestQuickReply,
  });

  final String id;
  final String title;
  final DateTime scheduledAt;
  final DailyAlarmType alarmType;
  final bool isCreator;
  final String? groupId;
  final String? groupName;
  final String? creatorName;
  final bool createdByDeleted;
  final String? noteText;
  final String? fallbackNoteText;
  final bool isEssential;
  final bool hasRetainedVoiceClip;
  final bool hadVoiceClipExpired;
  final List<DailyChecklistEntry> checklistItems;
  final List<DailyRecipientStatus> recipients;
  final DailyQuickReplyEntry? latestQuickReply;

  bool get isPersonal => groupId == null;

  String get effectiveCreatorLabel =>
      createdByDeleted ? 'Former Member' : (creatorName ?? 'Member');

  String get scopeLabel => isPersonal ? 'Personal' : (groupName ?? 'Group');

  String? get deliverySummaryLabel {
    if (recipients.isEmpty) return null;
    if (recipients.length == 1) {
      return recipients.first.displayLabel;
    }
    final syncedCount = recipients
        .where(
          (r) =>
              r.syncStatus == RecipientSyncStatus.synced ||
              r.syncStatus == RecipientSyncStatus.dismissed,
        )
        .length;
    return '$syncedCount/${recipients.length} synced ✓';
  }
}
