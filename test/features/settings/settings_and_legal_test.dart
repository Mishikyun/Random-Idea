import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/settings/presentation/legal_document_screen.dart';
import 'package:shared_dailies/features/settings/presentation/settings_screen.dart';

void main() {
  testWidgets(
      'SettingsScreen exposes theme switch, Quiet Hours, Terms & Conditions, Privacy Policy, Sign Out, and Delete Account',
      (tester) async {
    ThemeMode selectedTheme = ThemeMode.system;
    bool quietHours = false;
    var openedTerms = false;
    var openedPrivacy = false;

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) => MaterialApp(
          theme: AppTheme.light(),
          home: SettingsScreen(
            displayName: 'Alex',
            timezone: 'Asia/Manila',
            activeDeviceName: 'This phone',
            isThisPhoneActiveDevice: true,
            themeMode: selectedTheme,
            quietHoursEnabled: quietHours,
            quietHoursStart: '22:30',
            quietHoursEnd: '07:00',
            onUpdateDisplayName: (_) async {},
            onMakeThisMyAlarmDevice: () {},
            onChangeThemeMode: (mode) => setState(() => selectedTheme = mode),
            onToggleQuietHours: (val) => setState(() => quietHours = val),
            onUpdateQuietHoursWindow: ({required start, required end}) {},
            onOpenDevicePermissions: () {},
            onOpenGuardrails: () {},
            onOpenTerms: () => openedTerms = true,
            onOpenPrivacy: () => openedPrivacy = true,
            onSignOut: () {},
            onDeleteAccount: () async {},
          ),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Dark'));
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(selectedTheme, ThemeMode.dark);

    await tester.ensureVisible(find.text('Terms & Conditions'));
    await tester.tap(find.text('Terms & Conditions'));
    await tester.pumpAndSettle();
    expect(openedTerms, isTrue);

    await tester.ensureVisible(find.text('Privacy Policy'));
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(openedPrivacy, isTrue);

    await tester.ensureVisible(find.text('Delete Account'));
    await tester.tap(find.text('Delete Account'));
    await tester.pumpAndSettle();
    expect(find.text('Delete account?'), findsOneWidget);
  });

  testWidgets('LegalDocumentScreen renders Terms & Conditions and Privacy Policy content',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const LegalDocumentScreen(type: LegalDocumentType.terms),
      ),
    );
    expect(find.text('Terms & Conditions'), findsOneWidget);
    expect(
      find.textContaining('Alarm Delivery & Non-Emergency Disclaimer'),
      findsOneWidget,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: const LegalDocumentScreen(type: LegalDocumentType.privacy),
      ),
    );
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(
      find.textContaining('No Ad Tracking or Data Sale'),
      findsOneWidget,
    );
  });
}
