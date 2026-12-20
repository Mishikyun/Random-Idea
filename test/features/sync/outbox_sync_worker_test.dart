import 'dart:math';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/database/app_database.dart';
import 'package:shared_dailies/features/sync/data/foreground_resync_service.dart';
import 'package:shared_dailies/features/sync/data/outbox_sync_worker.dart';

class _FakeTransport implements SyncRemoteTransport {
  final List<String> pushedIds = <String>[];
  bool failEntity1 = false;

  @override
  Future<void> pushOutboxItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String idempotencyKey,
    required Map<String, dynamic> payload,
  }) async {
    if (failEntity1 && entityId == 'entity-1') {
      throw Exception('Network timeout');
    }
    pushedIds.add('$entityId:$operation');
  }
}

void main() {
  group('OutboxSyncWorker & ForegroundResyncService', () {
    late AppDatabase db;
    late _FakeTransport transport;
    late OutboxSyncWorker worker;
    late DateTime now;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      transport = _FakeTransport();
      now = DateTime.utc(2026, 12, 20, 12, 0);
      worker = OutboxSyncWorker(
        dao: db.syncQueueDao,
        transport: transport,
        random: Random(0),
        nowProvider: () => now,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test('preserves per-entity ordering on transient failure and retries with backoff',
        () async {
      final t0 = now.millisecondsSinceEpoch;
      await db.syncQueueDao.enqueue(
        SyncQueueCompanion.insert(
          id: 'q1',
          idempotencyKey: 'k1',
          entityType: 'dailies',
          entityId: 'entity-1',
          operation: 'INSERT',
          payload: '{"id":"entity-1"}',
          createdAt: t0,
        ),
      );
      await db.syncQueueDao.enqueue(
        SyncQueueCompanion.insert(
          id: 'q2',
          idempotencyKey: 'k2',
          entityType: 'dailies',
          entityId: 'entity-1',
          operation: 'UPDATE',
          payload: '{"id":"entity-1"}',
          createdAt: t0 + 1,
        ),
      );
      await db.syncQueueDao.enqueue(
        SyncQueueCompanion.insert(
          id: 'q3',
          idempotencyKey: 'k3',
          entityType: 'dailies',
          entityId: 'entity-2',
          operation: 'INSERT',
          payload: '{"id":"entity-2"}',
          createdAt: t0 + 2,
        ),
      );

      transport.failEntity1 = true;
      final firstPass = await worker.drainPending();
      expect(firstPass, 1);
      expect(transport.pushedIds, ['entity-2:INSERT']);

      // Immediate drain skips entity-1 because backoff hasn't elapsed yet.
      transport.failEntity1 = false;
      expect(await worker.drainPending(), 0);

      // Advance past backoff window -> entity-1 drains in strict INSERT then UPDATE order.
      now = now.add(const Duration(seconds: 5));
      final secondPass = await worker.drainPending();
      expect(secondPass, 2);
      expect(transport.pushedIds, [
        'entity-2:INSERT',
        'entity-1:INSERT',
        'entity-1:UPDATE',
      ]);
    });

    test('purgeExpiredVoiceClips removes only clips past 7-day expiry',
        () async {
      final nowMs = now.millisecondsSinceEpoch;
      await db.into(db.localVoiceClips).insert(
            LocalVoiceClipsCompanion.insert(
              dailyId: 'expired-1',
              remotePath: 'g1/expired-1/a.m4a',
              localFilePath: '/tmp/expired.m4a',
              sha256: 'abc',
              sizeBytes: 1024,
              downloadedAt: nowMs - 8 * 86400000,
              expiresAt: nowMs - 1000,
            ),
          );
      await db.into(db.localVoiceClips).insert(
            LocalVoiceClipsCompanion.insert(
              dailyId: 'active-1',
              remotePath: 'g1/active-1/b.m4a',
              localFilePath: '/tmp/active.m4a',
              sha256: 'def',
              sizeBytes: 1024,
              downloadedAt: nowMs - 1000,
              expiresAt: nowMs + 6 * 86400000,
            ),
          );

      final deletedPaths = <String>[];
      final resync = ForegroundResyncService(
        outboxWorker: worker,
        syncQueueDao: db.syncQueueDao,
        deleteLocalFile: (path) async => deletedPaths.add(path),
        nowProvider: () => now,
      );

      final purgedCount = await resync.purgeExpiredVoiceClips();
      expect(purgedCount, 1);
      expect(deletedPaths, ['/tmp/expired.m4a']);

      final remaining = await db.select(db.localVoiceClips).get();
      expect(remaining.map((e) => e.dailyId).toList(), ['active-1']);
    });
  });
}
