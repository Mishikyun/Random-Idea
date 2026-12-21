import 'dart:ui' show SemanticsAction;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/app/app_session_controller.dart';
import 'package:shared_dailies/core/theme/app_theme.dart';
import 'package:shared_dailies/core/widgets/tactile_pressable.dart';
import 'package:shared_dailies/features/activity/presentation/activity_log_screen.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/dailies/presentation/daily_editor_sheet.dart';
import 'package:shared_dailies/features/dashboard/presentation/dashboard_screen.dart';
import 'package:shared_dailies/features/groups/data/group_repository.dart';
import 'package:shared_dailies/features/groups/presentation/circles_screen.dart';
import 'package:shared_dailies/features/guardrails/data/device_permissions_service.dart';
import 'package:shared_dailies/features/guardrails/presentation/permissions_onboarding_screen.dart';
import 'package:shared_dailies/features/settings/presentation/legal_document_screen.dart';
import 'package:shared_dailies/features/settings/presentation/settings_screen.dart';
import 'package:shared_dailies/features/timeline/presentation/timeline_screen.dart';

class _StubPermissions implements DevicePermissionsService {
  @override
  Future<DevicePermissionsStatus> getStatus() async =>
      const DevicePermissionsStatus(
        notificationsGranted: false,
        exactAlarmsGranted: true,
      );

  @override
  Future<bool> requestExactAlarms() async => true;

  @override
  Future<bool> requestNotifications() async => true;
}

Widget _wrap360At2x(Widget child) {
  return MediaQuery(
    data: const MediaQueryData(
      size: Size(360, 740),
      textScaler: TextScaler.linear(2.0),
    ),
    child: MaterialApp(
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

void main() {
  final sampleToday = DateTime(2026, 12, 21, 9, 0);
  final sampleDailies = <DailyViewModel>[
    DailyViewModel(
      id: 'd1',
      title: 'Morning Stretch & Hydration',
      scheduledAt: sampleToday.toUtc(),
      alarmType: DailyAlarmType.voiceAlarm,
      isCreator: true,
      groupId: 'g1',
      groupName: 'Morning Crew',
      creatorName: 'Alex',
      isEssential: true,
      hasRetainedVoiceClip: true,
      checklistItems: const [
        DailyChecklistEntry(id: 'c1', label: 'Glass of water', isCompleted: true),
        DailyChecklistEntry(id: 'c2', label: '5m walk', isCompleted: false),
      ],
      recipients: const [
        DailyRecipientStatus(
          userId: 'u1',
          displayName: 'Alex',
          syncStatus: RecipientSyncStatus.synced,
        ),
        DailyRecipientStatus(
          userId: 'u2',
          displayName: 'Sam',
          syncStatus: RecipientSyncStatus.synced,
        ),
      ],
    ),
  ];

  testWidgets('TactilePressable InkWell surface stays >= 44x44 logical px',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: TactilePressable(
              onPressed: () {},
              padding: const EdgeInsets.all(4),
              child: const Icon(Icons.add),
            ),
          ),
        ),
      ),
    );
    final inkSize = tester.getSize(find.byType(InkWell));
    expect(inkSize.width, greaterThanOrEqualTo(44));
    expect(inkSize.height, greaterThanOrEqualTo(44));
  });

  testWidgets(
      'Calendar day cells stay >= 44dp wide and >= 44dp tall on 360dp phone at 2.0x text scale',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      _wrap360At2x(
        DashboardScreen(
          displayName: 'Alexander',
          today: sampleToday,
          dailies: sampleDailies,
          currentBatteryMode: BatteryMode.survival,
          pendingApprovalCount: 2,
          groupCount: 1,
          onSelectBatteryMode: (_) {},
          onCreateDailyForDate: (_) {},
          onOpenDaily: (_) {},
          onOpenTimeline: () {},
          onOpenApprovals: () {},
          onToggleCompleted: (_) {},
          onOpenActivity: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final daySize = tester.getSize(
      find.byKey(const ValueKey<String>('calendar_day_2026-12-21')),
    );
    expect(daySize.width, greaterThanOrEqualTo(44));
    expect(daySize.height, greaterThanOrEqualTo(44));
  });

  testWidgets(
      'TimelineScreen, CirclesScreen, SettingsScreen, LegalDocumentScreen, ActivityLogScreen, PermissionsOnboardingScreen, and DailyEditorSheet render without overflow at 2.0x on 360dp',
      (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final screens = <Widget>[
      TimelineScreen(
        groups: const [
          GroupModel(id: 'g1', name: 'Morning Crew', inviteCode: 'ABCD-2345'),
        ],
        dailies: sampleDailies,
        currentBatteryMode: BatteryMode.survival,
        pendingApprovalCount: 1,
        anchorToday: sampleToday,
        onBatteryModeTap: () {},
        onOpenPendingApprovals: () {},
        onOpenSettings: () {},
        onCreateDaily: () {},
        onQuickVoiceAlarm: () {},
        onOpenDaily: (_) {},
        onDuplicateDailyForTomorrow: (_) {},
        onToggleCompleted: (_) {},
        onToggleChecklistItem: (_, _) {},
      ),
      CirclesScreen(
        groups: const [
          GroupModel(id: 'g1', name: 'Morning Crew', inviteCode: 'ABCD-2345'),
        ],
        pendingApprovalCount: 1,
        onCreateGroup: (_) async {},
        onJoinGroup: (_) async {},
        onLeaveGroup: (_) {},
        onOpenApprovals: () {},
        onPreviewAlarm: () {},
      ),
      SettingsScreen(
        displayName: 'Alexander',
        timezone: 'America/Los_Angeles',
        activeDeviceName: 'Pixel Phone',
        isThisPhoneActiveDevice: false,
        themeMode: ThemeMode.system,
        quietHoursEnabled: true,
        quietHoursStart: '22:30',
        quietHoursEnd: '07:00',
        onUpdateDisplayName: (_) async {},
        onMakeThisMyAlarmDevice: () {},
        onChangeThemeMode: (_) {},
        onToggleQuietHours: (_) {},
        onUpdateQuietHoursWindow: ({required start, required end}) {},
        onOpenDevicePermissions: () {},
        onOpenGuardrails: () {},
        onOpenTerms: () {},
        onOpenPrivacy: () {},
        onSignOut: () {},
        onDeleteAccount: () async {},
      ),
      const LegalDocumentScreen(type: LegalDocumentType.terms),
      ActivityLogScreen(
        events: [
          ActivityEventEntry(
            id: 'e1',
            title: 'Quick Reply sent',
            subtitle: '"On my way!"',
            timestamp: sampleToday.toUtc(),
            kind: ActivityEventKind.quickReply,
          ),
        ],
      ),
      PermissionsOnboardingScreen(
        permissionsService: _StubPermissions(),
        onContinue: () {},
      ),
      DailyEditorSheet(
        isCreator: true,
        availableGroupNames: const {'g1': 'Morning Crew'},
        initialChecklistItems: sampleDailies.first.checklistItems,
        onSave: (_) async {},
        onDelete: () async {},
      ),
    ];

    for (final screen in screens) {
      await tester.pumpWidget(_wrap360At2x(screen));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets(
      'DashboardScreen and TimelineScreen expose SemanticsAction.tap on Calendar cells, Approvals tile, and Checklist items and satisfy labeledTapTargetGuideline',
      (tester) async {
    final handle = tester.ensureSemantics();
    try {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: DashboardScreen(
            displayName: 'Alex',
            today: sampleToday,
            dailies: sampleDailies,
            currentBatteryMode: BatteryMode.normal,
            pendingApprovalCount: 2,
            groupCount: 1,
            onSelectBatteryMode: (_) {},
            onCreateDailyForDate: (_) {},
            onOpenDaily: (_) {},
            onOpenTimeline: () {},
            onOpenApprovals: () {},
            onToggleCompleted: (_) {},
            onOpenActivity: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final daySem = tester.getSemantics(
        find.byKey(const ValueKey<String>('calendar_day_2026-12-21')),
      );
      expect(daySem.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);

      final approvalsSem = tester.getSemantics(
        find.bySemanticsLabel('Approvals, 2 pending'),
      );
      expect(
        approvalsSem.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );

      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: TimelineScreen(
            groups: const [
              GroupModel(
                id: 'g1',
                name: 'Morning Crew',
                inviteCode: 'ABCD-2345',
              ),
            ],
            dailies: sampleDailies,
            currentBatteryMode: BatteryMode.normal,
            pendingApprovalCount: 1,
            anchorToday: sampleToday,
            onBatteryModeTap: () {},
            onOpenPendingApprovals: () {},
            onOpenSettings: () {},
            onCreateDaily: () {},
            onQuickVoiceAlarm: () {},
            onOpenDaily: (_) {},
            onDuplicateDailyForTomorrow: (_) {},
            onToggleCompleted: (_) {},
            onToggleChecklistItem: (_, _) {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      final checklistSem = tester.getSemantics(
        find.bySemanticsLabel('Glass of water'),
      );
      expect(
        checklistSem.getSemanticsData().hasAction(SemanticsAction.tap),
        isTrue,
      );
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    } finally {
      handle.dispose();
    }
  });
}
