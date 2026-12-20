import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';

/// In-card voice clip replay control with 7-day expiry fallback state.
class VoiceClipPlayer extends StatelessWidget {
  const VoiceClipPlayer({
    super.key,
    required this.dailyTitle,
    required this.isPlaying,
    required this.isExpired,
    required this.onTogglePlay,
    this.durationMs,
  });

  final String dailyTitle;
  final bool isPlaying;
  final bool isExpired;
  final VoidCallback? onTogglePlay;
  final int? durationMs;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    if (isExpired) {
      return Text(
        'Voice clip expired',
        style: typography.labelBadge,
      );
    }

    final durationSuffix = durationMs != null
        ? ' (${(durationMs! / 1000).round()}s)'
        : '';

    return TactilePressable(
      onPressed: onTogglePlay,
      backgroundColor: colors.bgSurfaceElevated,
      side: BorderSide(color: colors.borderControl),
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      semanticLabel: isPlaying
          ? 'Stop voice clip for $dailyTitle'
          : 'Play voice clip for $dailyTitle$durationSuffix',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
            size: 18,
            color: colors.accentPrimary,
          ),
          const SizedBox(width: AppSpacing.s1),
          Flexible(
            child: Text(
              isPlaying
                  ? 'Stop voice clip'
                  : 'Play voice clip$durationSuffix',
              softWrap: true,
              style: typography.labelBadge.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );
  }
}
