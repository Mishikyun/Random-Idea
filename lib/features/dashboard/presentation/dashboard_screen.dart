import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../auth/domain/user_profile.dart';
import '../../dailies/domain/daily_view_model.dart';
import 'widgets/scheduled_month_calendar.dart';

/// Main Dashboard (/dashboard) featuring personalized greeting, Battery Status switcher,
/// Survival-aware Gentle Rhythm progress, overview metrics, marked monthly Calendar,
/// and the selected date's schedule list.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.displayName,
    required this.today,
    required this.dailies,
    required this.currentBatteryMode,
    required this.pendingApprovalCount,
    required this.groupCount,
    required this.onSelectBatteryMode,
    required this.onCreateDailyForDate,
    required this.onOpenDaily,
    required this.onOpenTimeline,
    required this.onOpenApprovals,
    this.onToggleCompleted,
    this.onOpenActivity,
  });

  final String displayName;
  final DateTime today;
  final List<DailyViewModel> dailies;
  final BatteryMode currentBatteryMode;
  final int pendingApprovalCount;
  final int groupCount;
  final ValueChanged<BatteryMode> onSelectBatteryMode;
  final ValueChanged<DateTime> onCreateDailyForDate;
  final ValueChanged<DailyViewModel> onOpenDaily;
  final VoidCallback onOpenTimeline;
  final VoidCallback onOpenApprovals;
  final ValueChanged<DailyViewModel>? onToggleCompleted;
  final VoidCallback? onOpenActivity;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late DateTime _selectedDay;
  late DateTime _focusedMonth;

  @override
  void initState() {
    super.initState();
    _selectedDay = ScheduledMonthCalendar.dateOnly(widget.today);
    _focusedMonth = DateTime(_selectedDay.year, _selectedDay.month, 1);
  }

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 18) return 'Good afternoon';
    return 'Good evening';
  }

  String _formatDateHeading(DateTime day) {
    final baseToday = ScheduledMonthCalendar.dateOnly(widget.today);
    if (day == baseToday) return 'Today';
    if (day == baseToday.add(const Duration(days: 1))) return 'Tomorrow';
    if (day == baseToday.subtract(const Duration(days: 1))) return 'Yesterday';
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${weekdays[day.weekday - 1]}, ${months[day.month - 1]} ${day.day}';
  }

  String _formatLocalTime(DateTime utcOrLocal) {
    final local = utcOrLocal.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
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

  IconData _batteryIcon(BatteryMode mode) {
    switch (mode) {
      case BatteryMode.fullSend:
        return Icons.bolt_rounded;
      case BatteryMode.normal:
        return Icons.wb_sunny_outlined;
      case BatteryMode.survival:
        return Icons.nights_stay_outlined;
    }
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
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isLargeText = textScale >= 1.4;
    final isVeryLargeText = textScale >= 1.5;
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    final normalizedToday = ScheduledMonthCalendar.dateOnly(widget.today);
    final isSurvivalMode = widget.currentBatteryMode == BatteryMode.survival;

    final scheduledCounts = <DateTime, int>{};
    for (final daily in widget.dailies) {
      final key = ScheduledMonthCalendar.dateOnly(daily.scheduledAt.toLocal());
      scheduledCounts[key] = (scheduledCounts[key] ?? 0) + 1;
    }

    final todayDailies = widget.dailies
        .where(
          (d) =>
              ScheduledMonthCalendar.dateOnly(d.scheduledAt.toLocal()) ==
              normalizedToday,
        )
        .toList();
    final rhythmGoalList = isSurvivalMode
        ? todayDailies.where((d) => d.isEssential).toList()
        : todayDailies;
    final rhythmDone = rhythmGoalList.where((d) => d.isCompleted).length;
    final rhythmTotal = rhythmGoalList.length;

    final selectedDailies = widget.dailies
        .where(
          (d) =>
              ScheduledMonthCalendar.dateOnly(d.scheduledAt.toLocal()) ==
              _selectedDay,
        )
        .toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    final todayCount = scheduledCounts[normalizedToday] ?? 0;
    final armedCount = widget.dailies
        .where((d) => d.alarmType != DailyAlarmType.silent)
        .length;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text('Dashboard', style: typography.screenTitle),
        ),
        actions: [
          if (widget.onOpenActivity != null)
            TactilePressable(
              onPressed: widget.onOpenActivity,
              padding: const EdgeInsets.all(AppSpacing.s2),
              semanticLabel: 'Activity log',
              child: Icon(
                Icons.history_rounded,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
          TactilePressable(
            onPressed: widget.onOpenTimeline,
            padding: isLargeText
                ? const EdgeInsets.all(AppSpacing.s2)
                : const EdgeInsets.symmetric(
                    horizontal: AppSpacing.s3,
                    vertical: AppSpacing.s2,
                  ),
            semanticLabel: 'Open Timeline view',
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.view_agenda_outlined,
                  size: 18,
                  color: colors.accentPrimary,
                ),
                if (!isLargeText) ...[
                  const SizedBox(width: AppSpacing.s1),
                  Text(
                    'Timeline',
                    style: typography.labelBadge.copyWith(
                      color: colors.accentPrimary,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.s2),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  '${_greeting(widget.today)}, ${widget.displayName}',
                  style: typography.screenTitle,
                ),
              ),
              const SizedBox(height: AppSpacing.s1),
              Text(
                widget.groupCount > 0
                    ? '${widget.groupCount} active circle${widget.groupCount == 1 ? '' : 's'} • Tap a date to inspect schedules'
                    : 'Personal workspace • Tap any date to inspect or add a Daily',
                style: typography.bodyBase.copyWith(
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: colors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Your Battery Status', style: typography.labelBadge),
                    const SizedBox(height: AppSpacing.s2),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: BatteryMode.values.map((mode) {
                        final selected = widget.currentBatteryMode == mode;
                        final accent = _batteryAccent(context, mode);
                        return TactilePressable(
                          selected: selected,
                          onPressed: () => widget.onSelectBatteryMode(mode),
                          backgroundColor: selected
                              ? accent.withValues(alpha: 0.16)
                              : colors.bgSurfaceElevated,
                          side: BorderSide(
                            color: selected ? accent : colors.borderControl,
                            width: selected ? 1.5 : 1,
                          ),
                          borderRadius: 999,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s2,
                          ),
                          semanticLabel: 'Battery status ${mode.label}',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (selected) ...[
                                Icon(
                                  Icons.check,
                                  size: 16,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: AppSpacing.s1),
                              ],
                              Icon(
                                _batteryIcon(mode),
                                size: 16,
                                color: colors.textPrimary,
                              ),
                              const SizedBox(width: AppSpacing.s1),
                              Flexible(
                                child: Text(
                                  mode.label,
                                  softWrap: true,
                                  style: typography.labelBadge.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s3),
              Container(
                padding: const EdgeInsets.all(AppSpacing.s4),
                decoration: BoxDecoration(
                  color: isSurvivalMode
                      ? colors.batterySurvival.withValues(alpha: 0.12)
                      : colors.bgSurface,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(
                    color: isSurvivalMode
                        ? colors.batterySurvival
                        : colors.borderHairline,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s1,
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          isSurvivalMode
                              ? 'Gentle Rhythm (Essential focus)'
                              : 'Today\'s Gentle Rhythm',
                          style: typography.cardTitle,
                        ),
                        Text(
                          '$rhythmDone / $rhythmTotal done',
                          style: typography.timeTabular,
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: colors.borderControl),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          minHeight: 8,
                          semanticsLabel: isSurvivalMode
                              ? 'Essential daily completion progress, $rhythmDone of $rhythmTotal done'
                              : 'Daily completion progress, $rhythmDone of $rhythmTotal done',
                          value: rhythmTotal == 0
                              ? 0
                              : (rhythmDone / rhythmTotal).clamp(0.0, 1.0),
                          color: isSurvivalMode
                              ? colors.batterySurvival
                              : colors.statusSynced,
                          backgroundColor: colors.bgCanvas,
                        ),
                      ),
                    ),
                    if (isSurvivalMode) ...[
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Survival Mode: focusing on Essential Dailies only.',
                        style: typography.labelBadge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              if (isVeryLargeText)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _StatTile(
                      label: 'Today',
                      value: '$todayCount',
                      icon: Icons.today_outlined,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    _StatTile(
                      label: 'Armed',
                      value: '$armedCount',
                      icon: Icons.alarm_on_outlined,
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    _StatTile(
                      label: 'Approvals',
                      value: '${widget.pendingApprovalCount}',
                      icon: Icons.mark_email_unread_outlined,
                      onTap: widget.onOpenApprovals,
                      semanticLabel:
                          'Approvals, ${widget.pendingApprovalCount} pending',
                    ),
                  ],
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: _StatTile(
                        label: 'Today',
                        value: '$todayCount',
                        icon: Icons.today_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: _StatTile(
                        label: 'Armed',
                        value: '$armedCount',
                        icon: Icons.alarm_on_outlined,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.s2),
                    Expanded(
                      child: _StatTile(
                        label: 'Approvals',
                        value: '${widget.pendingApprovalCount}',
                        icon: Icons.mark_email_unread_outlined,
                        onTap: widget.onOpenApprovals,
                        semanticLabel:
                            'Approvals, ${widget.pendingApprovalCount} pending',
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: AppSpacing.s4),
              ScheduledMonthCalendar(
                focusedMonth: _focusedMonth,
                selectedDay: _selectedDay,
                today: normalizedToday,
                scheduledCounts: scheduledCounts,
                onSelectDay: (day) {
                  setState(() {
                    _selectedDay = day;
                    _focusedMonth = DateTime(day.year, day.month, 1);
                  });
                },
                onChangeMonth: (month) => setState(() => _focusedMonth = month),
              ),
              const SizedBox(height: AppSpacing.s5),
              Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      container: true,
                      liveRegion: true,
                      child: Text(
                        'Schedule for ${_formatDateHeading(_selectedDay)} (${selectedDailies.length})',
                        style: typography.cardTitle,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  TactilePressable(
                    onPressed: () => widget.onCreateDailyForDate(_selectedDay),
                    backgroundColor: colors.accentPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.s3,
                      vertical: AppSpacing.s2,
                    ),
                    semanticLabel:
                        'Add schedule for ${_formatDateHeading(_selectedDay)}',
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.add,
                          size: 16,
                          color: colors.accentPrimaryOn,
                        ),
                        const SizedBox(width: AppSpacing.s1),
                        Text(
                          'Add',
                          style: typography.labelBadge.copyWith(
                            color: colors.accentPrimaryOn,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s3),
              if (selectedDailies.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s5),
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Text(
                    'No schedules on ${_formatDateHeading(_selectedDay)}. Tap Add to schedule one.',
                    style: typography.bodyBase.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                )
              else
                for (final daily in selectedDailies) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s2),
                    child: Material(
                      color: colors.bgSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        side: BorderSide(color: colors.borderHairline),
                      ),
                      child: InkWell(
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        onTap: () => widget.onOpenDaily(daily),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.s4),
                          child: isVeryLargeText
                              ? Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        if (widget.onToggleCompleted != null) ...[
                                          TactilePressable(
                                            checked: daily.isCompleted,
                                            onPressed: () =>
                                                widget.onToggleCompleted!(daily),
                                            padding: const EdgeInsets.all(
                                              AppSpacing.s2,
                                            ),
                                            semanticLabel: daily.isCompleted
                                                ? 'Mark ${daily.title} incomplete'
                                                : 'Mark ${daily.title} done',
                                            child: Icon(
                                              daily.isCompleted
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                      .radio_button_unchecked_rounded,
                                              color: daily.isCompleted
                                                  ? colors.statusSynced
                                                  : colors.textSecondary,
                                            ),
                                          ),
                                          const SizedBox(width: AppSpacing.s2),
                                        ],
                                        Text(
                                          _formatLocalTime(daily.scheduledAt),
                                          style: typography.timeTabular,
                                        ),
                                        const Spacer(),
                                        Semantics(
                                          label: daily.alarmType.label,
                                          child: Icon(
                                            _alarmIcon(daily.alarmType),
                                            size: 20,
                                            color: colors.accentPrimary,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: AppSpacing.s2),
                                    Text(
                                      daily.title,
                                      style: typography.cardTitle.copyWith(
                                        decoration: daily.isCompleted
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s1),
                                    Text(
                                      '${daily.scopeLabel} • ${daily.alarmType.label}',
                                      style: typography.labelBadge.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                )
                              : Row(
                                  children: [
                                    if (widget.onToggleCompleted != null) ...[
                                      TactilePressable(
                                        checked: daily.isCompleted,
                                        onPressed: () =>
                                            widget.onToggleCompleted!(daily),
                                        padding: const EdgeInsets.all(
                                          AppSpacing.s2,
                                        ),
                                        semanticLabel: daily.isCompleted
                                            ? 'Mark ${daily.title} incomplete'
                                            : 'Mark ${daily.title} done',
                                        child: Icon(
                                          daily.isCompleted
                                              ? Icons.check_circle_rounded
                                              : Icons
                                                  .radio_button_unchecked_rounded,
                                          color: daily.isCompleted
                                              ? colors.statusSynced
                                              : colors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: AppSpacing.s2),
                                    ],
                                    Text(
                                      _formatLocalTime(daily.scheduledAt),
                                      style: typography.timeTabular,
                                    ),
                                    const SizedBox(width: AppSpacing.s3),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            daily.title,
                                            style:
                                                typography.cardTitle.copyWith(
                                              decoration: daily.isCompleted
                                                  ? TextDecoration.lineThrough
                                                  : null,
                                            ),
                                          ),
                                          const SizedBox(height: AppSpacing.s1),
                                          Text(
                                            '${daily.scopeLabel} • ${daily.alarmType.label}',
                                            style:
                                                typography.labelBadge.copyWith(
                                              color: colors.textSecondary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.s2),
                                    Semantics(
                                      label: daily.alarmType.label,
                                      child: Icon(
                                        _alarmIcon(daily.alarmType),
                                        size: 20,
                                        color: colors.accentPrimary,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ),
                ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final interactive = onTap != null;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      side: BorderSide(
        color: interactive ? colors.borderControl : colors.borderHairline,
      ),
    );

    final body = Padding(
      padding: const EdgeInsets.all(AppSpacing.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 18, color: colors.accentPrimary),
              if (interactive) ...[
                const Spacer(),
                Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: colors.textSecondary,
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.s1),
          Text(value, style: typography.screenTitle),
          Text(
            label,
            style: typography.labelBadge.copyWith(
              color: colors.textSecondary,
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: interactive,
      container: true,
      label: semanticLabel,
      child: Material(
        color: colors.bgSurface,
        shape: shape,
        child: interactive
            ? InkWell(
                customBorder: shape,
                onTap: onTap,
                child: ExcludeSemantics(
                  excluding: semanticLabel != null,
                  child: body,
                ),
              )
            : ExcludeSemantics(
                excluding: semanticLabel != null,
                child: body,
              ),
      ),
    );
  }
}
