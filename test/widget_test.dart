import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/app/app.dart';

void main() {
  testWidgets('SharedDailiesApp boots to AuthScreen cleanly', (tester) async {
    await tester.pumpWidget(const SharedDailiesApp());
    await tester.pumpAndSettle();

    expect(find.text('Shared Dailies'), findsOneWidget);
    expect(find.text('Continue with email'), findsOneWidget);
  });
}
