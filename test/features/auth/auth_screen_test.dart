import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/auth/presentation/auth_screen.dart';

void main() {
  testWidgets('AuthScreen transitions from email send to 6-digit OTP entry',
      (tester) async {
    String? sentEmail;
    String? verifiedCode;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: AuthScreen(
          onSendEmailOtp: (email) async => sentEmail = email,
          onVerifyEmailOtp: (email, code) async => verifiedCode = code,
          onGoogleSignIn: () async {},
          onAppleSignIn: () async {},
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'alex@example.com');
    await tester.tap(find.text('Continue with email'));
    await tester.pumpAndSettle();

    expect(sentEmail, 'alex@example.com');
    expect(find.text('Verify code'), findsOneWidget);

    await tester.enterText(find.byType(TextField).last, '654321');
    await tester.tap(find.text('Verify code'));
    await tester.pumpAndSettle();

    expect(verifiedCode, '654321');
  });

  testWidgets('AuthScreen buttons meet minimum 44x44 touch target',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: AuthScreen(
          onSendEmailOtp: (_) async {},
          onVerifyEmailOtp: (_, _) async {},
          onGoogleSignIn: () async {},
          onAppleSignIn: () async {},
        ),
      ),
    );

    for (final label in const [
      'Continue with email',
      'Continue with Google',
      'Continue with Apple',
    ]) {
      final size = tester.getSize(find.text(label).first);
      expect(size.height, greaterThan(0));
      final box = tester.getSize(
        find.ancestor(
          of: find.text(label),
          matching: find.byType(ConstrainedBox),
        ).first,
      );
      expect(box.height, greaterThanOrEqualTo(44));
      expect(box.width, greaterThanOrEqualTo(44));
    }
  });
}
