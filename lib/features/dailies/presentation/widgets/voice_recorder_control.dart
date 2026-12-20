import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';

/// Accessible 5-15s voice recorder supporting both press-and-hold and
/// tap-to-start / tap-to-stop for keyboard and switch-access users.
class VoiceRecorderControl extends StatefulWidget {
  const VoiceRecorderControl({
    super.key,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onCancelRecording,
    required this.onPreviewRecording,
    this.recordedDurationMs,
  });

  final Future<void> Function() onStartRecording;
  final Future<int?> Function() onStopRecording;
  final Future<void> Function() onCancelRecording;
  final Future<void> Function() onPreviewRecording;
  final int? recordedDurationMs;

  @override
  State<VoiceRecorderControl> createState() => _VoiceRecorderControlState();
}

class _VoiceRecorderControlState extends State<VoiceRecorderControl> {
  final _recordFocusNode = FocusNode();
  Timer? _tickTimer;
  bool _isRecording = false;
  bool _startedByLongPress = false;
  int _elapsedMs = 0;
  String? _statusMessage;

  @override
  void didUpdateWidget(covariant VoiceRecorderControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.recordedDurationMs != null &&
        widget.recordedDurationMs == null) {
      _recordFocusNode.requestFocus();
    }
  }

  @override
  void dispose() {
    _tickTimer?.cancel();
    _recordFocusNode.dispose();
    super.dispose();
  }

  Future<void> _start({bool fromLongPress = false}) async {
    if (_isRecording) return;
    await widget.onStartRecording();
    if (!mounted) return;
    setState(() {
      _isRecording = true;
      _startedByLongPress = fromLongPress;
      _elapsedMs = 0;
      _statusMessage = 'Recording started.';
    });
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() => _elapsedMs += 250);
      if (_elapsedMs >= AppConfig.maxVoiceDurationMs) {
        unawaited(_stop());
      }
    });
  }

  Future<void> _stop() async {
    if (!_isRecording) return;
    _tickTimer?.cancel();
    final recordedMs = await widget.onStopRecording();
    if (!mounted) return;

    final effectiveMs = recordedMs ?? _elapsedMs;
    if (effectiveMs < AppConfig.minVoiceDurationMs) {
      await widget.onCancelRecording();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _startedByLongPress = false;
        _elapsedMs = 0;
        _statusMessage = 'Hold or record at least 5 seconds.';
      });
      return;
    }

    setState(() {
      _isRecording = false;
      _startedByLongPress = false;
      _statusMessage =
          'Voice clip ready (${(effectiveMs / 1000).toStringAsFixed(1)}s).';
    });
  }

  Future<void> _cancel() async {
    _tickTimer?.cancel();
    await widget.onCancelRecording();
    if (!mounted) return;
    setState(() {
      _isRecording = false;
      _startedByLongPress = false;
      _elapsedMs = 0;
      _statusMessage = 'Recording cancelled.';
    });
    _recordFocusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final onDanger = Theme.of(context).colorScheme.onError;
    final progress = (_elapsedMs / AppConfig.maxVoiceDurationMs).clamp(0.0, 1.0);
    final hasClip = widget.recordedDurationMs != null && !_isRecording;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: colors.bgSurfaceElevated,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Semantics(
                hint: 'Tap to start or stop recording, or press and hold',
                child: GestureDetector(
                  onLongPressStart: (_) =>
                      unawaited(_start(fromLongPress: true)),
                  onLongPressEnd: (_) {
                    if (_startedByLongPress) {
                      unawaited(_stop());
                    }
                  },
                  child: TactilePressable(
                    focusNode: _recordFocusNode,
                    minWidth: 64,
                    minHeight: 64,
                    borderRadius: 999,
                    backgroundColor: _isRecording
                        ? colors.statusDanger
                        : colors.accentPrimary,
                    semanticLabel: _isRecording
                        ? 'Stop voice recording'
                        : 'Record 5 to 15 second voice alarm',
                    onPressed: _isRecording ? _stop : () => _start(),
                    child: Icon(
                      _isRecording ? Icons.stop_rounded : Icons.mic_rounded,
                      size: 28,
                      color: _isRecording ? onDanger : colors.accentPrimaryOn,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.s4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isRecording
                          ? 'Recording ${(_elapsedMs / 1000).toStringAsFixed(1)}s / 15s'
                          : hasClip
                              ? 'Clip ready (${(widget.recordedDurationMs! / 1000).toStringAsFixed(1)}s)'
                              : 'Hold or tap mic (5s–15s)',
                      style: typography.bodyBase.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    ExcludeSemantics(
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: colors.borderControl),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: LinearProgressIndicator(
                          value: _isRecording
                              ? progress
                              : (hasClip ? 1.0 : 0.0),
                          color: _isRecording
                              ? colors.statusDanger
                              : colors.accentPrimary,
                          backgroundColor: colors.bgCanvas,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: AppSpacing.s2),
            Semantics(
              container: true,
              liveRegion: true,
              child: Text(
                _statusMessage!,
                style: typography.labelBadge.copyWith(
                  color: colors.textPrimary,
                ),
              ),
            ),
          ],
          if (_isRecording || hasClip) ...[
            const SizedBox(height: AppSpacing.s3),
            Wrap(
              spacing: AppSpacing.s2,
              runSpacing: AppSpacing.s2,
              children: [
                if (hasClip)
                  TactilePressable(
                    onPressed: widget.onPreviewRecording,
                    backgroundColor: colors.bgSurface,
                    side: BorderSide(color: colors.borderControl),
                    child: Text(
                      'Play Preview',
                      style: typography.labelBadge.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                TactilePressable(
                  onPressed: _cancel,
                  backgroundColor: colors.bgSurface,
                  side: BorderSide(color: colors.borderControl),
                  child: Text(
                    _isRecording ? 'Cancel' : 'Clear',
                    style: typography.labelBadge.copyWith(
                      color: colors.statusDanger,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
