import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/alarms/domain/alarm_models.dart';
import 'package:shared_dailies/features/guardrails/presentation/guardrails_settings_screen.dart';
import 'package:shared_dailies/features/guardrails/presentation/pending_approvals_screen.dart';

void main() {
  testWidgets(
      'GuardrailsSettingsScreen supports Active Device switch, permissions, and Delete Account dialog',
      (tester) async {
    var switchedDevice = false;
    var deletedConfirmed = false;
    bool? updatedPermission;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: GuardrailsSettingsScreen(
          activeDeviceName: 'Old iPad',
          isThisPhoneActiveDevice: false,
          timezone: 'Asia/Manila',
          quietHoursEnabled: true,
          quietHoursStart: '22:30',
          quietHoursEnd: '07:00',
          inviteCode: 'ABCD-2345',
          memberCount: 2,
          permissions: const [
            SenderPermissionEntry(
              groupId: 'g1',
              groupName: 'Home',
              senderId: 'u2',
              senderName: 'Sam',
              allowDirectAlarms: true,
            ),
          ],
          onMakeThisMyAlarmDevice: () => switchedDevice = true,
          onToggleQuietHours: (_) {},
          onToggleSenderPermission: (_, allow) => updatedPermission = allow,
          onLeaveGroup: () {},
          onDeleteAccount: () async => deletedConfirmed = true,
        ),
      ),
    );

    await tester.tap(find.text('Make this my alarm device'));
    expect(switchedDevice, isTrue);

    await tester.ensureVisible(find.text('Ask me to accept first'));
    await tester.tap(find.text('Ask me to accept first'));
    expect(updatedPermission, isFalse);

    await tester.ensureVisible(find.text('Delete Account'));
    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();

    expect(find.text('Delete account?'), findsOneWidget);
    await tester.tap(find.text('Delete Account').last);
    await tester.pumpAndSettle();
    expect(deletedConfirmed, isTrue);
  });

  testWidgets('PendingApprovalsScreen handles Accept & Arm and Decline',
      (tester) async {
    String? acceptedId;
    String? declinedId;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: PendingApprovalsScreen(
          pendingItems: [
            ScheduledAlarmRequest(
              dailyId: 'd-pending',
              title: 'Morning Run',
              senderName: 'Sam',
              noteText: 'Meet at park gate',
              scheduledAt: DateTime.utc(2026, 12, 21, 6, 0),
            ),
          ],
          onAccept: (item) async => acceptedId = item.dailyId,
          onDecline: (item) async => declinedId = item.dailyId,
        ),
      ),
    );

    await tester.tap(find.text('Accept & Arm'));
    expect(acceptedId, 'd-pending');

    await tester.tap(find.text('Decline'));
    expect(declinedId, 'd-pending');
  });
}
