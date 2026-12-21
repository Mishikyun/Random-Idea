import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/app/app.dart';

void main() {
  testWidgets('SharedDailiesApp boots to AuthScreen cleanly', (tester) async {
    await tester.pumpWidget(const SharedDailiesApp());
    await tester.pumpAndSettle();

    expect(find.text('Shared Dailies'), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  });

  testWidgets(
      'User proceeds from Permissions onboarding to Dashboard, Circles, Timeline, Settings, and Terms',
      (tester) async {
    await tester.pumpWidget(
      const SharedDailiesApp(initialLocation: '/onboarding/permissions'),
    );
    await tester.pumpAndSettle();

    expect(find.text('Alarm & Notification Permissions'), findsOneWidget);
    await tester.ensureVisible(find.text('Continue to Dashboard'));
    await tester.tap(find.text('Continue to Dashboard'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Morning water & sunlight'), findsOneWidget);

    await tester.tap(find.text('Timeline').last);
    await tester.pumpAndSettle();
    expect(find.text('Normal'), findsOneWidget);

    await tester.tap(find.text('Normal'));
    await tester.pumpAndSettle();
    expect(find.text('Survival Mode'), findsOneWidget);

    await tester.tap(find.text('Circles').last);
    await tester.pumpAndSettle();
    expect(find.text('Preview Nightstand Alarm'), findsOneWidget);

    await tester.tap(find.text('Settings').last);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Terms & Conditions'));
    await tester.tap(find.text('Terms & Conditions'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Alarm Delivery & Non-Emergency Disclaimer'),
      findsOneWidget,
    );
  });
}
