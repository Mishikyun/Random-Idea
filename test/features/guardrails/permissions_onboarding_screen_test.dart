import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/guardrails/data/device_permissions_service.dart';
import 'package:shared_dailies/features/guardrails/presentation/permissions_onboarding_screen.dart';

class _FakePermissionsService implements DevicePermissionsService {
  bool notifications = false;
  bool exactAlarms = false;

  @override
  Future<DevicePermissionsStatus> getStatus() async {
    return DevicePermissionsStatus(
      notificationsGranted: notifications,
      exactAlarmsGranted: exactAlarms,
    );
  }

  @override
  Future<bool> requestNotifications() async {
    notifications = true;
    return true;
  }

  @override
  Future<bool> requestExactAlarms() async {
    exactAlarms = true;
    return true;
  }
}

void main() {
  testWidgets(
      'PermissionsOnboardingScreen allows proceeding immediately even when permissions are pending',
      (tester) async {
    var continued = false;
    final fake = _FakePermissionsService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: PermissionsOnboardingScreen(
          permissionsService: fake,
          onContinue: () => continued = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alarm & Notification Permissions'), findsOneWidget);
    expect(find.text('Needed'), findsNWidgets(2));
    expect(find.text('Set up later'), findsOneWidget);

    await tester.ensureVisible(find.text('Continue to Dashboard'));
    await tester.tap(find.text('Continue to Dashboard'));
    await tester.pumpAndSettle();

    expect(continued, isTrue);
  });

  testWidgets(
      'PermissionsOnboardingScreen updates cards to Enabled when granted',
      (tester) async {
    final fake = _FakePermissionsService();

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: PermissionsOnboardingScreen(
          permissionsService: fake,
          onContinue: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Enable Notifications'));
    await tester.tap(find.text('Enable Notifications'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Enable Exact Alarms'));
    await tester.tap(find.text('Enable Exact Alarms'));
    await tester.pumpAndSettle();

    expect(find.text('Enabled'), findsNWidgets(2));
    expect(find.text('Notifications Enabled'), findsOneWidget);
    expect(find.text('Exact Alarms Enabled'), findsOneWidget);
    expect(find.text('Set up later'), findsNothing);
  });
}
