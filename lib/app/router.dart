import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../core/config/app_config.dart';
import '../core/theme/app_motion.dart';
import '../core/theme/app_theme.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/groups/presentation/group_onboarding_screen.dart';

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
            subtitle: 'Implemented in Week 2.',
          ),
        ),
        GoRoute(
          path: '/timeline',
          builder: (context, state) => const _WeekPlaceholderScreen(
            title: 'Unified Timeline',
            subtitle: 'Implemented in Week 2.',
          ),
        ),
        GoRoute(
          path: '/dailies/new',
          builder: (context, state) => const _WeekPlaceholderScreen(
            title: 'New Daily',
            subtitle: 'Implemented in Week 2.',
          ),
        ),
        GoRoute(
          path: '/dailies/:id/edit',
          builder: (context, state) => _WeekPlaceholderScreen(
            title: 'Edit Daily ${state.pathParameters['id'] ?? ''}',
            subtitle: 'Implemented in Week 2.',
          ),
        ),
        GoRoute(
          path: '/alarm/:dailyId',
          builder: (context, state) => _WeekPlaceholderScreen(
            title: 'Voice Alarm ${state.pathParameters['dailyId'] ?? ''}',
            subtitle: 'Implemented in Week 2.',
          ),
        ),
        GoRoute(
          path: '/settings/guardrails',
          builder: (context, state) => const _WeekPlaceholderScreen(
            title: 'Guardrails & Settings',
            subtitle: 'Implemented in Week 4.',
          ),
        ),
        GoRoute(
          path: '/approvals',
          builder: (context, state) => const _WeekPlaceholderScreen(
            title: 'Pending Approvals',
            subtitle: 'Implemented in Week 4.',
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
