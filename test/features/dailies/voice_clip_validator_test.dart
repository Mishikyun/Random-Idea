import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/config/app_config.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/dailies/data/voice_clip_validator.dart';
import 'package:shared_dailies/features/dailies/presentation/widgets/voice_clip_player.dart';
import 'package:shared_dailies/features/dailies/presentation/widgets/voice_recorder_control.dart';

Uint8List _fakeM4aBytes([int length = 64]) {
  final bytes = Uint8List(length);
  bytes[4] = 0x66; // f
  bytes[5] = 0x74; // t
  bytes[6] = 0x79; // y
  bytes[7] = 0x70; // p
  return bytes;
}

Uint8List _fakeOpusBytes([int length = 64]) {
  final bytes = Uint8List(length);
  bytes[0] = 0x4F; // O
  bytes[1] = 0x67; // g
  bytes[2] = 0x67; // g
  bytes[3] = 0x53; // S
  return bytes;
}

void main() {
  group('VoiceClipValidator', () {
    test('accepts valid .m4a and .opus within 5s-15s and <= 1.5MB', () {
      final m4a = VoiceClipValidator.validate(
        bytes: _fakeM4aBytes(),
        durationMs: 5000,
      );
      expect(m4a.format, VoiceClipFormat.m4a);
      expect(m4a.sha256Hex.length, 64);

      final opus = VoiceClipValidator.validate(
        bytes: _fakeOpusBytes(),
        durationMs: 15000,
      );
      expect(opus.format, VoiceClipFormat.opus);
    });

    test('rejects duration outside 5000..15000ms, oversized bytes, and bad magic',
        () {
      expect(
        () => VoiceClipValidator.validate(
          bytes: _fakeM4aBytes(),
          durationMs: 4999,
        ),
        throwsArgumentError,
      );
      expect(
        () => VoiceClipValidator.validate(
          bytes: _fakeM4aBytes(),
          durationMs: 15001,
        ),
        throwsArgumentError,
      );
      expect(
        () => VoiceClipValidator.validate(
          bytes: _fakeM4aBytes(AppConfig.maxVoiceBytes + 1),
          durationMs: 7000,
        ),
        throwsArgumentError,
      );
      expect(
        () => VoiceClipValidator.validate(
          bytes: Uint8List.fromList([0x00, 0x01, 0x02, 0x03, 0x04, 0x05, 0x06, 0x07]),
          durationMs: 7000,
        ),
        throwsFormatException,
      );
    });
  });

  group('VoiceRecorderControl & VoiceClipPlayer', () {
    testWidgets('VoiceRecorderControl enforces >= 5s minimum and plays preview',
        (tester) async {
      var cancelled = false;
      const stopReturnsMs = 2000;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: VoiceRecorderControl(
              onStartRecording: () async {},
              onStopRecording: () async => stopReturnsMs,
              onCancelRecording: () async => cancelled = true,
              onPreviewRecording: () async {},
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.mic_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.stop_rounded));
      await tester.pump();

      expect(cancelled, isTrue);
      expect(find.text('Hold or record at least 5 seconds.'), findsOneWidget);
    });

    testWidgets('VoiceClipPlayer shows expired state when isExpired is true',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: const Scaffold(
            body: VoiceClipPlayer(
              dailyTitle: 'Wake up',
              isPlaying: false,
              isExpired: true,
              onTogglePlay: null,
            ),
          ),
        ),
      );

      expect(find.text('Voice clip expired'), findsOneWidget);
    });
  });
}
