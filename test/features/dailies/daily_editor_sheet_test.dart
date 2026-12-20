import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/dailies/presentation/daily_editor_sheet.dart';

void main() {
  testWidgets('DailyEditorSheet locks schedule/alert for non-creator co-member',
      (tester) async {
    DailyDraftPayload? saved;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: DailyEditorSheet(
          isCreator: false,
          availableGroupNames: const {'g1': 'Home'},
          initialTitle: 'Dinner Prep',
          initialGroupId: 'g1',
          initialNoteText: 'Original note',
          onSave: (payload) async => saved = payload,
        ),
      ),
    );

    expect(
      find.textContaining('Only the creator can change the schedule or alarm'),
      findsOneWidget,
    );

    // Co-member updates note text and saves
    await tester.enterText(
      find.widgetWithText(TextField, 'Little note'),
      'Bring dessert too',
    );
    await tester.ensureVisible(find.text('Save Daily'));
    await tester.tap(find.text('Save Daily'));
    await tester.pumpAndSettle();

    expect(saved?.noteText, 'Bring dessert too');
    expect(saved?.title, 'Dinner Prep');
  });

  testWidgets('DailyEditorSheet allows creator to configure Personal or Shared Daily',
      (tester) async {
    DailyDraftPayload? saved;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.dark(),
        home: DailyEditorSheet(
          isCreator: true,
          availableGroupNames: const {'g1': 'Home'},
          onSave: (payload) async => saved = payload,
        ),
      ),
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Title'),
      'Early Gym',
    );
    await tester.tap(find.text('Home'));
    await tester.tap(find.text('Voice Alarm'));
    await tester.tap(find.text('Also wake me up'));
    await tester.ensureVisible(find.text('Save Daily'));
    await tester.tap(find.text('Save Daily'));
    await tester.pumpAndSettle();

    expect(saved?.title, 'Early Gym');
    expect(saved?.groupId, 'g1');
    expect(saved?.alarmType, DailyAlarmType.voiceAlarm);
    expect(saved?.includeSelfAsRecipient, isTrue);
    expect(saved?.isPersonal, isFalse);
  });
}
