import 'package:drift/drift.dart';

@DataClassName('LocalUserRow')
class LocalUsers extends Table {
  @override
  String get tableName => 'local_users';

  TextColumn get id => text()();
  TextColumn get displayName => text().named('display_name')();
  TextColumn get avatarUrl => text().named('avatar_url').nullable()();
  TextColumn get batteryMode =>
      text().named('battery_mode').withDefault(const Constant('normal'))();
  TextColumn get timezone =>
      text().withDefault(const Constant('UTC'))();
  TextColumn get quietHoursStart =>
      text().named('quiet_hours_start').nullable()();
  TextColumn get quietHoursEnd => text().named('quiet_hours_end').nullable()();
  TextColumn get activeDeviceId =>
      text().named('active_device_id').nullable()();
  TextColumn get activeDeviceName =>
      text().named('active_device_name').nullable()();
  TextColumn get fcmToken => text().named('fcm_token').nullable()();
  TextColumn get platform => text().nullable()();
  IntColumn get osMajorVersion =>
      integer().named('os_major_version').nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalGroupRow')
class LocalGroups extends Table {
  @override
  String get tableName => 'local_groups';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get inviteCode => text().named('invite_code').unique()();
  TextColumn get createdBy => text().named('created_by').nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalGroupMemberRow')
class LocalGroupMembers extends Table {
  @override
  String get tableName => 'local_group_members';

  TextColumn get groupId => text().named('group_id')();
  TextColumn get userId => text().named('user_id')();
  TextColumn get role => text().withDefault(const Constant('member'))();
  IntColumn get joinedAt => integer().named('joined_at')();

  @override
  Set<Column<Object>> get primaryKey => {groupId, userId};
}

@DataClassName('LocalMemberAlarmPermissionRow')
class LocalMemberAlarmPermissions extends Table {
  @override
  String get tableName => 'local_member_alarm_permissions';

  TextColumn get groupId => text().named('group_id')();
  TextColumn get senderId => text().named('sender_id')();
  TextColumn get recipientId => text().named('recipient_id')();
  BoolColumn get allowDirectAlarms =>
      boolean().named('allow_direct_alarms').withDefault(const Constant(true))();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {groupId, senderId, recipientId};
}

@DataClassName('LocalDailyRow')
class LocalDailies extends Table {
  @override
  String get tableName => 'local_dailies';

  TextColumn get id => text()();
  TextColumn get idempotencyKey => text().named('idempotency_key').unique()();
  TextColumn get groupId => text().named('group_id').nullable()();
  TextColumn get createdBy => text().named('created_by').nullable()();
  BoolColumn get createdByDeleted =>
      boolean().named('created_by_deleted').withDefault(const Constant(false))();
  TextColumn get title => text()();
  IntColumn get scheduledAt => integer().named('scheduled_at')();
  TextColumn get alarmType =>
      text().named('alarm_type').withDefault(const Constant('ping'))();
  TextColumn get voiceClipPath => text().named('voice_clip_path').nullable()();
  IntColumn get voiceClipDurationMs =>
      integer().named('voice_clip_duration_ms').nullable()();
  TextColumn get noteText => text().named('note_text').nullable()();
  TextColumn get fallbackNoteText =>
      text().named('fallback_note_text').nullable()();
  BoolColumn get isEssential =>
      boolean().named('is_essential').withDefault(const Constant(false))();
  IntColumn get deletedAt => integer().named('deleted_at').nullable()();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalDailyChecklistItemRow')
class LocalDailyChecklistItems extends Table {
  @override
  String get tableName => 'local_daily_checklist_items';

  TextColumn get id => text()();
  TextColumn get idempotencyKey => text().named('idempotency_key').unique()();
  TextColumn get dailyId => text().named('daily_id')();
  TextColumn get label => text()();
  BoolColumn get isCompleted =>
      boolean().named('is_completed').withDefault(const Constant(false))();
  IntColumn get sortOrder =>
      integer().named('sort_order').withDefault(const Constant(0))();
  TextColumn get updatedBy => text().named('updated_by').nullable()();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalDailyRecipientRow')
class LocalDailyRecipientRowTable extends Table {
  @override
  String get tableName => 'local_daily_recipients';

  TextColumn get dailyId => text().named('daily_id')();
  TextColumn get userId => text().named('user_id')();
  TextColumn get syncStatus =>
      text().named('sync_status').withDefault(const Constant('pending'))();
  BoolColumn get downgradedByQuietHours => boolean()
      .named('downgraded_by_quiet_hours')
      .withDefault(const Constant(false))();
  IntColumn get snoozeCount =>
      integer().named('snooze_count').withDefault(const Constant(0))();
  IntColumn get snoozedUntil => integer().named('snoozed_until').nullable()();
  IntColumn get syncedAt => integer().named('synced_at').nullable()();
  IntColumn get respondedAt => integer().named('responded_at').nullable()();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {dailyId, userId};
}

@DataClassName('LocalDailyQuickReplyRow')
class LocalDailyQuickReplies extends Table {
  @override
  String get tableName => 'local_daily_quick_replies';

  TextColumn get id => text()();
  TextColumn get idempotencyKey => text().named('idempotency_key').unique()();
  TextColumn get dailyId => text().named('daily_id')();
  TextColumn get senderId => text().named('sender_id').nullable()();
  TextColumn get message => text()();
  IntColumn get createdAt => integer().named('created_at')();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
