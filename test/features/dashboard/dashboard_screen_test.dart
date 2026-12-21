import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/dashboard/presentation/dashboard_screen.dart';

void main() {
  testWidgets(
      'DashboardScreen marks scheduled calendar dates and shows selected day schedules',
      (tester) async {
    final today = DateTime(2026, 12, 21, 9, 0);
    final markedFuture = DateTime(2026, 12, 25, 10, 30);
    BatteryMode mode = BatteryMode.normal;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => MaterialApp(
          theme: AppTheme.light(),
          home: DashboardScreen(
            displayName: 'Alex',
            today: today,
            dailies: [
              DailyViewModel(
                id: 'd1',
                title: 'Morning Stretch',
                scheduledAt: today.toUtc(),
                alarmType: DailyAlarmType.ping,
                isCreator: true,
              ),
              DailyViewModel(
                id: 'd2',
                title: 'Holiday Brunch',
                scheduledAt: markedFuture.toUtc(),
                alarmType: DailyAlarmType.voiceAlarm,
                isCreator: true,
              ),
            ],
            currentBatteryMode: mode,
            pendingApprovalCount: 1,
            groupCount: 1,
            onSelectBatteryMode: (next) => setState(() => mode = next),
            onCreateDailyForDate: (_) {},
            onOpenDaily: (_) {},
            onOpenTimeline: () {},
            onOpenApprovals: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Alex'), findsOneWidget);
    expect(find.byKey(const ValueKey<String>('calendar_mark_2026-12-21')),
        findsOneWidget);
    expect(find.byKey(const ValueKey<String>('calendar_mark_2026-12-25')),
        findsOneWidget);
    expect(find.byKey(const ValueKey<String>('calendar_mark_2026-12-22')),
        findsNothing);
    expect(find.text('Morning Stretch'), findsOneWidget);

    await tester.ensureVisible(
      find.byKey(const ValueKey<String>('calendar_day_2026-12-25')),
    );
    await tester.tap(
      find.byKey(const ValueKey<String>('calendar_day_2026-12-25')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Holiday Brunch'), findsOneWidget);
    expect(find.text('Morning Stretch'), findsNothing);

    await tester.ensureVisible(find.text('Survival Mode'));
    await tester.tap(find.text('Survival Mode'));
    await tester.pumpAndSettle();
    expect(mode, BatteryMode.survival);
  });
}
