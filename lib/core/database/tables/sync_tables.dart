import 'package:drift/drift.dart';

@DataClassName('SyncQueueRow')
class SyncQueue extends Table {
  @override
  String get tableName => 'sync_queue';

  TextColumn get id => text()();
  TextColumn get idempotencyKey => text().named('idempotency_key').unique()();
  TextColumn get entityType => text().named('entity_type')();
  TextColumn get entityId => text().named('entity_id')();
  TextColumn get operation => text()();
  TextColumn get payload => text()();
  IntColumn get createdAt => integer().named('created_at')();
  TextColumn get status =>
      text().withDefault(const Constant('pending'))();
  IntColumn get retryCount =>
      integer().named('retry_count').withDefault(const Constant(0))();
  IntColumn get nextRetryAt => integer().named('next_retry_at').nullable()();
  TextColumn get lastError => text().named('last_error').nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

@DataClassName('LocalVoiceClipRow')
class LocalVoiceClips extends Table {
  @override
  String get tableName => 'local_voice_clips';

  TextColumn get dailyId => text().named('daily_id')();
  TextColumn get groupId => text().named('group_id').nullable()();
  TextColumn get remotePath => text().named('remote_path')();
  TextColumn get localFilePath => text().named('local_file_path')();
  TextColumn get iosCafPath => text().named('ios_caf_path').nullable()();
  TextColumn get sha256 => text()();
  IntColumn get sizeBytes => integer().named('size_bytes')();
  IntColumn get downloadedAt => integer().named('downloaded_at')();
  IntColumn get expiresAt => integer().named('expires_at')();

  @override
  Set<Column<Object>> get primaryKey => {dailyId};
}

@DataClassName('LocalScheduledAlarmRow')
class LocalScheduledAlarms extends Table {
  @override
  String get tableName => 'local_scheduled_alarms';

  TextColumn get dailyId => text().named('daily_id')();
  TextColumn get groupId => text().named('group_id').nullable()();
  IntColumn get nativeAlarmId => integer().named('native_alarm_id')();
  IntColumn get scheduledAt => integer().named('scheduled_at')();
  TextColumn get alarmEngine => text().named('alarm_engine')();
  IntColumn get snoozeCount =>
      integer().named('snooze_count').withDefault(const Constant(0))();
  TextColumn get status => text()();
  IntColumn get updatedAt => integer().named('updated_at')();

  @override
  Set<Column<Object>> get primaryKey => {dailyId};
}
