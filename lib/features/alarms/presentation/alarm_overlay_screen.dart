import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../domain/alarm_models.dart';

/// Nightstand-safe always-dark Full-Screen Alarm Overlay (/alarm/:dailyId).
class AlarmOverlayScreen extends StatefulWidget {
  const AlarmOverlayScreen({
    super.key,
    required this.alarm,
    required this.isSurvivalMode,
    required this.onDismiss,
    required this.onSnooze,
    required this.onSendQuickReply,
    this.onStartAudioPlayback,
  });

  final ScheduledAlarmRequest alarm;
  final bool isSurvivalMode;
  final Future<void> Function() onDismiss;
  final Future<void> Function() onSnooze;
  final Future<void> Function(String message) onSendQuickReply;
  final VoidCallback? onStartAudioPlayback;

  @override
  State<AlarmOverlayScreen> createState() => _AlarmOverlayScreenState();
}

class _AlarmOverlayScreenState extends State<AlarmOverlayScreen> {
  static const List<String> _presets = <String>[
    'On my way!',
    'Just woke up',
    'Give me 5 mins',
  ];

  final _replyController = TextEditingController();
  bool _showQuickReply = false;
  bool _isSendingReply = false;
  String? _replyFeedback;
  bool _replyIsError = false;

  @override
  void initState() {
    super.initState();
    final hook = widget.onStartAudioPlayback;
    if (hook != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) hook();
      });
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  Future<void> _submitReply(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _isSendingReply) return;
    setState(() {
      _isSendingReply = true;
      _replyFeedback = null;
      _replyIsError = false;
    });
    try {
      await widget.onSendQuickReply(clean);
      if (mounted) {
        _replyController.clear();
        setState(() {
          _showQuickReply = false;
          _replyIsError = false;
          _replyFeedback = 'Quick Reply sent to ${widget.alarm.senderName}';
        });
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _replyIsError = true;
          _replyFeedback = error.toString();
        });
      }
    } finally {
      if (mounted) setState(() => _isSendingReply = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.dark(),
      child: Builder(
        builder: (darkContext) {
          final colors = darkContext.appColors;
          final typography = darkContext.appTypography;
          final disableAnimations = MediaQuery.disableAnimationsOf(darkContext);

          final canSnooze = widget.alarm.snoozeCount < AppConfig.maxSnoozes;
          final displayedNote = (widget.isSurvivalMode &&
                  widget.alarm.fallbackNoteText != null &&
                  widget.alarm.fallbackNoteText!.trim().isNotEmpty)
              ? widget.alarm.fallbackNoteText!
              : (widget.alarm.noteText ?? '');

          final initialLetter = widget.alarm.senderName.trim().isEmpty
              ? '?'
              : widget.alarm.senderName.trim().substring(0, 1).toUpperCase();

          return Scaffold(
            backgroundColor: colors.alarmScrim,
            body: SafeArea(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.all(AppSpacing.s6),
                    sliver: SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              ExcludeSemantics(
                                child: CircleAvatar(
                                  radius: 28,
                                  backgroundColor: colors.accentPrimary,
                                  child: Text(
                                    initialLetter,
                                    style: typography.cardTitle.copyWith(
                                      color: colors.accentPrimaryOn,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Text(
                                  'Voice alarm from ${widget.alarm.senderName}',
                                  style: typography.bodyBase.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ),
                              Semantics(
                                label: disableAnimations
                                    ? 'Audio playing'
                                    : 'Voice waveform active',
                                child: Icon(
                                  Icons.graphic_eq,
                                  color: colors.accentPrimary,
                                  size: 28,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s5),
                          Semantics(
                            header: true,
                            child: Text(
                              widget.alarm.title,
                              style: typography.alarmHeadline,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s4),
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 120),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.s5),
                                decoration: BoxDecoration(
                                  color: colors.bgSurface,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusLg,
                                  ),
                                  border: Border.all(
                                    color: colors.borderControl,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (widget.isSurvivalMode &&
                                        widget.alarm.fallbackNoteText !=
                                            null) ...[
                                      Text(
                                        'Survival Mode note',
                                        style: typography.labelBadge.copyWith(
                                          color: colors.batterySurvival,
                                        ),
                                      ),
                                      const SizedBox(height: AppSpacing.s2),
                                    ],
                                    Text(
                                      displayedNote.isEmpty
                                          ? 'Tap Dismiss when you are up.'
                                          : displayedNote,
                                      style: typography.bodyLarge,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          if (_replyFeedback != null) ...[
                            const SizedBox(height: AppSpacing.s3),
                            Semantics(
                              container: true,
                              liveRegion: true,
                              child: Row(
                                children: [
                                  Icon(
                                    _replyIsError
                                        ? Icons.error_outline
                                        : Icons.check_circle_outline,
                                    size: 18,
                                    color: _replyIsError
                                        ? colors.statusDanger
                                        : colors.statusSynced,
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  Expanded(
                                    child: Text(
                                      _replyFeedback!,
                                      style: typography.labelBadge.copyWith(
                                        color: _replyIsError
                                            ? colors.statusDanger
                                            : colors.statusSynced,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          if (_showQuickReply) ...[
                            const SizedBox(height: AppSpacing.s3),
                            Wrap(
                              spacing: AppSpacing.s2,
                              runSpacing: AppSpacing.s2,
                              children: _presets
                                  .map(
                                    (preset) => TactilePressable(
                                      onPressed: _isSendingReply
                                          ? null
                                          : () => _submitReply(preset),
                                      backgroundColor: colors.bgSurface,
                                      side: BorderSide(
                                        color: colors.borderControl,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: AppSpacing.s3,
                                        vertical: AppSpacing.s2,
                                      ),
                                      child: Text(
                                        preset,
                                        style: typography.labelBadge.copyWith(
                                          color: colors.textPrimary,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                            ),
                            const SizedBox(height: AppSpacing.s2),
                            Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    controller: _replyController,
                                    maxLength: AppConfig.maxQuickReplyChars,
                                    style: typography.bodyBase,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: _submitReply,
                                    decoration: const InputDecoration(
                                      labelText: 'Quick Reply',
                                      hintText: 'Write a quick reply...',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: AppSpacing.s2),
                                TactilePressable(
                                  onPressed: _isSendingReply
                                      ? null
                                      : () =>
                                          _submitReply(_replyController.text),
                                  backgroundColor: colors.accentPrimary,
                                  semanticLabel: 'Send Quick Reply',
                                  child: Icon(
                                    Icons.send,
                                    color: colors.accentPrimaryOn,
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: AppSpacing.s4),
                          TactilePressable(
                            onPressed: widget.onDismiss,
                            minHeight: 56,
                            backgroundColor: colors.accentPrimary,
                            semanticLabel: 'Dismiss alarm',
                            child: Text(
                              'Dismiss',
                              textAlign: TextAlign.center,
                              style: typography.cardTitle.copyWith(
                                color: colors.accentPrimaryOn,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Row(
                            children: [
                              Expanded(
                                child: TactilePressable(
                                  onPressed: canSnooze ? widget.onSnooze : null,
                                  minHeight: 52,
                                  backgroundColor: colors.bgSurface,
                                  side: BorderSide(color: colors.borderControl),
                                  semanticLabel: canSnooze
                                      ? 'Snooze 10 minutes (${widget.alarm.snoozeCount} of ${AppConfig.maxSnoozes} used)'
                                      : 'Max snoozes reached (3 of 3)',
                                  child: Text(
                                    canSnooze
                                        ? 'Snooze (10m) ${widget.alarm.snoozeCount}/${AppConfig.maxSnoozes}'
                                        : 'Max snoozes (3/3)',
                                    textAlign: TextAlign.center,
                                    style: typography.bodyBase.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.s3),
                              Expanded(
                                child: Semantics(
                                  toggled: _showQuickReply,
                                  child: TactilePressable(
                                    onPressed: () => setState(
                                      () => _showQuickReply = !_showQuickReply,
                                    ),
                                    minHeight: 52,
                                    backgroundColor: colors.bgSurface,
                                    side:
                                        BorderSide(color: colors.borderControl),
                                    child: Text(
                                      'Quick Reply',
                                      textAlign: TextAlign.center,
                                      style: typography.bodyBase.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
