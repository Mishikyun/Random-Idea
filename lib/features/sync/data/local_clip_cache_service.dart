import 'dart:io';

import 'package:drift/drift.dart';
import 'package:path/path.dart' as p;

import '../../../core/config/app_config.dart';
import '../../../core/database/app_database.dart';
import '../../alarms/domain/alarm_models.dart';
import '../../dailies/data/voice_clip_validator.dart';

typedef SignedUrlDownloader = Future<Uint8List> Function(String signedUrl);
typedef LocalClipWriter = Future<void> Function(String filePath, Uint8List bytes);
typedef LocalClipDeleter = Future<void> Function(String filePath);

/// Downloads, validates, caches, and cleans up voice clips under a sandboxed root
/// with 7-day retention after scheduled_at (ADR 0006).
class LocalClipCacheService {
  LocalClipCacheService({
    required AppDatabase db,
    required String allowedAudioRoot,
    required SignedUrlDownloader downloadBytes,
    LocalClipWriter? writeLocalFile,
    LocalClipDeleter? deleteLocalFile,
    DateTime Function()? nowProvider,
  })  : _db = db,
        _allowedAudioRoot = allowedAudioRoot,
        _downloadBytes = downloadBytes,
        _writeLocalFile = writeLocalFile ?? _defaultWriteFile,
        _deleteLocalFile = deleteLocalFile ?? _defaultDeleteFile,
        _nowProvider = nowProvider ?? DateTime.now;

  final AppDatabase _db;
  final String _allowedAudioRoot;
  final SignedUrlDownloader _downloadBytes;
  final LocalClipWriter _writeLocalFile;
  final LocalClipDeleter _deleteLocalFile;
  final DateTime Function() _nowProvider;

  static Future<void> _defaultWriteFile(String filePath, Uint8List bytes) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
  }

  static Future<void> _defaultDeleteFile(String filePath) async {
    final file = File(filePath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<String> cacheFromSignedUrl({
    required String dailyId,
    required String remotePath,
    required String signedUrl,
    required DateTime scheduledAt,
    String? groupId,
    int maxAttempts = 3,
  }) async {
    Object? lastError;
    Uint8List? downloaded;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        downloaded = await _downloadBytes(signedUrl);
        break;
      } catch (error) {
        lastError = error;
      }
    }

    if (downloaded == null) {
      throw StateError('Failed to download voice clip: $lastError');
    }

    final validated = VoiceClipValidator.validate(
      bytes: downloaded,
      checkDuration: false,
    );

    final safeId = dailyId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '');
    final targetPath = AlarmPathValidator.validateCanonicalPath(
      p.join(_allowedAudioRoot, '$safeId.${validated.format.extension}'),
      allowedRoot: _allowedAudioRoot,
    );

    await _writeLocalFile(targetPath, downloaded);

    final nowMs = _nowProvider().toUtc().millisecondsSinceEpoch;
    final expiresAtMs = scheduledAt
        .toUtc()
        .add(const Duration(days: AppConfig.voiceClipRetentionDays))
        .millisecondsSinceEpoch;

    await _db.into(_db.localVoiceClips).insertOnConflictUpdate(
          LocalVoiceClipsCompanion.insert(
            dailyId: dailyId,
            groupId: Value(groupId),
            remotePath: remotePath,
            localFilePath: targetPath,
            sha256: validated.sha256Hex,
            sizeBytes: validated.sizeBytes,
            downloadedAt: nowMs,
            expiresAt: expiresAtMs,
          ),
        );

    return targetPath;
  }

  /// Immediately purges local cached audio files and DB entries for a departed Group.
  Future<int> purgeGroupClips(String groupId) async {
    final clips = await _db.syncQueueDao.getClipsForGroup(groupId);
    if (clips.isEmpty) return 0;

    final ids = <String>[];
    for (final clip in clips) {
      await _deleteLocalFile(clip.localFilePath);
      if (clip.iosCafPath != null) {
        await _deleteLocalFile(clip.iosCafPath!);
      }
      ids.add(clip.dailyId);
    }

    await _db.syncQueueDao.deleteClipsByIds(ids);
    return ids.length;
  }
}
