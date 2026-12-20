import 'dart:convert';
import 'dart:math';

import '../../../core/database/daos/sync_queue_dao.dart';

/// Remote transport abstraction for flushing outbox items sequentially.
abstract interface class SyncRemoteTransport {
  Future<void> pushOutboxItem({
    required String entityType,
    required String entityId,
    required String operation,
    required String idempotencyKey,
    required Map<String, dynamic> payload,
  });
}

/// Sequential per-entity outbox dispatcher with exponential backoff + jitter.
class OutboxSyncWorker {
  OutboxSyncWorker({
    required SyncQueueDao dao,
    required SyncRemoteTransport transport,
    Random? random,
    DateTime Function()? nowProvider,
  })  : _dao = dao,
        _transport = transport,
        _random = random ?? Random(),
        _nowProvider = nowProvider ?? DateTime.now;

  static const Duration baseBackoff = Duration(seconds: 2);
  static const Duration maxBackoff = Duration(minutes: 5);

  final SyncQueueDao _dao;
  final SyncRemoteTransport _transport;
  final Random _random;
  final DateTime Function() _nowProvider;

  bool _isDraining = false;

  /// Computes bounded exponential backoff with up to 25% positive jitter.
  Duration computeBackoff(int retryCount) {
    final exponent = retryCount.clamp(0, 10);
    final rawMs = baseBackoff.inMilliseconds * (1 << exponent);
    final cappedMs = min(rawMs, maxBackoff.inMilliseconds);
    final jitterMs = _random.nextInt(max(1, cappedMs ~/ 4));
    return Duration(milliseconds: min(cappedMs + jitterMs, maxBackoff.inMilliseconds));
  }

  /// Processes due outbox entries sequentially per entity_id.
  Future<int> drainPending() async {
    if (_isDraining) return 0;
    _isDraining = true;

    var syncedCount = 0;
    final blockedEntities = <String>{};

    try {
      final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
      final unsyncedItems = await _dao.getAllUnsyncedOrdered();

      for (final item in unsyncedItems) {
        if (blockedEntities.contains(item.entityId)) {
          continue;
        }

        if (item.nextRetryAt != null && item.nextRetryAt! > nowMs) {
          blockedEntities.add(item.entityId);
          continue;
        }

        await _dao.markSyncing(item.id);
        try {
          final decoded = jsonDecode(item.payload) as Map<String, dynamic>;
          await _transport.pushOutboxItem(
            entityType: item.entityType,
            entityId: item.entityId,
            operation: item.operation,
            idempotencyKey: item.idempotencyKey,
            payload: decoded,
          );
          await _dao.markSynced(item.id);
          syncedCount++;
        } catch (error) {
          // Preserve ordering per entity_id by skipping subsequent items for this entity.
          blockedEntities.add(item.entityId);
          final nextRetryCount = item.retryCount + 1;
          final delay = computeBackoff(item.retryCount);
          final nextRetryAt = _nowProvider().toUtc().millisecondsSinceEpoch +
              delay.inMilliseconds;
          await _dao.markRetryFailed(
            id: item.id,
            retryCount: nextRetryCount,
            nextRetryAtEpochMs: nextRetryAt,
            error: error.toString(),
          );
        }
      }
      return syncedCount;
    } finally {
      _isDraining = false;
    }
  }
}
