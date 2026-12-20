import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/groups/data/group_repository.dart';
import 'package:shared_dailies/features/timeline/presentation/timeline_screen.dart';

void main() {
  testWidgets(
      'TimelineScreen renders unified All view, Group filter, DayStrip, Survival dimming & multi-recipient summary',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime(2026, 12, 20, 9, 0);
    final tomorrow = today.add(const Duration(days: 1));
    String? duplicatedId;

    final dailies = <DailyViewModel>[
      DailyViewModel(
        id: 'p1',
        title: 'Solo Journal',
        scheduledAt: today,
        alarmType: DailyAlarmType.silent,
        isCreator: true,
        noteText: 'Quiet morning reflection',
        isEssential: false,
      ),
      DailyViewModel(
        id: 's1',
        title: 'Grocery Run',
        scheduledAt: today.add(const Duration(hours: 2)),
        alarmType: DailyAlarmType.voiceAlarm,
        isCreator: true,
        groupId: 'g1',
        groupName: 'Home',
        createdByDeleted: true,
        noteText: 'Buy milk and eggs',
        fallbackNoteText: 'Too tired? Order delivery',
        isEssential: false,
        hasRetainedVoiceClip: false,
        hadVoiceClipExpired: true,
        recipients: const [
          DailyRecipientStatus(
            userId: 'u2',
            displayName: 'Sam',
            syncStatus: RecipientSyncStatus.synced,
          ),
          DailyRecipientStatus(
            userId: 'u3',
            displayName: 'Pat',
            syncStatus: RecipientSyncStatus.pending,
          ),
        ],
      ),
      DailyViewModel(
        id: 't1',
        title: 'Tomorrow Flight',
        scheduledAt: tomorrow,
        alarmType: DailyAlarmType.ping,
        isCreator: true,
        groupId: 'g1',
        groupName: 'Home',
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: TimelineScreen(
          groups: const [
            GroupModel(id: 'g1', name: 'Home', inviteCode: 'ABCD-2345'),
          ],
          dailies: dailies,
          currentBatteryMode: BatteryMode.survival,
          pendingApprovalCount: 1,
          anchorToday: today,
          onBatteryModeTap: () {},
          onOpenPendingApprovals: () {},
          onOpenSettings: () {},
          onCreateDaily: () {},
          onQuickVoiceAlarm: () {},
          onOpenDaily: (_) {},
          onDuplicateDailyForTomorrow: (d) => duplicatedId = d.id,
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Unified All view shows both Personal & Shared Dailies for Today
    expect(find.text('Solo Journal'), findsOneWidget);
    expect(find.text('Grocery Run'), findsOneWidget);
    expect(find.text('Tomorrow Flight'), findsNothing);

    // Survival Mode swaps in fallback note, deleted creator shows Former Member, expired audio labeled
    expect(find.text('Too tired? Order delivery'), findsOneWidget);
    expect(find.text('Former Member'), findsOneWidget);
    expect(find.text('Voice clip expired'), findsOneWidget);
    expect(find.text('1/2 synced ✓'), findsOneWidget);
    expect(find.textContaining('Pending Approval'), findsOneWidget);

    // Tap multi-recipient aggregate badge to expand per-Member status
    await tester.ensureVisible(find.text('1/2 synced ✓'));
    await tester.tap(find.text('1/2 synced ✓'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Sam: Synced to their phone ✓'));
    expect(find.text('Sam: Synced to their phone ✓'), findsOneWidget);
    expect(find.text('Pat: Waiting for connection...'), findsOneWidget);

    // Tap Group chip 'Home' to filter out Personal Daily
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    expect(find.text('Solo Journal'), findsNothing);
    expect(find.text('Grocery Run'), findsOneWidget);

    // Duplicate action
    await tester.ensureVisible(find.text('Duplicate for tomorrow'));
    await tester.tap(find.text('Duplicate for tomorrow'));
    expect(duplicatedId, 's1');
  });
}
