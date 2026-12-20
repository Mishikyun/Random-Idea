import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/database/app_database.dart';

void main() {
  group('Outbox Atomic Transaction', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('createDailyWithOutbox writes daily, recipient, and sync_queue atomically',
        () async {
      final nowMs = DateTime.utc(2026, 12, 21, 7, 0).millisecondsSinceEpoch;

      await db.dailiesDao.createDailyWithOutbox(
        daily: LocalDailiesCompanion.insert(
          id: 'daily-1',
          idempotencyKey: 'idem-daily-1',
          groupId: const Value(null),
          createdBy: const Value('user-1'),
          title: 'Morning stretch',
          scheduledAt: nowMs,
          alarmType: const Value('ping'),
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
        recipients: [
          LocalDailyRecipientRowTableCompanion.insert(
            dailyId: 'daily-1',
            userId: 'user-1',
            syncStatus: const Value('synced'),
            updatedAt: nowMs,
          ),
        ],
      );

      final dailies = await db.select(db.localDailies).get();
      final outbox = await db.syncQueueDao.getPendingDue(nowMs + 10);

      expect(dailies, hasLength(1));
      expect(dailies.first.title, 'Morning stretch');
      expect(outbox, hasLength(2));
      expect(outbox.map((e) => e.entityType),
          containsAll(<String>['dailies', 'daily_recipients']));
    });

    test('duplicate idempotencyKey rolls back entire transaction cleanly',
        () async {
      final nowMs = DateTime.utc(2026, 12, 21, 8, 0).millisecondsSinceEpoch;

      await db.dailiesDao.createDailyWithOutbox(
        daily: LocalDailiesCompanion.insert(
          id: 'daily-1',
          idempotencyKey: 'shared-idem-key',
          title: 'First',
          scheduledAt: nowMs,
          createdAt: nowMs,
          updatedAt: nowMs,
        ),
        recipients: const [],
      );

      await expectLater(
        () => db.dailiesDao.createDailyWithOutbox(
          daily: LocalDailiesCompanion.insert(
            id: 'daily-2',
            idempotencyKey: 'shared-idem-key',
            title: 'Duplicate',
            scheduledAt: nowMs,
            createdAt: nowMs,
            updatedAt: nowMs,
          ),
          recipients: const [],
        ),
        throwsException,
      );

      final dailies = await db.select(db.localDailies).get();
      expect(dailies, hasLength(1));
    });
  });
}
