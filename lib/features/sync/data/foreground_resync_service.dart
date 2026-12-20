import 'dart:io';

import '../../../core/database/daos/sync_queue_dao.dart';
import 'outbox_sync_worker.dart';

typedef FileDeleter = Future<void> Function(String path);

/// Runs deterministic resync on app launch, resume, and reconnect,
/// and enforces the 7-day local audio cache retention (ADR 0006).
class ForegroundResyncService {
  ForegroundResyncService({
    required OutboxSyncWorker outboxWorker,
    required SyncQueueDao syncQueueDao,
    Future<void> Function()? pullRemoteChanges,
    FileDeleter? deleteLocalFile,
    DateTime Function()? nowProvider,
  })  : _outboxWorker = outboxWorker,
        _syncQueueDao = syncQueueDao,
        _pullRemoteChanges = pullRemoteChanges,
        _deleteLocalFile = deleteLocalFile ?? _defaultDeleteFile,
        _nowProvider = nowProvider ?? DateTime.now;

  final OutboxSyncWorker _outboxWorker;
  final SyncQueueDao _syncQueueDao;
  final Future<void> Function()? _pullRemoteChanges;
  final FileDeleter _deleteLocalFile;
  final DateTime Function() _nowProvider;

  static Future<void> _defaultDeleteFile(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<void> syncNow() async {
    await _outboxWorker.drainPending();
    if (_pullRemoteChanges != null) {
      await _pullRemoteChanges();
    }
    await purgeExpiredVoiceClips();
  }

  Future<int> purgeExpiredVoiceClips() async {
    final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
    final expired = await _syncQueueDao.getExpiredVoiceClips(nowMs);
    if (expired.isEmpty) return 0;

    final deletedIds = <String>[];
    for (final clip in expired) {
      await _deleteLocalFile(clip.localFilePath);
      if (clip.iosCafPath != null) {
        await _deleteLocalFile(clip.iosCafPath!);
      }
      deletedIds.add(clip.dailyId);
    }

    await _syncQueueDao.deleteClipsByIds(deletedIds);
    return deletedIds.length;
  }
}
