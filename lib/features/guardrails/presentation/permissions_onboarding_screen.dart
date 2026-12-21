import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/onboarding_step_header.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../data/device_permissions_service.dart';

/// Step 3 of Onboarding (/onboarding/permissions): guides the Member through
/// Notifications and Exact Alarms without ever blocking progression to /dashboard.
class PermissionsOnboardingScreen extends StatefulWidget {
  const PermissionsOnboardingScreen({
    super.key,
    required this.onContinue,
    this.continueLabel = 'Continue to Dashboard',
    this.showStepHeader = true,
    this.permissionsService = const MethodChannelDevicePermissionsService(),
  });

  final VoidCallback onContinue;
  final String continueLabel;
  final bool showStepHeader;
  final DevicePermissionsService permissionsService;

  @override
  State<PermissionsOnboardingScreen> createState() =>
      _PermissionsOnboardingScreenState();
}

class _PermissionsOnboardingScreenState
    extends State<PermissionsOnboardingScreen> with WidgetsBindingObserver {
  DevicePermissionsStatus _status = const DevicePermissionsStatus.unknown();
  bool _isBusy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refreshStatus());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_refreshStatus());
    }
  }

  Future<void> _refreshStatus() async {
    final next = await widget.permissionsService.getStatus();
    if (mounted) {
      setState(() => _status = next);
    }
  }

  Future<void> _requestNotifications() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await widget.permissionsService.requestNotifications();
      await _refreshStatus();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  Future<void> _requestExactAlarms() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);
    try {
      await widget.permissionsService.requestExactAlarms();
      await _refreshStatus();
    } finally {
      if (mounted) setState(() => _isBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text('Permissions', style: typography.cardTitle),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s6),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (widget.showStepHeader) ...[
                    const OnboardingStepHeader(currentStep: 3),
                    const SizedBox(height: AppSpacing.s5),
                  ],
                  Semantics(
                    header: true,
                    child: Text(
                      'Alarm & Notification Permissions',
                      style: typography.screenTitle,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.s2),
                  Text(
                    'Allow alerts so shared voice alarms ring on time—even when your phone is locked. You can also adjust these anytime in Guardrails.',
                    style: typography.bodyBase.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                  Semantics(
                    container: true,
                    liveRegion: true,
                    label:
                        'Notifications ${_status.notificationsGranted ? "enabled" : "needed"}. Exact alarms ${_status.exactAlarmsGranted ? "enabled" : "needed"}.',
                    child: const SizedBox(height: AppSpacing.s5),
                  ),
                  _PermissionCard(
                    icon: Icons.notifications_active_outlined,
                    title: 'Notifications',
                    description:
                        'Shows incoming Daily pings, approval prompts, and Quick Replies.',
                    isGranted: _status.notificationsGranted,
                    actionLabel: _status.notificationsGranted
                        ? 'Notifications Enabled'
                        : 'Enable Notifications',
                    onAction: _status.notificationsGranted || _isBusy
                        ? null
                        : _requestNotifications,
                  ),
                  const SizedBox(height: AppSpacing.s4),
                  _PermissionCard(
                    icon: Icons.alarm_on_outlined,
                    title: 'Exact Alarms & Full-Screen Alerts',
                    description:
                        'Lets this Active Alarm Device ring at the exact minute you or your Group scheduled.',
                    isGranted: _status.exactAlarmsGranted,
                    actionLabel: _status.exactAlarmsGranted
                        ? 'Exact Alarms Enabled'
                        : 'Enable Exact Alarms',
                    onAction: _status.exactAlarmsGranted || _isBusy
                        ? null
                        : _requestExactAlarms,
                  ),
                  const SizedBox(height: AppSpacing.s6),
                  TactilePressable(
                    onPressed: widget.onContinue,
                    backgroundColor: colors.accentPrimary,
                    semanticLabel: widget.continueLabel,
                    child: Text(
                      widget.continueLabel,
                      textAlign: TextAlign.center,
                      style: typography.bodyBase.copyWith(
                        color: colors.accentPrimaryOn,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (widget.showStepHeader && !_status.allGranted) ...[
                    const SizedBox(height: AppSpacing.s3),
                    TactilePressable(
                      onPressed: widget.onContinue,
                      semanticLabel: 'Set up later and open Dashboard',
                      child: Text(
                        'Set up later',
                        style: typography.bodyBase.copyWith(
                          color: colors.textSecondary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;
  final String actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final statusColor = isGranted ? colors.statusSynced : colors.statusWarning;

    final statusBadge = Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.s2,
        vertical: AppSpacing.s1,
      ),
      decoration: BoxDecoration(
        color: statusColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: statusColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isGranted ? Icons.check_circle_outline : Icons.schedule,
            size: 14,
            color: colors.textPrimary,
          ),
          const SizedBox(width: AppSpacing.s1),
          Text(
            isGranted ? 'Enabled' : 'Needed',
            style: typography.labelBadge.copyWith(
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(AppSpacing.s4),
      decoration: BoxDecoration(
        color: colors.bgSurface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(
          color: isGranted ? colors.statusSynced : colors.borderHairline,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.s2),
                decoration: BoxDecoration(
                  color: colors.bgSurfaceElevated,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(icon, size: 22, color: colors.accentPrimary),
              ),
              const SizedBox(width: AppSpacing.s3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: typography.cardTitle),
                    const SizedBox(height: AppSpacing.s1),
                    statusBadge,
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.s3),
          Text(
            description,
            style: typography.bodyBase.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.s3),
          TactilePressable(
            onPressed: onAction,
            backgroundColor: colors.bgSurfaceElevated,
            side: BorderSide(
              color: isGranted ? colors.statusSynced : colors.borderControl,
            ),
            semanticLabel: actionLabel,
            child: Text(
              actionLabel,
              textAlign: TextAlign.center,
              style: typography.bodyBase.copyWith(
                fontWeight: FontWeight.w600,
                color: colors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
