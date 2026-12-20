import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../features/alarms/domain/alarm_models.dart';
import '../features/alarms/presentation/alarm_overlay_screen.dart';
import '../features/auth/domain/user_profile.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/dailies/presentation/daily_editor_sheet.dart';
import '../features/groups/presentation/group_onboarding_screen.dart';
import '../features/guardrails/presentation/guardrails_settings_screen.dart';
import '../features/guardrails/presentation/pending_approvals_screen.dart';
import '../features/timeline/presentation/timeline_screen.dart';

class AppRouter {
  const AppRouter._();

  static GoRouter createRouter({String initialLocation = '/auth'}) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/auth',
          builder: (context, state) => AuthScreen(
            onSendEmailOtp: (_) async {},
            onVerifyEmailOtp: (_, _) async => context.go('/onboarding/profile'),
            onGoogleSignIn: () async => context.go('/onboarding/profile'),
            onAppleSignIn: () async => context.go('/onboarding/profile'),
          ),
        ),
        GoRoute(
          path: '/onboarding/profile',
          builder: (context, state) => ProfileSetupScreen(
            detectedTimezone: 'UTC',
            deviceName: 'This device',
            onSubmit: (_) async => context.go('/onboarding/group'),
          ),
        ),
        GoRoute(
          path: '/onboarding/group',
          builder: (context, state) => GroupOnboardingScreen(
            onCreateGroup: (_) async => context.go('/onboarding/permissions'),
            onJoinGroup: (_) async => context.go('/onboarding/permissions'),
            onSkipToPersonal: () => context.go('/onboarding/permissions'),
          ),
        ),
        GoRoute(
          path: '/onboarding/permissions',
          builder: (context, state) => const _WeekPlaceholderScreen(
            title: 'Alarm & Notification Permissions',
            subtitle: 'Configured in Week 4 guardrails.',
          ),
        ),
        GoRoute(
          path: '/timeline',
          builder: (context, state) => TimelineScreen(
            groups: const [],
            dailies: const [],
            currentBatteryMode: BatteryMode.normal,
            pendingApprovalCount: 0,
            anchorToday: DateTime.now(),
            onBatteryModeTap: () {},
            onOpenPendingApprovals: () => context.push('/approvals'),
            onOpenSettings: () => context.push('/settings/guardrails'),
            onCreateDaily: () => context.push('/dailies/new'),
            onQuickVoiceAlarm: () => context.push('/dailies/new'),
            onOpenDaily: (daily) => context.push('/dailies/${daily.id}/edit'),
            onDuplicateDailyForTomorrow: (_) {},
          ),
        ),
        GoRoute(
          path: '/dailies/new',
          builder: (context, state) => DailyEditorSheet(
            isCreator: true,
            availableGroupNames: const {},
            onSave: (_) async => context.pop(),
          ),
        ),
        GoRoute(
          path: '/dailies/:id/edit',
          builder: (context, state) => DailyEditorSheet(
            isCreator: true,
            availableGroupNames: const {},
            onSave: (_) async => context.pop(),
          ),
        ),
        GoRoute(
          path: '/alarm/:dailyId',
          builder: (context, state) {
            final dailyId = state.pathParameters['dailyId'] ?? 'unknown';
            return AlarmOverlayScreen(
              alarm: ScheduledAlarmRequest(
                dailyId: dailyId,
                title: 'Shared Daily Alarm',
                senderName: 'Member',
                scheduledAt: DateTime.now(),
              ),
              isSurvivalMode: false,
              onDismiss: () async => context.go('/timeline'),
              onSnooze: () async => context.go('/timeline'),
              onSendQuickReply: (_) async {},
            );
          },
        ),
        GoRoute(
          path: '/settings/guardrails',
          builder: (context, state) => GuardrailsSettingsScreen(
            activeDeviceName: 'This device',
            isThisPhoneActiveDevice: true,
            timezone: 'UTC',
            quietHoursEnabled: false,
            quietHoursStart: '22:30',
            quietHoursEnd: '07:00',
            inviteCode: 'ABCD-2345',
            memberCount: 1,
            permissions: const [],
            onMakeThisMyAlarmDevice: () {},
            onToggleQuietHours: (_) {},
            onToggleSenderPermission: (_, _) {},
            onLeaveGroup: () => context.go('/onboarding/group'),
            onDeleteAccount: () async => context.go('/auth'),
          ),
        ),
        GoRoute(
          path: '/approvals',
          builder: (context, state) => PendingApprovalsScreen(
            pendingItems: const [],
            onAccept: (_) async {},
            onDecline: (_) async {},
          ),
        ),
      ],
    );
  }
}

class _WeekPlaceholderScreen extends StatelessWidget {
  const _WeekPlaceholderScreen({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final typography = context.appTypography;
    final colors = context.appColors;
    return Scaffold(
      appBar: AppBar(title: Text(title, style: typography.cardTitle)),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.s6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: typography.bodyBase),
            const SizedBox(height: AppSpacing.s2),
            Text(
              AppConfig.isSupabaseConfigured
                  ? 'Supabase configured'
                  : 'Running offline-first shell',
              style: typography.labelBadge.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
