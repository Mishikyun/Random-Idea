import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/database/app_database.dart';
import 'package:shared_dailies/features/sync/data/local_clip_cache_service.dart';
import 'package:shared_dailies/features/sync/data/voice_clip_storage_service.dart';

class _FakeStorageGateway implements VoiceStorageGateway {
  String? uploadedPath;
  int? requestedTtl;

  @override
  Future<void> uploadBytes({
    required String objectPath,
    required Uint8List bytes,
    required String contentType,
  }) async {
    uploadedPath = objectPath;
  }

  @override
  Future<String> createSignedUrl({
    required String objectPath,
    required int expiresInSeconds,
  }) async {
    requestedTtl = expiresInSeconds;
    return 'https://signed.example/$objectPath';
  }
}

Uint8List _validM4aBytes() {
  final bytes = Uint8List(32);
  bytes[4] = 0x66;
  bytes[5] = 0x74;
  bytes[6] = 0x79;
  bytes[7] = 0x70;
  return bytes;
}

void main() {
  group('VoiceClipStorageService & LocalClipCacheService', () {
    late AppDatabase db;

    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    test('builds group vs personal storage paths and enforces 900s signed URL TTL',
        () async {
      final gateway = _FakeStorageGateway();
      final service = VoiceClipStorageService(gateway: gateway);

      final sharedPath = await service.uploadValidatedClip(
        userId: 'u1',
        dailyId: 'd1',
        groupId: 'g1',
        bytes: _validM4aBytes(),
        durationMs: 8000,
      );
      expect(sharedPath, startsWith('g1/d1/'));
      expect(sharedPath, endsWith('.m4a'));

      final personalPath = await service.uploadValidatedClip(
        userId: 'u1',
        dailyId: 'd2',
        bytes: _validM4aBytes(),
        durationMs: 8000,
      );
      expect(personalPath, startsWith('personal/u1/d2/'));

      await service.mintSignedUrl(sharedPath);
      expect(gateway.requestedTtl, 900);
    });

    test('retries download, stores 7-day expiry, and purges by group on leave',
        () async {
      var attempts = 0;
      final written = <String, Uint8List>{};
      final deleted = <String>[];
      final scheduledAt = DateTime.utc(2026, 12, 21, 7, 0);

      final cache = LocalClipCacheService(
        db: db,
        allowedAudioRoot: '/app/voice_clips',
        downloadBytes: (_) async {
          attempts++;
          if (attempts < 2) throw Exception('Transient network error');
          return _validM4aBytes();
        },
        writeLocalFile: (path, bytes) async => written[path] = bytes,
        deleteLocalFile: (path) async => deleted.add(path),
        nowProvider: () => DateTime.utc(2026, 12, 20, 22, 0),
      );

      final savedPath = await cache.cacheFromSignedUrl(
        dailyId: 'd1',
        groupId: 'g1',
        remotePath: 'g1/d1/clip.m4a',
        signedUrl: 'https://signed.example/clip',
        scheduledAt: scheduledAt,
      );

      expect(attempts, 2);
      expect(written.keys.single, savedPath);

      final rows = await db.select(db.localVoiceClips).get();
      expect(rows.single.expiresAt,
          scheduledAt.add(const Duration(days: 7)).millisecondsSinceEpoch);

      final purged = await cache.purgeGroupClips('g1');
      expect(purged, 1);
      expect(deleted, [savedPath]);
      expect(await db.select(db.localVoiceClips).get(), isEmpty);
    });
  });
}
