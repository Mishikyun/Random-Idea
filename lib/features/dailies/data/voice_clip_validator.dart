import 'dart:typed_data';

import 'package:crypto/crypto.dart';

import '../../../core/config/app_config.dart';

enum VoiceClipFormat {
  m4a('m4a', 'audio/mp4'),
  opus('opus', 'audio/ogg');

  const VoiceClipFormat(this.extension, this.mimeType);
  final String extension;
  final String mimeType;
}

class VoiceClipValidationResult {
  const VoiceClipValidationResult({
    required this.sha256Hex,
    required this.sizeBytes,
    required this.format,
    required this.durationMs,
  });

  final String sha256Hex;
  final int sizeBytes;
  final VoiceClipFormat format;
  final int durationMs;
}

class VoiceClipValidator {
  const VoiceClipValidator._();

  /// Validates audio bytes (magic bytes + size <= 1.5 MB) and duration (5s-15s).
  static VoiceClipValidationResult validate({
    required Uint8List bytes,
    int? durationMs,
    bool checkDuration = true,
  }) {
    if (bytes.isEmpty || bytes.length > AppConfig.maxVoiceBytes) {
      throw ArgumentError(
        'Voice clip size must be between 1 byte and ${AppConfig.maxVoiceBytes} bytes.',
      );
    }

    if (checkDuration) {
      if (durationMs == null ||
          durationMs < AppConfig.minVoiceDurationMs ||
          durationMs > AppConfig.maxVoiceDurationMs) {
        throw ArgumentError(
          'Voice clip duration must be between 5 and 15 seconds.',
        );
      }
    }

    final format = detectFormat(bytes);
    if (format == null) {
      throw const FormatException(
        'Unsupported audio signature: expected AAC (.m4a) or Opus (.opus).',
      );
    }

    final digest = sha256.convert(bytes).toString();
    return VoiceClipValidationResult(
      sha256Hex: digest,
      sizeBytes: bytes.length,
      format: format,
      durationMs: durationMs ?? AppConfig.minVoiceDurationMs,
    );
  }

  /// Inspects magic bytes: ISO BMFF `ftyp` at offset 4..7 or Ogg `OggS` at 0..3.
  static VoiceClipFormat? detectFormat(Uint8List bytes) {
    if (bytes.length >= 8 &&
        bytes[4] == 0x66 && // f
        bytes[5] == 0x74 && // t
        bytes[6] == 0x79 && // y
        bytes[7] == 0x70) {
      // p
      return VoiceClipFormat.m4a;
    }

    if (bytes.length >= 4 &&
        bytes[0] == 0x4F && // O
        bytes[1] == 0x67 && // g
        bytes[2] == 0x67 && // g
        bytes[3] == 0x53) {
      // S
      return VoiceClipFormat.opus;
    }

    return null;
  }
}
