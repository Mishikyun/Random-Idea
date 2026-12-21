import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';

/// Monthly Warm & Tactile calendar displaying schedule mark dots under any date
/// that has 1+ Dailies scheduled.
class ScheduledMonthCalendar extends StatelessWidget {
  const ScheduledMonthCalendar({
    super.key,
    required this.focusedMonth,
    required this.selectedDay,
    required this.today,
    required this.scheduledCounts,
    required this.onSelectDay,
    required this.onChangeMonth,
  });

  final DateTime focusedMonth;
  final DateTime selectedDay;
  final DateTime today;
  final Map<DateTime, int> scheduledCounts;
  final ValueChanged<DateTime> onSelectDay;
  final ValueChanged<DateTime> onChangeMonth;

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static const _monthsFull = <String>[
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const _weekdaysShort = <String>[
    'Sun',
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
  ];

  static const _weekdaysFull = <String>[
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final isLargeText = textScale >= 1.4;

    final monthStart = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingEmpty = monthStart.weekday % 7; // Sun=0 .. Sat=6
    final totalCells = ((leadingEmpty + daysInMonth + 6) ~/ 7) * 7;

    final normalizedToday = dateOnly(today);
    final normalizedSelected = dateOnly(selectedDay);
    final showTodayJump = focusedMonth.year != normalizedToday.year ||
        focusedMonth.month != normalizedToday.month ||
        normalizedSelected != normalizedToday;

    final todayButton = TactilePressable(
      onPressed: () {
        onChangeMonth(
          DateTime(normalizedToday.year, normalizedToday.month, 1),
        );
        onSelectDay(normalizedToday);
      },
      backgroundColor: colors.bgSurfaceElevated,
      side: BorderSide(color: colors.borderControl),
      borderRadius: 999,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s3,
        vertical: AppSpacing.s2,
      ),
      semanticLabel: 'Jump to Today',
      child: Text(
        'Today',
        style: typography.labelBadge.copyWith(color: colors.textPrimary),
      ),
    );

    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: colors.borderHairline),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s2,
          vertical: AppSpacing.s4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                TactilePressable(
                  onPressed: () => onChangeMonth(
                    DateTime(focusedMonth.year, focusedMonth.month - 1, 1),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  semanticLabel: 'Previous month',
                  child: Icon(
                    Icons.chevron_left_rounded,
                    color: colors.textPrimary,
                  ),
                ),
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(
                      '${_monthsFull[focusedMonth.month - 1]} ${focusedMonth.year}',
                      textAlign: TextAlign.center,
                      style: typography.cardTitle,
                    ),
                  ),
                ),
                if (showTodayJump && !isLargeText) todayButton,
                TactilePressable(
                  onPressed: () => onChangeMonth(
                    DateTime(focusedMonth.year, focusedMonth.month + 1, 1),
                  ),
                  padding: const EdgeInsets.all(AppSpacing.s2),
                  semanticLabel: 'Next month',
                  child: Icon(
                    Icons.chevron_right_rounded,
                    color: colors.textPrimary,
                  ),
                ),
              ],
            ),
            if (showTodayJump && isLargeText) ...[
              const SizedBox(height: AppSpacing.s2),
              Center(child: todayButton),
            ],
            const SizedBox(height: AppSpacing.s2),
            Row(
              children: [
                for (final name in _weekdaysShort)
                  Expanded(
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          name,
                          style: typography.labelBadge.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.s2),
            for (var rowStart = 0; rowStart < totalCells; rowStart += 7)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s1),
                child: Row(
                  children: [
                    for (var col = 0; col < 7; col++)
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final cellIndex = rowStart + col;
                            final dayNumber = cellIndex - leadingEmpty + 1;
                            if (dayNumber < 1 || dayNumber > daysInMonth) {
                              return const SizedBox(height: 46);
                            }

                            final day = DateTime(
                              focusedMonth.year,
                              focusedMonth.month,
                              dayNumber,
                            );
                            final count = scheduledCounts[day] ?? 0;
                            final isSelected = day == normalizedSelected;
                            final isToday = day == normalizedToday;
                            final weekdayName = _weekdaysFull[day.weekday - 1];
                            final monthName = _monthsFull[day.month - 1];
                            final scheduleText = count == 0
                                ? 'no schedules'
                                : '$count scheduled';

                            final dotColor = isSelected
                                ? colors.accentPrimaryOn
                                : colors.accentPrimary;
                            final dotCount = count.clamp(0, 3);
                            final keyTag =
                                '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';

                            final shape = RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              side: isToday && !isSelected
                                  ? BorderSide(
                                      color: colors.accentPrimary,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            );

                            return Semantics(
                              selected: isSelected,
                              button: true,
                              label:
                                  '${isToday ? "Today, " : ""}$weekdayName, $monthName $dayNumber, $scheduleText',
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                child: Material(
                                  color: isSelected
                                      ? colors.accentPrimary
                                      : isToday
                                          ? colors.bgSurfaceElevated
                                          : Colors.transparent,
                                  shape: shape,
                                  child: InkWell(
                                    key: ValueKey<String>(
                                      'calendar_day_$keyTag',
                                    ),
                                    customBorder: shape,
                                    onTap: () => onSelectDay(day),
                                    child: ExcludeSemantics(
                                      child: ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          minHeight: 46,
                                          minWidth: 44,
                                        ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: AppSpacing.s1,
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            FittedBox(
                                              fit: BoxFit.scaleDown,
                                              child: Text(
                                                '$dayNumber',
                                                style: typography.timeTabular
                                                    .copyWith(
                                                  color: isSelected
                                                      ? colors.accentPrimaryOn
                                                      : colors.textPrimary,
                                                  fontWeight:
                                                      isSelected || isToday
                                                          ? FontWeight.w700
                                                          : FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            SizedBox(
                                              height: 6,
                                              child: dotCount > 0
                                                  ? Row(
                                                      key: ValueKey<String>(
                                                        'calendar_mark_$keyTag',
                                                      ),
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      children: [
                                                        for (var d = 0;
                                                            d < dotCount;
                                                            d++) ...[
                                                          if (d > 0)
                                                            const SizedBox(
                                                              width: 2,
                                                            ),
                                                          Container(
                                                            width: 5,
                                                            height: 5,
                                                            decoration:
                                                                BoxDecoration(
                                                              color: dotColor,
                                                              shape: BoxShape
                                                                  .circle,
                                                            ),
                                                          ),
                                                        ],
                                                      ],
                                                    )
                                                  : null,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            if (scheduledCounts.values.any((c) => c > 0)) ...[
              const SizedBox(height: AppSpacing.s2),
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: colors.accentPrimary,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: Text(
                      'Marked dates have scheduled Dailies',
                      style: typography.labelBadge.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
