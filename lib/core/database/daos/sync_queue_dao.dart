import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/sync_tables.dart';

part 'sync_queue_dao.g.dart';

@DriftAccessor(tables: [SyncQueue, LocalVoiceClips, LocalScheduledAlarms])
class SyncQueueDao extends DatabaseAccessor<AppDatabase>
    with _$SyncQueueDaoMixin {
  SyncQueueDao(super.db);

  Future<void> enqueue(SyncQueueCompanion entry) {
    return into(syncQueue).insert(entry, mode: InsertMode.insertOrIgnore);
  }

  Future<List<SyncQueueRow>> getPendingDue(int nowEpochMs, {int limit = 50}) {
    return (select(syncQueue)
          ..where((t) =>
              t.status.isIn(const ['pending', 'failed']) &
              (t.nextRetryAt.isNull() |
                  t.nextRetryAt.isSmallerOrEqualValue(nowEpochMs)))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<List<SyncQueueRow>> getAllUnsyncedOrdered({int limit = 100}) {
    return (select(syncQueue)
          ..where((t) => t.status.isIn(const ['pending', 'failed', 'syncing']))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)])
          ..limit(limit))
        .get();
  }

  Future<void> markSyncing(String id) {
    return (update(syncQueue)..where((t) => t.id.equals(id)))
        .write(const SyncQueueCompanion(status: Value('syncing')));
  }

  Future<void> markSynced(String id) {
    return (update(syncQueue)..where((t) => t.id.equals(id)))
        .write(const SyncQueueCompanion(
      status: Value('synced'),
      lastError: Value(null),
    ));
  }

  Future<void> markRetryFailed({
    required String id,
    required int retryCount,
    required int nextRetryAtEpochMs,
    required String error,
  }) {
    return (update(syncQueue)..where((t) => t.id.equals(id))).write(
      SyncQueueCompanion(
        status: const Value('failed'),
        retryCount: Value(retryCount),
        nextRetryAt: Value(nextRetryAtEpochMs),
        lastError: Value(error),
      ),
    );
  }

  Future<List<LocalVoiceClipRow>> getExpiredVoiceClips(int nowEpochMs) {
    return (select(localVoiceClips)
          ..where((t) => t.expiresAt.isSmallerThanValue(nowEpochMs)))
        .get();
  }

  Future<List<LocalVoiceClipRow>> getClipsForGroup(String groupId) {
    return (select(localVoiceClips)..where((t) => t.groupId.equals(groupId)))
        .get();
  }

  Future<void> deleteClipsByIds(List<String> dailyIds) {
    if (dailyIds.isEmpty) return Future<void>.value();
    return (delete(localVoiceClips)..where((t) => t.dailyId.isIn(dailyIds)))
        .go();
  }

  Future<List<LocalScheduledAlarmRow>> getAlarmsForGroup(String groupId) {
    return (select(localScheduledAlarms)
          ..where((t) => t.groupId.equals(groupId)))
        .get();
  }

  Future<void> deleteAlarmsForGroup(String groupId) {
    return (delete(localScheduledAlarms)
          ..where((t) => t.groupId.equals(groupId)))
        .go();
  }
}
