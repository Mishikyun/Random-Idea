import 'package:drift/drift.dart';

import 'daos/dailies_dao.dart';
import 'daos/sync_queue_dao.dart';
import 'tables/domain_tables.dart';
import 'tables/sync_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    LocalUsers,
    LocalGroups,
    LocalGroupMembers,
    LocalMemberAlarmPermissions,
    LocalDailies,
    LocalDailyChecklistItems,
    LocalDailyRecipientRowTable,
    LocalDailyQuickReplies,
    SyncQueue,
    LocalVoiceClips,
    LocalScheduledAlarms,
  ],
  daos: [DailiesDao, SyncQueueDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;
}
