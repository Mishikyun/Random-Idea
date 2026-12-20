import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';

/// Compact horizontal day strip: Yesterday, Today, Next 7 days + date picker jump.
class DayStrip extends StatelessWidget {
  const DayStrip({
    super.key,
    required this.anchorToday,
    required this.selectedDay,
    required this.onSelectDay,
    required this.onPickAnyDate,
  });

  final DateTime anchorToday;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onPickAnyDate;

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static String _weekdayShort(int weekday) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[(weekday - 1).clamp(0, 6)];
  }

  static String _weekdayFull(int weekday) {
    const names = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return names[(weekday - 1).clamp(0, 6)];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final baseToday = dateOnly(anchorToday);
    final active = dateOnly(selectedDay);

    final days = List<DateTime>.generate(
      9,
      (index) => baseToday.add(Duration(days: index - 1)),
    );

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.s4,
                vertical: AppSpacing.s1,
              ),
              child: Row(
                children: [
                  for (var index = 0; index < days.length; index++) ...[
                    if (index > 0) const SizedBox(width: AppSpacing.s2),
                    Builder(
                      builder: (context) {
                        final day = days[index];
                        final isSelected = day == active;
                        final label = index == 0
                            ? 'Yest'
                            : index == 1
                                ? 'Today'
                                : '${_weekdayShort(day.weekday)} ${day.day}';
                        final spokenLabel = index == 0
                            ? 'Yesterday'
                            : index == 1
                                ? 'Today'
                                : '${_weekdayFull(day.weekday)} ${day.day}';

                        return Semantics(
                          selected: isSelected,
                          child: TactilePressable(
                            onPressed: () => onSelectDay(day),
                            backgroundColor: isSelected
                                ? colors.accentPrimary
                                : colors.bgSurfaceElevated,
                            side: isSelected
                                ? null
                                : BorderSide(color: colors.borderControl),
                            borderRadius: 999,
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.s3,
                              vertical: AppSpacing.s2,
                            ),
                            semanticLabel: 'Show Dailies for $spokenLabel',
                            child: Text(
                              label,
                              style: typography.labelBadge.copyWith(
                                color: isSelected
                                    ? colors.accentPrimaryOn
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.s3),
            child: TactilePressable(
              onPressed: onPickAnyDate,
              backgroundColor: colors.bgSurface,
              side: BorderSide(color: colors.borderControl),
              semanticLabel: 'Jump to date picker',
              padding: const EdgeInsets.all(AppSpacing.s2),
              child: Icon(
                Icons.calendar_today_outlined,
                size: 20,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
