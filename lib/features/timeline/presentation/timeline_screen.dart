import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../auth/domain/user_profile.dart';
import '../../dailies/domain/daily_view_model.dart';
import '../../groups/data/group_repository.dart';
import 'widgets/battery_status_bar.dart';
import 'widgets/day_strip.dart';
import 'widgets/timeline_daily_card.dart';

enum _TimelineQuickFilter {
  all('All Alerts'),
  voice('Voice'),
  essential('Essential'),
  pending('To Do');

  const _TimelineQuickFilter(this.label);
  final String label;
}

/// Unified Timeline (/timeline) defaulting to "All" (Personal + all Groups)
/// with Group filter chips, Day Strip, search/filter bar, Battery Status,
/// and interactive completion / checklist toggles.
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
    this.onToggleCompleted,
    this.onToggleChecklistItem,
    this.batteryMembers = const <MemberBatteryStatus>[],
    this.onSelectBatteryMode,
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
  final ValueChanged<DailyViewModel>? onToggleCompleted;
  final void Function(DailyViewModel daily, String itemId)?
      onToggleChecklistItem;
  final List<MemberBatteryStatus> batteryMembers;
  final ValueChanged<BatteryMode>? onSelectBatteryMode;

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen> {
  final _searchController = TextEditingController();
  String? _selectedGroupId; // null == "All"
  late DateTime _selectedDay;
  bool _showSearch = false;
  String _query = '';
  _TimelineQuickFilter _quickFilter = _TimelineQuickFilter.all;

  @override
  void initState() {
    super.initState();
    _selectedDay = DayStrip.dateOnly(widget.anchorToday);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final isSurvivalMode = widget.currentBatteryMode == BatteryMode.survival;
    final batteryColor = _batteryAccent(context, widget.currentBatteryMode);
    final isLargeText = MediaQuery.textScalerOf(context).scale(1.0) >= 1.4;
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    final filtered = widget.dailies.where((daily) {
      final localDay = DayStrip.dateOnly(daily.scheduledAt.toLocal());
      if (localDay != _selectedDay) return false;
      if (_selectedGroupId != null && daily.groupId != _selectedGroupId) {
        return false;
      }
      switch (_quickFilter) {
        case _TimelineQuickFilter.all:
          break;
        case _TimelineQuickFilter.voice:
          if (daily.alarmType != DailyAlarmType.voiceAlarm) return false;
        case _TimelineQuickFilter.essential:
          if (!daily.isEssential) return false;
        case _TimelineQuickFilter.pending:
          if (daily.isCompleted) return false;
      }
      if (_query.isNotEmpty) {
        final q = _query.toLowerCase();
        final inTitle = daily.title.toLowerCase().contains(q);
        final inNote = (daily.noteText ?? '').toLowerCase().contains(q);
        if (!inTitle && !inNote) return false;
      }
      return true;
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));

    return FocusTraversalGroup(
      policy: OrderedTraversalPolicy(),
      child: Scaffold(
        appBar: PreferredSize(
          preferredSize: Size.fromHeight(scaledToolbarHeight),
          child: FocusTraversalOrder(
            order: const NumericFocusOrder(0),
            child: AppBar(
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
                  padding: isLargeText
                      ? const EdgeInsets.all(AppSpacing.s2)
                      : const EdgeInsets.symmetric(
                          horizontal: AppSpacing.s3,
                          vertical: AppSpacing.s2,
                        ),
                  semanticLabel:
                      'Your Battery Status: ${widget.currentBatteryMode.label}. Activate to switch.',
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _batteryIcon(widget.currentBatteryMode),
                        size: 16,
                        color: colors.textPrimary,
                      ),
                      if (!isLargeText) ...[
                        const SizedBox(width: AppSpacing.s1),
                        Text(
                          widget.currentBatteryMode.label,
                          style: typography.labelBadge.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                TactilePressable(
                  onPressed: widget.onQuickVoiceAlarm,
                  semanticLabel: 'Record quick voice alarm',
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  child: Icon(Icons.mic_none_rounded, color: colors.accentPrimary),
                ),
                TactilePressable(
                  onPressed: () {
                    setState(() {
                      _showSearch = !_showSearch;
                      if (!_showSearch) {
                        _searchController.clear();
                        _query = '';
                      }
                    });
                  },
                  semanticLabel: _showSearch ? 'Close search' : 'Search Dailies',
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  child: Icon(
                    _showSearch ? Icons.close_rounded : Icons.search_rounded,
                    color: colors.textPrimary,
                  ),
                ),
                TactilePressable(
                  onPressed: widget.onOpenSettings,
                  semanticLabel: 'Group and guardrails settings',
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  child: Icon(Icons.tune_rounded, color: colors.textPrimary),
                ),
                const SizedBox(width: AppSpacing.s1),
              ],
            ),
          ),
        ),
        body: FocusTraversalOrder(
          order: const NumericFocusOrder(1),
          child: Column(
            children: [
              if (_showSearch)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.s4,
                    0,
                    AppSpacing.s4,
                    AppSpacing.s2,
                  ),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value.trim()),
                    decoration: const InputDecoration(
                      labelText: 'Search Dailies',
                      hintText: 'Title or note keyword...',
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                  ),
                ),
              if (widget.batteryMembers.isNotEmpty)
                BatteryStatusBar(
                  members: widget.batteryMembers,
                  onSwitchMyBatteryMode: widget.onSelectBatteryMode ??
                      (_) => widget.onBatteryModeTap(),
                ),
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
                      TactilePressable(
                        selected: _selectedGroupId == null,
                        onPressed: () =>
                            setState(() => _selectedGroupId = null),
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
                      for (final group in widget.groups) ...[
                        const SizedBox(width: AppSpacing.s2),
                        TactilePressable(
                          selected: _selectedGroupId == group.id,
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
                      ],
                      const SizedBox(width: AppSpacing.s2),
                      for (final filter in _TimelineQuickFilter.values)
                        if (filter != _TimelineQuickFilter.all) ...[
                          Padding(
                            padding: const EdgeInsets.only(right: AppSpacing.s2),
                            child: TactilePressable(
                              selected: _quickFilter == filter,
                              onPressed: () => setState(() {
                                _quickFilter = _quickFilter == filter
                                    ? _TimelineQuickFilter.all
                                    : filter;
                              }),
                              backgroundColor: _quickFilter == filter
                                  ? colors.batterySurvival.withValues(
                                      alpha: 0.18,
                                    )
                                  : colors.bgSurface,
                              side: BorderSide(
                                color: _quickFilter == filter
                                    ? colors.batterySurvival
                                    : colors.borderControl,
                              ),
                              borderRadius: 999,
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.s3,
                                vertical: AppSpacing.s2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (_quickFilter == filter) ...[
                                    Icon(
                                      Icons.check,
                                      size: 16,
                                      color: colors.textPrimary,
                                    ),
                                    const SizedBox(width: AppSpacing.s1),
                                  ],
                                  Text(
                                    filter.label,
                                    style: typography.labelBadge.copyWith(
                                      color: colors.textPrimary,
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
                    backgroundColor: colors.statusWarning.withValues(
                      alpha: 0.14,
                    ),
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
              Semantics(
                container: true,
                liveRegion: true,
                label: '${filtered.length} Dailies shown for selected date',
                child: const SizedBox(
                  width: double.infinity,
                  height: AppSpacing.s2,
                ),
              ),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.s6),
                          child: Container(
                            padding: const EdgeInsets.all(AppSpacing.s6),
                            decoration: BoxDecoration(
                              color: colors.bgSurface,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusLg,
                              ),
                              border: Border.all(color: colors.borderHairline),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.wb_sunny_outlined,
                                  size: 32,
                                  color: colors.accentPrimary,
                                ),
                                const SizedBox(height: AppSpacing.s3),
                                Semantics(
                                  header: true,
                                  child: Text(
                                    'No Dailies scheduled for this day.',
                                    textAlign: TextAlign.center,
                                    style: typography.cardTitle,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  'Tap below to schedule a personal or shared reminder.',
                                  textAlign: TextAlign.center,
                                  style: typography.bodyBase.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s4),
                                TactilePressable(
                                  onPressed: widget.onCreateDaily,
                                  backgroundColor: colors.accentPrimary,
                                  child: Text(
                                    'Add a Daily',
                                    style: typography.labelBadge.copyWith(
                                      color: colors.accentPrimaryOn,
                                    ),
                                  ),
                                ),
                              ],
                            ),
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
                            onToggleCompleted: widget.onToggleCompleted == null
                                ? null
                                : () => widget.onToggleCompleted!(daily),
                            onToggleChecklistItem:
                                widget.onToggleChecklistItem == null
                                    ? null
                                    : (itemId) => widget.onToggleChecklistItem!(
                                          daily,
                                          itemId,
                                        ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        floatingActionButton: FocusTraversalOrder(
          order: const NumericFocusOrder(2),
          child: MergeSemantics(
            child: Semantics(
              onLongPress: widget.onQuickVoiceAlarm,
              onLongPressHint: 'record quick voice alarm',
              child: GestureDetector(
                excludeFromSemantics: true,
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
          ),
        ),
      ),
    );
  }
}
