import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../auth/presentation/delete_account_dialog.dart';

/// Main Settings page (/settings) covering Profile & Active Device, Theme Appearance,
/// Quiet Hours, Permissions, Guardrails, Terms & Conditions, Privacy Policy,
/// Licenses, Version, Sign Out, and Account Deletion.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.displayName,
    required this.timezone,
    required this.activeDeviceName,
    required this.isThisPhoneActiveDevice,
    required this.themeMode,
    required this.quietHoursEnabled,
    required this.quietHoursStart,
    required this.quietHoursEnd,
    required this.onUpdateDisplayName,
    required this.onMakeThisMyAlarmDevice,
    required this.onChangeThemeMode,
    required this.onToggleQuietHours,
    required this.onUpdateQuietHoursWindow,
    required this.onOpenDevicePermissions,
    required this.onOpenGuardrails,
    required this.onOpenTerms,
    required this.onOpenPrivacy,
    required this.onSignOut,
    required this.onDeleteAccount,
  });

  final String displayName;
  final String timezone;
  final String activeDeviceName;
  final bool isThisPhoneActiveDevice;
  final ThemeMode themeMode;
  final bool quietHoursEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;

  final Future<void> Function(String newName) onUpdateDisplayName;
  final VoidCallback onMakeThisMyAlarmDevice;
  final ValueChanged<ThemeMode> onChangeThemeMode;
  final ValueChanged<bool> onToggleQuietHours;
  final void Function({required String start, required String end})
      onUpdateQuietHoursWindow;
  final VoidCallback onOpenDevicePermissions;
  final VoidCallback onOpenGuardrails;
  final VoidCallback onOpenTerms;
  final VoidCallback onOpenPrivacy;
  final VoidCallback onSignOut;
  final Future<void> Function() onDeleteAccount;

  TimeOfDay _parseTime(String hhmm) {
    final parts = hhmm.split(':');
    final h = int.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 22;
    final m = int.tryParse(parts.length > 1 ? parts[1] : '') ?? 0;
    return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
  }

  String _formatTimeOfDay(TimeOfDay t) {
    final hh = t.hour.toString().padLeft(2, '0');
    final mm = t.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  Future<void> _editNameDialog(BuildContext context) async {
    final controller = TextEditingController(text: displayName);
    String? errorText;
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          actionsOverflowButtonSpacing: AppSpacing.s2,
          title: Semantics(
            header: true,
            child: const Text('Display Name'),
          ),
          content: SingleChildScrollView(
            child: TextField(
              controller: controller,
              maxLength: 50,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: 'Name',
                errorText: errorText,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                try {
                  await onUpdateDisplayName(controller.text);
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                } catch (e) {
                  setDialogState(() => errorText = e.toString());
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _pickQuietHour(
    BuildContext context, {
    required bool isStart,
  }) async {
    final initial = _parseTime(isStart ? quietHoursStart : quietHoursEnd);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
    final formatted = _formatTimeOfDay(picked);
    onUpdateQuietHoursWindow(
      start: isStart ? formatted : quietHoursStart,
      end: isStart ? quietHoursEnd : formatted,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final onDanger = Theme.of(context).colorScheme.onError;
    final scaledToolbarHeight =
        MediaQuery.textScalerOf(context).scale(56).clamp(56.0, 120.0);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: scaledToolbarHeight,
        title: Semantics(
          header: true,
          child: Text('Settings', style: typography.screenTitle),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SettingsSection(
                title: 'Profile & Active Device',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.person_outline,
                        color: colors.accentPrimary,
                      ),
                      title: Text(displayName, style: typography.bodyBase),
                      subtitle: Text(
                        'Timezone: $timezone',
                        style: typography.labelBadge,
                      ),
                      trailing: const Icon(
                        Icons.edit_outlined,
                        semanticLabel: 'Edit display name',
                      ),
                      onTap: () => _editNameDialog(context),
                    ),
                    Divider(height: 16, color: colors.borderHairline),
                    Row(
                      children: [
                        Icon(
                          Icons.smartphone_rounded,
                          size: 20,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(width: AppSpacing.s3),
                        Expanded(
                          child: Text(
                            isThisPhoneActiveDevice
                                ? 'Active Alarm Device: $activeDeviceName (This phone)'
                                : 'Active Alarm Device: $activeDeviceName',
                            style: typography.bodyBase,
                          ),
                        ),
                      ],
                    ),
                    if (!isThisPhoneActiveDevice) ...[
                      const SizedBox(height: AppSpacing.s3),
                      TactilePressable(
                        onPressed: onMakeThisMyAlarmDevice,
                        backgroundColor: colors.accentPrimary,
                        child: Text(
                          'Make this my alarm device',
                          style: typography.labelBadge.copyWith(
                            color: colors.accentPrimaryOn,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SettingsSection(
                title: 'Appearance',
                child: Wrap(
                  spacing: AppSpacing.s2,
                  runSpacing: AppSpacing.s2,
                  children: [
                    for (final entry in const <(ThemeMode, String)>[
                      (ThemeMode.system, 'System'),
                      (ThemeMode.light, 'Light'),
                      (ThemeMode.dark, 'Dark'),
                    ])
                      Semantics(
                        selected: themeMode == entry.$1,
                        child: TactilePressable(
                          onPressed: () => onChangeThemeMode(entry.$1),
                          backgroundColor: themeMode == entry.$1
                              ? colors.accentPrimary
                              : colors.bgSurfaceElevated,
                          side: themeMode == entry.$1
                              ? null
                              : BorderSide(color: colors.borderControl),
                          borderRadius: 999,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s2,
                          ),
                          semanticLabel: 'Theme ${entry.$2}',
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (themeMode == entry.$1) ...[
                                Icon(
                                  Icons.check,
                                  size: 16,
                                  color: colors.accentPrimaryOn,
                                ),
                                const SizedBox(width: AppSpacing.s1),
                              ],
                              Text(
                                entry.$2,
                                style: typography.labelBadge.copyWith(
                                  color: themeMode == entry.$1
                                      ? colors.accentPrimaryOn
                                      : colors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SettingsSection(
                title: 'Alarms & Guardrails',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: quietHoursEnabled,
                      onChanged: onToggleQuietHours,
                      title: Text('Quiet Hours', style: typography.bodyBase),
                      subtitle: Text(
                        'Silences incoming alerts from others; your own alarms still ring.',
                        style: typography.labelBadge,
                      ),
                    ),
                    Wrap(
                      spacing: AppSpacing.s2,
                      runSpacing: AppSpacing.s2,
                      children: [
                        TactilePressable(
                          onPressed: () => _pickQuietHour(context, isStart: true),
                          backgroundColor: colors.bgSurfaceElevated,
                          side: BorderSide(color: colors.borderControl),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s2,
                          ),
                          semanticLabel:
                              'Quiet Hours start time $quietHoursStart',
                          child: Text(
                            'Start: $quietHoursStart',
                            style: typography.timeTabular,
                          ),
                        ),
                        TactilePressable(
                          onPressed: () =>
                              _pickQuietHour(context, isStart: false),
                          backgroundColor: colors.bgSurfaceElevated,
                          side: BorderSide(color: colors.borderControl),
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.s3,
                            vertical: AppSpacing.s2,
                          ),
                          semanticLabel: 'Quiet Hours end time $quietHoursEnd',
                          child: Text(
                            'End: $quietHoursEnd',
                            style: typography.timeTabular,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.s2),
                    Divider(height: 16, color: colors.borderHairline),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.notifications_active_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text(
                        'Alarm & Notification Permissions',
                        style: typography.bodyBase,
                      ),
                      subtitle: Text(
                        'Verify Android notification & exact alarm access',
                        style: typography.labelBadge,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenDevicePermissions,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.shield_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text(
                        'Sender Alarm Guardrails',
                        style: typography.bodyBase,
                      ),
                      subtitle: Text(
                        'Manage direct-alarm trust per Group Member',
                        style: typography.labelBadge,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenGuardrails,
                    ),
                    Divider(height: 16, color: colors.borderHairline),
                    Text(
                      'Voice clip retention: Audio clips expire and delete automatically 7 days after the scheduled time.',
                      style: typography.labelBadge.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SettingsSection(
                title: 'Legal & About',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.description_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text(
                        'Terms & Conditions',
                        style: typography.bodyBase,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenTerms,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.privacy_tip_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text('Privacy Policy', style: typography.bodyBase),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenPrivacy,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.article_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text(
                        'Open-Source Licenses',
                        style: typography.bodyBase,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => showLicensePage(
                        context: context,
                        applicationName: 'Shared Dailies',
                        applicationVersion: '1.0.0',
                      ),
                    ),
                    Divider(height: 16, color: colors.borderHairline),
                    Text(
                      AppConfig.isSupabaseConfigured
                          ? 'Shared Dailies v1.0.0 • Cloud Sync Enabled'
                          : 'Shared Dailies v1.0.0 • Offline-First Mode',
                      style: typography.labelBadge.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SettingsSection(
                title: 'Account & Danger Zone',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TactilePressable(
                      onPressed: () {
                        showDialog<bool>(
                          context: context,
                          builder: (dialogCtx) => AlertDialog(
                            actionsOverflowButtonSpacing: AppSpacing.s2,
                            title: Semantics(
                              header: true,
                              child: const Text('Sign out?'),
                            ),
                            content: const SingleChildScrollView(
                              child: Text(
                                'You can sign back in anytime. Local schedules stay on this device until deleted.',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () =>
                                    Navigator.of(dialogCtx).pop(false),
                                child: const Text('Cancel'),
                              ),
                              FilledButton(
                                onPressed: () {
                                  Navigator.of(dialogCtx).pop(true);
                                  onSignOut();
                                },
                                child: const Text('Sign Out'),
                              ),
                            ],
                          ),
                        );
                      },
                      backgroundColor: colors.bgSurfaceElevated,
                      side: BorderSide(color: colors.borderControl),
                      child: Text(
                        'Sign Out',
                        style: typography.bodyBase.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    TactilePressable(
                      onPressed: () {
                        showDialog<bool>(
                          context: context,
                          builder: (dialogCtx) => DeleteAccountDialog(
                            onConfirmDelete: () {
                              Navigator.of(dialogCtx).pop(true);
                              unawaited(onDeleteAccount());
                            },
                          ),
                        );
                      },
                      backgroundColor: colors.statusDanger,
                      child: Text(
                        'Delete Account',
                        style: typography.bodyBase.copyWith(
                          color: onDanger,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Material(
      color: colors.bgSurface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        side: BorderSide(color: colors.borderHairline),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.s4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: typography.cardTitle),
            ),
            const SizedBox(height: AppSpacing.s3),
            child,
          ],
        ),
      ),
    );
  }
}
