import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';
import '../../../dailies/domain/daily_view_model.dart';

/// Chronological Daily card supporting completion toggle, interactive checklist,
/// Survival Mode styling, fallback note swap, expandable multi-recipient badges,
/// voice clip replay/expiry, and Duplicate.
class TimelineDailyCard extends StatefulWidget {
  const TimelineDailyCard({
    super.key,
    required this.daily,
    required this.isSurvivalMode,
    required this.onTap,
    required this.onDuplicateForTomorrow,
    this.onReplayVoiceClip,
    this.onToggleCompleted,
    this.onToggleChecklistItem,
  });

  final DailyViewModel daily;
  final bool isSurvivalMode;
  final VoidCallback onTap;
  final VoidCallback onDuplicateForTomorrow;
  final VoidCallback? onReplayVoiceClip;
  final VoidCallback? onToggleCompleted;
  final ValueChanged<String>? onToggleChecklistItem;

  @override
  State<TimelineDailyCard> createState() => _TimelineDailyCardState();
}

class _TimelineDailyCardState extends State<TimelineDailyCard> {
  bool _expandedRecipients = false;

  String _formatLocalTime(DateTime utcOrLocal) {
    final local = utcOrLocal.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  IconData _alarmIcon(DailyAlarmType type) {
    switch (type) {
      case DailyAlarmType.silent:
        return Icons.notifications_off_outlined;
      case DailyAlarmType.ping:
        return Icons.notifications_active_outlined;
      case DailyAlarmType.voiceAlarm:
        return Icons.mic_none_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final daily = widget.daily;
    final isLargeText = MediaQuery.textScalerOf(context).scale(1.0) >= 1.5;

    final isDimmedSurvival = widget.isSurvivalMode && !daily.isEssential;
    final showFallbackNote = widget.isSurvivalMode &&
        daily.fallbackNoteText != null &&
        daily.fallbackNoteText!.trim().isNotEmpty;

    final doneChecklist =
        daily.checklistItems.where((item) => item.isCompleted).length;
    final summary = daily.deliverySummaryLabel;

    final scopeBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: colors.bgSurfaceElevated,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: colors.borderHairline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            daily.isPersonal ? Icons.lock_outline : Icons.group_outlined,
            size: 14,
            color: colors.textSecondary,
          ),
          const SizedBox(width: AppSpacing.s1),
          Flexible(
            child: Text(
              daily.scopeLabel,
              overflow: TextOverflow.ellipsis,
              style: typography.labelBadge.copyWith(color: colors.textPrimary),
            ),
          ),
        ],
      ),
    );

    final alarmIconWidget = Semantics(
      label: daily.alarmType.label,
      child: Icon(
        _alarmIcon(daily.alarmType),
        size: 20,
        color: colors.accentPrimary,
      ),
    );

    final completionButton = widget.onToggleCompleted == null
        ? null
        : TactilePressable(
            checked: daily.isCompleted,
            onPressed: widget.onToggleCompleted,
            padding: const EdgeInsets.all(AppSpacing.s2),
            semanticLabel: daily.isCompleted
                ? 'Mark ${daily.title} incomplete'
                : 'Mark ${daily.title} done',
            child: Icon(
              daily.isCompleted
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22,
              color:
                  daily.isCompleted ? colors.statusSynced : colors.textSecondary,
            ),
          );

    final cardContent = Material(
      // Keep full WCAG 4.5:1 contrast while distinguishing non-essential Survival Mode cards.
      color: isDimmedSurvival ? colors.bgSurfaceElevated : colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: colors.borderHairline),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (isLargeText) ...[
                Row(
                  children: [
                    Text(
                      _formatLocalTime(daily.scheduledAt),
                      style: typography.timeTabular,
                    ),
                    const Spacer(),
                    alarmIconWidget,
                    if (completionButton != null) ...[
                      const SizedBox(width: AppSpacing.s1),
                      completionButton,
                    ],
                  ],
                ),
                const SizedBox(height: AppSpacing.s2),
                Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s1,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    scopeBadge,
                    Text(
                      daily.effectiveCreatorLabel,
                      style: typography.labelBadge,
                    ),
                  ],
                ),
              ] else
                Row(
                  children: [
                    Flexible(child: scopeBadge),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        daily.effectiveCreatorLabel,
                        overflow: TextOverflow.ellipsis,
                        style: typography.labelBadge,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    alarmIconWidget,
                    if (completionButton != null) ...[
                      const SizedBox(width: AppSpacing.s1),
                      completionButton,
                    ],
                  ],
                ),
              if (isDimmedSurvival) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  'Non-essential in Survival Mode',
                  style: typography.labelBadge.copyWith(
                    color: colors.batterySurvival,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s2),
              Text(
                daily.title,
                style: typography.cardTitle.copyWith(
                  decoration:
                      daily.isCompleted ? TextDecoration.lineThrough : null,
                ),
              ),
              if (showFallbackNote) ...[
                const SizedBox(height: AppSpacing.s2),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.s3),
                  decoration: BoxDecoration(
                    color: colors.batterySurvival.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                  ),
                  child: Text(
                    daily.fallbackNoteText!,
                    style: typography.bodyBase.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
              ] else if (daily.noteText != null &&
                  daily.noteText!.trim().isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s1),
                Text(
                  daily.noteText!,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: typography.bodyBase.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
              if (daily.checklistItems.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(
                  '$doneChecklist/${daily.checklistItems.length} checklist done',
                  style: typography.labelBadge,
                ),
                if (widget.onToggleChecklistItem != null)
                  for (final item in daily.checklistItems)
                    Semantics(
                      checked: item.isCompleted,
                      button: true,
                      label: item.label,
                      child: InkWell(
                        onTap: () => widget.onToggleChecklistItem!(item.id),
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusMd),
                        child: ExcludeSemantics(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 44),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s1,
                                vertical: AppSpacing.s1,
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    item.isCompleted
                                        ? Icons.check_box_rounded
                                        : Icons.check_box_outline_blank_rounded,
                                    size: 20,
                                    color: item.isCompleted
                                        ? colors.statusSynced
                                        : colors.textSecondary,
                                  ),
                                  const SizedBox(width: AppSpacing.s2),
                                  Expanded(
                                    child: Text(
                                      item.label,
                                      style: typography.labelBadge.copyWith(
                                        color: colors.textPrimary,
                                        decoration: item.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
              ],
              if (daily.alarmType == DailyAlarmType.voiceAlarm) ...[
                const SizedBox(height: AppSpacing.s2),
                if (daily.hasRetainedVoiceClip)
                  TactilePressable(
                    onPressed: widget.onReplayVoiceClip,
                    backgroundColor: colors.bgSurfaceElevated,
                    side: BorderSide(color: colors.borderControl),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    semanticLabel: 'Play voice clip for ${daily.title}',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.play_arrow_rounded,
                          size: 18,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s1),
                        Flexible(
                          child: Text(
                            'Play voice clip',
                            style: typography.labelBadge.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (daily.hadVoiceClipExpired)
                  Text(
                    'Voice clip expired',
                    style: typography.labelBadge,
                  ),
              ],
              if (daily.latestQuickReply != null) ...[
                const SizedBox(height: AppSpacing.s2),
                Text(
                  '${daily.latestQuickReply!.senderName}: "${daily.latestQuickReply!.message}"',
                  style: typography.labelBadge.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.s2),
              Wrap(
                spacing: AppSpacing.s2,
                runSpacing: AppSpacing.s2,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (summary != null)
                    daily.recipients.length > 1
                        ? TactilePressable(
                            expanded: _expandedRecipients,
                            onPressed: () => setState(
                              () => _expandedRecipients = !_expandedRecipients,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s1,
                              vertical: AppSpacing.s2,
                            ),
                            semanticLabel: '$summary, per-member status',
                            child: Text(
                              summary,
                              style: typography.labelBadge.copyWith(
                                color: colors.statusSynced,
                              ),
                            ),
                          )
                        : Text(
                            summary,
                            style: typography.labelBadge.copyWith(
                              color: colors.statusSynced,
                            ),
                          ),
                  TactilePressable(
                    onPressed: widget.onDuplicateForTomorrow,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s2,
                      vertical: AppSpacing.s2,
                    ),
                    semanticLabel: 'Duplicate ${daily.title} for tomorrow',
                    child: Text(
                      'Duplicate for tomorrow',
                      style: typography.labelBadge.copyWith(
                        color: colors.accentPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              if (_expandedRecipients && daily.recipients.length > 1) ...[
                const SizedBox(height: AppSpacing.s2),
                for (final r in daily.recipients)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '${r.displayName}: ${r.displayLabel}',
                      style: typography.labelBadge,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s4,
        vertical: AppSpacing.s2,
      ),
      child: isLargeText
          ? cardContent
          : Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 54),
                  child: Padding(
                    padding: const EdgeInsets.only(
                      top: AppSpacing.s3,
                      right: AppSpacing.s2,
                    ),
                    child: Text(
                      _formatLocalTime(daily.scheduledAt),
                      style: typography.timeTabular,
                    ),
                  ),
                ),
                Expanded(child: cardContent),
              ],
            ),
    );
  }
}
