import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/auth/presentation/profile_setup_screen.dart';
import 'package:shared_dailies/features/groups/presentation/group_onboarding_screen.dart';

void main() {
  testWidgets('ProfileSetupScreen renders without overflow at 2.0 text scale',
      (tester) async {
    String? savedName;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: const MediaQueryData(
            size: Size(360, 640),
            textScaler: TextScaler.linear(2.0),
          ),
          child: ProfileSetupScreen(
            detectedTimezone: 'Asia/Manila',
            deviceName: 'Pixel 9',
            onSubmit: (name) async => savedName = name,
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Please enter your name.'), findsOneWidget);

    await tester.ensureVisible(find.byType(TextField));
    await tester.enterText(find.byType(TextField), 'Alex');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(savedName, 'Alex');
  });

  testWidgets('GroupOnboardingScreen renders actions cleanly and surfaces errors',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: GroupOnboardingScreen(
          onCreateGroup: (_) async => throw Exception('Name required'),
          onJoinGroup: (_) async {},
          onSkipToPersonal: () {},
        ),
      ),
    );

    await tester.tap(find.text('Create Group'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Name required'), findsOneWidget);
    expect(find.text('Skip for now (Personal Dailies only)'), findsOneWidget);
  });
}
