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

  Map<String, dynamic> toJson() => <String, dynamic>{
        'user_id': userId,
        'display_name': displayName,
        'sync_status': syncStatus.dbValue,
        'downgraded_by_quiet_hours': downgradedByQuietHours,
      };

  factory DailyRecipientStatus.fromJson(Map<String, dynamic> json) {
    return DailyRecipientStatus(
      userId: json['user_id'] as String,
      displayName: (json['display_name'] as String?) ?? 'Member',
      syncStatus: RecipientSyncStatus.fromDb(
        (json['sync_status'] as String?) ?? 'pending',
      ),
      downgradedByQuietHours:
          json['downgraded_by_quiet_hours'] as bool? ?? false,
    );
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

  DailyChecklistEntry copyWith({
    String? id,
    String? label,
    bool? isCompleted,
  }) {
    return DailyChecklistEntry(
      id: id ?? this.id,
      label: label ?? this.label,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'label': label,
        'is_completed': isCompleted,
      };

  factory DailyChecklistEntry.fromJson(Map<String, dynamic> json) {
    return DailyChecklistEntry(
      id: json['id'] as String,
      label: json['label'] as String,
      isCompleted: json['is_completed'] as bool? ?? false,
    );
  }
}

@immutable
class DailyQuickReplyEntry {
  const DailyQuickReplyEntry({
    required this.senderName,
    required this.message,
  });

  final String senderName;
  final String message;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'sender_name': senderName,
        'message': message,
      };

  factory DailyQuickReplyEntry.fromJson(Map<String, dynamic> json) {
    return DailyQuickReplyEntry(
      senderName: (json['sender_name'] as String?) ?? 'Member',
      message: (json['message'] as String?) ?? '',
    );
  }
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
    this.isCompleted = false,
    this.hasRetainedVoiceClip = false,
    this.hadVoiceClipExpired = false,
    this.voiceClipLocalPath,
    this.voiceClipDurationMs,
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
  final bool isCompleted;
  final bool hasRetainedVoiceClip;
  final bool hadVoiceClipExpired;
  final String? voiceClipLocalPath;
  final int? voiceClipDurationMs;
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

  DailyViewModel copyWith({
    String? title,
    DateTime? scheduledAt,
    DailyAlarmType? alarmType,
    String? groupId,
    String? groupName,
    String? noteText,
    String? fallbackNoteText,
    bool? isEssential,
    bool? isCompleted,
    bool? hasRetainedVoiceClip,
    bool? hadVoiceClipExpired,
    String? voiceClipLocalPath,
    int? voiceClipDurationMs,
    List<DailyChecklistEntry>? checklistItems,
    List<DailyRecipientStatus>? recipients,
    DailyQuickReplyEntry? latestQuickReply,
  }) {
    return DailyViewModel(
      id: id,
      title: title ?? this.title,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      alarmType: alarmType ?? this.alarmType,
      isCreator: isCreator,
      groupId: groupId ?? this.groupId,
      groupName: groupName ?? this.groupName,
      creatorName: creatorName,
      createdByDeleted: createdByDeleted,
      noteText: noteText ?? this.noteText,
      fallbackNoteText: fallbackNoteText ?? this.fallbackNoteText,
      isEssential: isEssential ?? this.isEssential,
      isCompleted: isCompleted ?? this.isCompleted,
      hasRetainedVoiceClip: hasRetainedVoiceClip ?? this.hasRetainedVoiceClip,
      hadVoiceClipExpired: hadVoiceClipExpired ?? this.hadVoiceClipExpired,
      voiceClipLocalPath: voiceClipLocalPath ?? this.voiceClipLocalPath,
      voiceClipDurationMs: voiceClipDurationMs ?? this.voiceClipDurationMs,
      checklistItems: checklistItems ?? this.checklistItems,
      recipients: recipients ?? this.recipients,
      latestQuickReply: latestQuickReply ?? this.latestQuickReply,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'scheduled_at': scheduledAt.toUtc().toIso8601String(),
        'alarm_type': alarmType.dbValue,
        'is_creator': isCreator,
        'group_id': groupId,
        'group_name': groupName,
        'creator_name': creatorName,
        'created_by_deleted': createdByDeleted,
        'note_text': noteText,
        'fallback_note_text': fallbackNoteText,
        'is_essential': isEssential,
        'is_completed': isCompleted,
        'has_retained_voice_clip': hasRetainedVoiceClip,
        'had_voice_clip_expired': hadVoiceClipExpired,
        'voice_clip_local_path': voiceClipLocalPath,
        'voice_clip_duration_ms': voiceClipDurationMs,
        'checklist_items': checklistItems.map((e) => e.toJson()).toList(),
        'recipients': recipients.map((e) => e.toJson()).toList(),
        'latest_quick_reply': latestQuickReply?.toJson(),
      };

  factory DailyViewModel.fromJson(Map<String, dynamic> json) {
    final checklistRaw = json['checklist_items'] as List<dynamic>? ?? const [];
    final recipientsRaw = json['recipients'] as List<dynamic>? ?? const [];
    final replyRaw = json['latest_quick_reply'] as Map<String, dynamic>?;

    return DailyViewModel(
      id: json['id'] as String,
      title: json['title'] as String,
      scheduledAt: DateTime.parse(json['scheduled_at'] as String).toUtc(),
      alarmType: DailyAlarmType.fromDb(
        (json['alarm_type'] as String?) ?? 'ping',
      ),
      isCreator: json['is_creator'] as bool? ?? true,
      groupId: json['group_id'] as String?,
      groupName: json['group_name'] as String?,
      creatorName: json['creator_name'] as String?,
      createdByDeleted: json['created_by_deleted'] as bool? ?? false,
      noteText: json['note_text'] as String?,
      fallbackNoteText: json['fallback_note_text'] as String?,
      isEssential: json['is_essential'] as bool? ?? false,
      isCompleted: json['is_completed'] as bool? ?? false,
      hasRetainedVoiceClip: json['has_retained_voice_clip'] as bool? ?? false,
      hadVoiceClipExpired: json['had_voice_clip_expired'] as bool? ?? false,
      voiceClipLocalPath: json['voice_clip_local_path'] as String?,
      voiceClipDurationMs: (json['voice_clip_duration_ms'] as num?)?.toInt(),
      checklistItems: checklistRaw
          .whereType<Map<String, dynamic>>()
          .map(DailyChecklistEntry.fromJson)
          .toList(),
      recipients: recipientsRaw
          .whereType<Map<String, dynamic>>()
          .map(DailyRecipientStatus.fromJson)
          .toList(),
      latestQuickReply:
          replyRaw != null ? DailyQuickReplyEntry.fromJson(replyRaw) : null,
    );
  }
}
