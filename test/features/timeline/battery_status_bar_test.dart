import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/timeline/application/survival_mode_filter.dart';
import 'package:shared_dailies/features/timeline/presentation/widgets/battery_status_bar.dart';

void main() {
  group('SurvivalModeFilter & BatteryStatusBar', () {
    test('dims non-essential dailies and swaps fallback notes in survival mode',
        () {
      final nonEssential = DailyViewModel(
        id: 'd1',
        title: 'Clean kitchen',
        scheduledAt: DateTime.utc(2026, 12, 21, 19, 0),
        alarmType: DailyAlarmType.ping,
        isCreator: true,
        noteText: 'Deep clean counters',
        fallbackNoteText: 'Just load the dishwasher',
        isEssential: false,
      );

      expect(
        SurvivalModeFilter.isDimmedInSurvival(nonEssential, BatteryMode.normal),
        isFalse,
      );
      expect(
        SurvivalModeFilter.isDimmedInSurvival(
          nonEssential,
          BatteryMode.survival,
        ),
        isTrue,
      );
      expect(
        SurvivalModeFilter.effectiveNote(nonEssential, BatteryMode.survival),
        'Just load the dishwasher',
      );
      expect(
        SurvivalModeFilter.effectiveNote(nonEssential, BatteryMode.fullSend),
        'Deep clean counters',
      );
    });

    testWidgets('BatteryStatusBar cycles current user battery mode on tap',
        (tester) async {
      BatteryMode? next;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: BatteryStatusBar(
              members: const [
                MemberBatteryStatus(
                  userId: 'u1',
                  displayName: 'Alex',
                  batteryMode: BatteryMode.normal,
                  isCurrentUser: true,
                ),
                MemberBatteryStatus(
                  userId: 'u2',
                  displayName: 'Sam',
                  batteryMode: BatteryMode.survival,
                  isCurrentUser: false,
                ),
              ],
              onSwitchMyBatteryMode: (mode) => next = mode,
            ),
          ),
        ),
      );

      expect(find.text('You: Normal'), findsOneWidget);
      expect(find.text('Sam: Survival Mode'), findsOneWidget);

      await tester.tap(find.text('You: Normal'));
      await tester.pumpAndSettle();

      expect(next, BatteryMode.survival);
    });
  });
}
