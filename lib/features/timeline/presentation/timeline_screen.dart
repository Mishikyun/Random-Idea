import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../auth/domain/user_profile.dart';
import '../../dailies/domain/daily_view_model.dart';
import '../../groups/data/group_repository.dart';
import 'widgets/day_strip.dart';
import 'widgets/timeline_daily_card.dart';

/// Unified Timeline (/timeline) defaulting to "All" (Personal + all Groups)
/// with Group filter chips, Day Strip, and unified Battery Status indicator.
class TimelineScreen extends StatefulWidget {
  const TimelineScreen({
    super.key,
    required this.groups,
    required this.dailies,
    required this.currentBatteryMode,
    required this.pendingApprovalCount,
    required this.anchorToday,
    required this.onBatteryModeTap,
    required this.onOpenPendingApprovals,
    required this.onOpenSettings,
    required this.onCreateDaily,
    required this.onQuickVoiceAlarm,
    required this.onOpenDaily,
    required this.onDuplicateDailyForTomorrow,
    this.onReplayVoiceClip,
  });

  final List<GroupModel> groups;
  final List<DailyViewModel> dailies;
  final BatteryMode currentBatteryMode;
  final int pendingApprovalCount;
  final DateTime anchorToday;
  final VoidCallback onBatteryModeTap;
  final VoidCallback onOpenPendingApprovals;
  final VoidCallback onOpenSettings;
  final VoidCallback onCreateDaily;
  final VoidCallback onQuickVoiceAlarm;
  final ValueChanged<DailyViewModel> onOpenDaily;
  final ValueChanged<DailyViewModel> onDuplicateDailyForTomorrow;
  final ValueChanged<DailyViewModel>? onReplayVoiceClip;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  String? _selectedGroupId; // null == "All"
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    _selectedDay = DayStrip.dateOnly(widget.anchorToday);
  }

  Future<void> _openDatePicker() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDay,
      firstDate: widget.anchorToday.subtract(const Duration(days: 30)),
      lastDate: widget.anchorToday.add(const Duration(days: 365)),
    );
    if (picked != null && mounted) {
      setState(() => _selectedDay = DayStrip.dateOnly(picked));
    }
  }

  Color _batteryAccent(BuildContext context, BatteryMode mode) {
    final colors = context.appColors;
    switch (mode) {
      case BatteryMode.fullSend:
        return colors.batteryFullSend;
      case BatteryMode.normal:
        return colors.batteryNormal;
      case BatteryMode.survival:
        return colors.batterySurvival;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final isSurvivalMode = widget.currentBatteryMode == BatteryMode.survival;
    final batteryColor = _batteryAccent(context, widget.currentBatteryMode);
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    final filtered = widget.dailies.where((daily) {
      final localDay = DayStrip.dateOnly(daily.scheduledAt.toLocal());
      if (localDay != _selectedDay) return false;
      if (_selectedGroupId == null) return true;
      return daily.groupId == _selectedGroupId;
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bgCanvas,
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text('Timeline', style: typography.screenTitle),
        ),
        actions: [
          TactilePressable(
            onPressed: widget.onBatteryModeTap,
            backgroundColor: batteryColor.withValues(alpha: 0.14),
            side: BorderSide(color: batteryColor),
            borderRadius: 999,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.s3,
              vertical: AppSpacing.s2,
            ),
            semanticLabel:
                'Your Battery Status: ${widget.currentBatteryMode.label}. Activate to switch.',
            child: Text(
              widget.currentBatteryMode.label,
              style: typography.labelBadge.copyWith(color: colors.textPrimary),
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
          TactilePressable(
            onPressed: widget.onQuickVoiceAlarm,
            semanticLabel: 'Record quick voice alarm',
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: Icon(Icons.mic_none_rounded, color: colors.accentPrimary),
          ),
          TactilePressable(
            onPressed: widget.onOpenSettings,
            semanticLabel: 'Group and guardrails settings',
            padding: const EdgeInsets.all(AppSpacing.s2),
            child: Icon(Icons.tune_rounded, color: colors.textPrimary),
          ),
          const SizedBox(width: AppSpacing.s2),
        ],
      ),
      body: Column(
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s1,
              ),
              child: Row(
                children: [
                  Semantics(
                    selected: _selectedGroupId == null,
                    child: TactilePressable(
                      onPressed: () => setState(() => _selectedGroupId = null),
                      backgroundColor: _selectedGroupId == null
                          ? colors.accentPrimary
                          : colors.bgSurface,
                      side: _selectedGroupId == null
                          ? null
                          : BorderSide(color: colors.borderControl),
                      borderRadius: 999,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s4,
                        vertical: AppSpacing.s2,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_selectedGroupId == null) ...[
                            Icon(
                              Icons.check,
                              size: 16,
                              color: colors.accentPrimaryOn,
                            ),
                            const SizedBox(width: AppSpacing.s1),
                          ],
                          Text(
                            'All',
                            style: typography.labelBadge.copyWith(
                              color: _selectedGroupId == null
                                  ? colors.accentPrimaryOn
                                  : colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  for (final group in widget.groups) ...[
                    const SizedBox(width: AppSpacing.s2),
                    Semantics(
                      selected: _selectedGroupId == group.id,
                      child: TactilePressable(
                        onPressed: () =>
                            setState(() => _selectedGroupId = group.id),
                        backgroundColor: _selectedGroupId == group.id
                            ? colors.accentPrimary
                            : colors.bgSurface,
                        side: _selectedGroupId == group.id
                            ? null
                            : BorderSide(color: colors.borderControl),
                        borderRadius: 999,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s4,
                          vertical: AppSpacing.s2,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (_selectedGroupId == group.id) ...[
                              Icon(
                                Icons.check,
                                size: 16,
                                color: colors.accentPrimaryOn,
                              ),
                              const SizedBox(width: AppSpacing.s1),
                            ],
                            Text(
                              group.name,
                              style: typography.labelBadge.copyWith(
                                color: _selectedGroupId == group.id
                                    ? colors.accentPrimaryOn
                                    : colors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.s2),
          DayStrip(
            anchorToday: widget.anchorToday,
            selectedDay: _selectedDay,
            onSelectDay: (day) => setState(() => _selectedDay = day),
            onPickAnyDate: _openDatePicker,
          ),
          if (widget.pendingApprovalCount > 0) ...[
            const SizedBox(height: AppSpacing.s2),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s4),
              child: TactilePressable(
                onPressed: widget.onOpenPendingApprovals,
                backgroundColor: colors.statusWarning.withValues(alpha: 0.14),
                side: BorderSide(color: colors.statusWarning),
                child: Row(
                  children: [
                    Icon(
                      Icons.mark_email_unread_outlined,
                      color: colors.statusWarning,
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: Text(
                        '${widget.pendingApprovalCount} alert(s) waiting in Pending Approval',
                        style: typography.labelBadge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.s2),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      'No Dailies scheduled for this day.',
                      style: typography.bodyBase.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filtered.length,
                    itemBuilder: (context, index) {
                      final daily = filtered[index];
                      return TimelineDailyCard(
                        daily: daily,
                        isSurvivalMode: isSurvivalMode,
                        onTap: () => widget.onOpenDaily(daily),
                        onDuplicateForTomorrow: () =>
                            widget.onDuplicateDailyForTomorrow(daily),
                        onReplayVoiceClip: widget.onReplayVoiceClip == null
                            ? null
                            : () => widget.onReplayVoiceClip!(daily),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: Semantics(
        onLongPress: widget.onQuickVoiceAlarm,
        child: GestureDetector(
          onLongPress: widget.onQuickVoiceAlarm,
          child: FloatingActionButton(
            tooltip: 'Add Daily',
            onPressed: widget.onCreateDaily,
            backgroundColor: colors.accentPrimary,
            foregroundColor: colors.accentPrimaryOn,
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }
}
