import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';
import 'package:shared_dailies/features/alarms/presentation/alarm_overlay_screen.dart';

void main() {
  testWidgets('AlarmOverlayScreen disables Snooze at 3/3 and sends Quick Reply',
      (tester) async {
    String? sentReply;
    var dismissed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: AlarmOverlayScreen(
            alarm: ScheduledAlarmRequest(
              dailyId: 'd1',
              title: 'Catch early train',
              senderName: 'Sam',
              noteText: 'Regular note',
              fallbackNoteText: 'Take the later bus instead',
              scheduledAt: DateTime.utc(2026, 12, 21, 6, 30),
              snoozeCount: 3,
            ),
            isSurvivalMode: true,
            onDismiss: () async => dismissed = true,
            onSnooze: () async {},
            onSendQuickReply: (msg) async => sentReply = msg,
          ),
        ),
      ),
    );

    expect(find.text('Take the later bus instead'), findsOneWidget);
    expect(find.text('Max snoozes (3/3)'), findsOneWidget);

    await tester.tap(find.text('Quick Reply'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('On my way!'));
    await tester.pumpAndSettle();
    expect(sentReply, 'On my way!');

    await tester.tap(find.text('Dismiss'));
    await tester.pumpAndSettle();
    expect(dismissed, isTrue);
  });
}
