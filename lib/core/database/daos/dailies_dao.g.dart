// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dailies_dao.dart';

// ignore_for_file: type=lint
mixin _$DailiesDaoMixin on DatabaseAccessor<AppDatabase> {
  $LocalDailiesTable get localDailies => attachedDatabase.localDailies;
  $LocalDailyChecklistItemsTable get localDailyChecklistItems =>
      attachedDatabase.localDailyChecklistItems;
  $LocalDailyRecipientRowTableTable get localDailyRecipientRowTable =>
      attachedDatabase.localDailyRecipientRowTable;
  $LocalDailyQuickRepliesTable get localDailyQuickReplies =>
      attachedDatabase.localDailyQuickReplies;
  $SyncQueueTable get syncQueue => attachedDatabase.syncQueue;
  DailiesDaoManager get managers => DailiesDaoManager(this);
}

class DailiesDaoManager {
  final _$DailiesDaoMixin _db;
  DailiesDaoManager(this._db);
  $$LocalDailiesTableTableManager get localDailies =>
      $$LocalDailiesTableTableManager(_db.attachedDatabase, _db.localDailies);
  $$LocalDailyChecklistItemsTableTableManager get localDailyChecklistItems =>
      $$LocalDailyChecklistItemsTableTableManager(
        _db.attachedDatabase,
        _db.localDailyChecklistItems,
      );
  $$LocalDailyRecipientRowTableTableTableManager
  get localDailyRecipientRowTable =>
      $$LocalDailyRecipientRowTableTableTableManager(
        _db.attachedDatabase,
        _db.localDailyRecipientRowTable,
      );
  $$LocalDailyQuickRepliesTableTableManager get localDailyQuickReplies =>
      $$LocalDailyQuickRepliesTableTableManager(
        _db.attachedDatabase,
        _db.localDailyQuickReplies,
      );
  $$SyncQueueTableTableManager get syncQueue =>
      $$SyncQueueTableTableManager(_db.attachedDatabase, _db.syncQueue);
}
