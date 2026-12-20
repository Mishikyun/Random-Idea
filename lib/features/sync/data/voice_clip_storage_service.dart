import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

import '../../../core/config/app_config.dart';
import '../../dailies/data/voice_clip_validator.dart';

abstract interface class VoiceStorageGateway {
  Future<void> uploadBytes({
    required String objectPath,
    required Uint8List bytes,
    required String contentType,
  });

  Future<String> createSignedUrl({
    required String objectPath,
    required int expiresInSeconds,
  });
}

class SupabaseVoiceStorageGateway implements VoiceStorageGateway {
  SupabaseVoiceStorageGateway(this._client);

  final SupabaseClient _client;

  @override
  Future<void> uploadBytes({
    required String objectPath,
    required Uint8List bytes,
    required String contentType,
  }) async {
    await _client.storage.from(AppConfig.voiceClipsBucket).uploadBinary(
          objectPath,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: false),
        );
  }

  @override
  Future<String> createSignedUrl({
    required String objectPath,
    required int expiresInSeconds,
  }) {
    return _client.storage
        .from(AppConfig.voiceClipsBucket)
        .createSignedUrl(objectPath, expiresInSeconds);
  }
}

class VoiceClipStorageService {
  VoiceClipStorageService({
    required VoiceStorageGateway gateway,
    Uuid? uuid,
  })  : _gateway = gateway,
        _uuid = uuid ?? const Uuid();

  final VoiceStorageGateway _gateway;
  final Uuid _uuid;

  /// Canonical Storage path:
  /// - Shared Daily: `{groupId}/{dailyId}/{uuid}.{ext}`
  /// - Personal Daily: `personal/{userId}/{dailyId}/{uuid}.{ext}`
  String buildStoragePath({
    required String userId,
    required String dailyId,
    String? groupId,
    VoiceClipFormat format = VoiceClipFormat.m4a,
  }) {
    final fileId = _uuid.v4();
    if (groupId == null || groupId.isEmpty) {
      return 'personal/$userId/$dailyId/$fileId.${format.extension}';
    }
    return '$groupId/$dailyId/$fileId.${format.extension}';
  }

  Future<String> uploadValidatedClip({
    required String userId,
    required String dailyId,
    required Uint8List bytes,
    required int durationMs,
    String? groupId,
  }) async {
    final validation = VoiceClipValidator.validate(
      bytes: bytes,
      durationMs: durationMs,
    );
    final path = buildStoragePath(
      userId: userId,
      dailyId: dailyId,
      groupId: groupId,
      format: validation.format,
    );

    await _gateway.uploadBytes(
      objectPath: path,
      bytes: bytes,
      contentType: validation.format.mimeType,
    );
    return path;
  }

  Future<String> mintSignedUrl(String objectPath) {
    return _gateway.createSignedUrl(
      objectPath: objectPath,
      expiresInSeconds: AppConfig.signedUrlTtlSeconds,
    );
  }
}
