import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../app_database.dart';
import '../tables/domain_tables.dart';
import '../tables/sync_tables.dart';

part 'dailies_dao.g.dart';

@DriftAccessor(
  tables: [
    LocalDailies,
    LocalDailyChecklistItems,
    LocalDailyRecipientRowTable,
    LocalDailyQuickReplies,
    SyncQueue,
  ],
)
class DailiesDao extends DatabaseAccessor<AppDatabase> with _$DailiesDaoMixin {
  DailiesDao(super.db);

  static const Uuid _uuid = Uuid();

  Stream<List<LocalDailyRow>> watchDailies({String? groupIdFilter}) {
    final query = select(localDailies)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy([(t) => OrderingTerm.asc(t.scheduledAt)]);
    if (groupIdFilter != null) {
      query.where((t) => t.groupId.equals(groupIdFilter));
    }
    return query.watch();
  }

  /// Atomically commits a Daily and its recipients + sync_queue outbox entries.
  Future<void> createDailyWithOutbox({
    required LocalDailiesCompanion daily,
    required List<LocalDailyRecipientRowTableCompanion> recipients,
  }) async {
    await transaction(() async {
      await into(localDailies).insert(daily);

      final dailyId = daily.id.value;
      final idempotencyKey = daily.idempotencyKey.value;
      final createdAt = daily.createdAt.value;

      T? opt<T>(Value<T?> v) => v.present ? v.value : null;
      T valOr<T>(Value<T> v, T fallback) => v.present ? v.value : fallback;

      await into(syncQueue).insert(
        SyncQueueCompanion.insert(
          id: _uuid.v4(),
          idempotencyKey: idempotencyKey,
          entityType: 'dailies',
          entityId: dailyId,
          operation: 'INSERT',
          payload: jsonEncode(<String, dynamic>{
            'id': dailyId,
            'idempotency_key': idempotencyKey,
            'group_id': opt(daily.groupId),
            'created_by': opt(daily.createdBy),
            'title': daily.title.value,
            'scheduled_at':
                DateTime.fromMillisecondsSinceEpoch(
                  daily.scheduledAt.value,
                  isUtc: true,
                ).toIso8601String(),
            'alarm_type': valOr(daily.alarmType, 'ping'),
            'voice_clip_path': opt(daily.voiceClipPath),
            'voice_clip_duration_ms': opt(daily.voiceClipDurationMs),
            'note_text': opt(daily.noteText),
            'fallback_note_text': opt(daily.fallbackNoteText),
            'is_essential': valOr(daily.isEssential, false),
          }),
          createdAt: createdAt,
        ),
      );

      for (final recipient in recipients) {
        await into(localDailyRecipientRowTable).insert(recipient);
        await into(syncQueue).insert(
          SyncQueueCompanion.insert(
            id: _uuid.v4(),
            idempotencyKey: _uuid.v4(),
            entityType: 'daily_recipients',
            entityId: '${recipient.dailyId.value}:${recipient.userId.value}',
            operation: 'INSERT',
            payload: jsonEncode(<String, dynamic>{
              'daily_id': recipient.dailyId.value,
              'user_id': recipient.userId.value,
              'sync_status': valOr(recipient.syncStatus, 'pending'),
            }),
            createdAt: createdAt + 1,
          ),
        );
      }
    });
  }

  /// Atomically toggles a checklist item locally and enqueues an UPDATE in sync_queue.
  Future<void> toggleChecklistItem({
    required String itemId,
    required bool isCompleted,
    required String updatedBy,
    required int nowEpochMs,
  }) async {
    await transaction(() async {
      await (update(localDailyChecklistItems)
            ..where((t) => t.id.equals(itemId)))
          .write(
        LocalDailyChecklistItemsCompanion(
          isCompleted: Value(isCompleted),
          updatedBy: Value(updatedBy),
          updatedAt: Value(nowEpochMs),
        ),
      );

      await into(syncQueue).insert(
        SyncQueueCompanion.insert(
          id: _uuid.v4(),
          idempotencyKey: _uuid.v4(),
          entityType: 'daily_checklist_items',
          entityId: itemId,
          operation: 'UPDATE',
          payload: jsonEncode(<String, dynamic>{
            'id': itemId,
            'is_completed': isCompleted,
            'updated_by': updatedBy,
          }),
          createdAt: nowEpochMs,
        ),
      );
    });
  }
}
