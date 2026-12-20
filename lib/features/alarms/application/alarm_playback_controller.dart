import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/config/app_config.dart';
import '../domain/alarm_models.dart';
import 'alarm_playback_queue.dart';

abstract interface class AlarmAudioDriver {
  Future<void> playChimeThenLoopClip(String? localAudioPath);
  Future<void> stop();
}

@immutable
class AlarmSnoozeResult {
  const AlarmSnoozeResult({
    required this.dailyId,
    required this.newSnoozeCount,
    required this.snoozedUntil,
  });

  final String dailyId;
  final int newSnoozeCount;
  final DateTime snoozedUntil;
}

class AlarmPlaybackController extends ChangeNotifier {
  AlarmPlaybackController({
    required AlarmAudioDriver audioDriver,
    required AlarmPlaybackQueue queue,
    Future<void> Function(String dailyId)? onMissed,
    Future<void> Function(AlarmSnoozeResult result)? onSnoozeScheduled,
    Future<void> Function(String dailyId)? onDismissed,
    Future<void> Function(String dailyId, String message)? onQuickReply,
    DateTime Function()? nowProvider,
    Duration ringTimeout =
        const Duration(seconds: AppConfig.ringTimeoutSeconds),
  })  : _audioDriver = audioDriver,
        _queue = queue,
        _onMissed = onMissed,
        _onSnoozeScheduled = onSnoozeScheduled,
        _onDismissed = onDismissed,
        _onQuickReply = onQuickReply,
        _nowProvider = nowProvider ?? DateTime.now,
        _ringTimeout = ringTimeout;

  final AlarmAudioDriver _audioDriver;
  final AlarmPlaybackQueue _queue;
  final Future<void> Function(String dailyId)? _onMissed;
  final Future<void> Function(AlarmSnoozeResult result)? _onSnoozeScheduled;
  final Future<void> Function(String dailyId)? _onDismissed;
  final Future<void> Function(String dailyId, String message)? _onQuickReply;
  final DateTime Function() _nowProvider;
  final Duration _ringTimeout;

  Timer? _ringTimer;

  ScheduledAlarmRequest? get activeAlarm => _queue.current;
  int get queuedCount => _queue.pendingCount;
  bool get canSnooze =>
      activeAlarm != null && activeAlarm!.snoozeCount < AppConfig.maxSnoozes;

  Future<void> triggerAlarm(ScheduledAlarmRequest request) async {
    final shouldStartNow = _queue.enqueue(request);
    if (shouldStartNow) {
      await _startRinging(request);
    }
    notifyListeners();
  }

  Future<void> _startRinging(ScheduledAlarmRequest request) async {
    _ringTimer?.cancel();
    await _audioDriver.playChimeThenLoopClip(request.audioFilePath);
    _ringTimer = Timer(_ringTimeout, () {
      unawaited(_handleRingTimeout(request.dailyId));
    });
  }

  Future<void> _handleRingTimeout(String dailyId) async {
    if (_queue.current?.dailyId != dailyId) return;
    await _audioDriver.stop();
    await _onMissed?.call(dailyId);
    await _advanceQueue();
  }

  Future<AlarmSnoozeResult?> snooze() async {
    final current = _queue.current;
    if (current == null || current.snoozeCount >= AppConfig.maxSnoozes) {
      return null;
    }

    _ringTimer?.cancel();
    await _audioDriver.stop();

    final result = AlarmSnoozeResult(
      dailyId: current.dailyId,
      newSnoozeCount: current.snoozeCount + 1,
      snoozedUntil: _nowProvider().toUtc().add(
            const Duration(seconds: AppConfig.snoozeDurationSeconds),
          ),
    );
    await _onSnoozeScheduled?.call(result);
    await _advanceQueue();
    return result;
  }

  Future<void> dismiss() async {
    final current = _queue.current;
    if (current == null) return;
    _ringTimer?.cancel();
    await _audioDriver.stop();
    await _onDismissed?.call(current.dailyId);
    await _advanceQueue();
  }

  Future<void> sendQuickReply(String rawMessage) async {
    final current = _queue.current;
    if (current == null) return;
    final clean = rawMessage.trim();
    if (clean.isEmpty || clean.length > AppConfig.maxQuickReplyChars) {
      throw const FormatException(
        'Quick Reply must be 1 to 140 characters.',
      );
    }
    await _onQuickReply?.call(current.dailyId, clean);
  }

  Future<void> _advanceQueue() async {
    final next = _queue.completeCurrent();
    if (next != null) {
      await _startRinging(next);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ringTimer?.cancel();
    super.dispose();
  }
}
