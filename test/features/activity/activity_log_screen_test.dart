import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/app/app_session_controller.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/activity/presentation/activity_log_screen.dart';

void main() {
  testWidgets('ActivityLogScreen shows empty state and activity entries cleanly',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const ActivityLogScreen(events: []),
      ),
    );
    expect(find.text('No activity yet'), findsOneWidget);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: ActivityLogScreen(
          events: [
            ActivityEventEntry(
              id: 'e1',
              title: 'Quick Reply sent',
              subtitle: '"On my way!"',
              timestamp: DateTime.utc(2026, 12, 21, 9, 0),
              kind: ActivityEventKind.quickReply,
            ),
          ],
        ),
      ),
    );
    expect(find.text('Quick Reply sent'), findsOneWidget);
    expect(find.text('"On my way!"'), findsOneWidget);
  });
}
