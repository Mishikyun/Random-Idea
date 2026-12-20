import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../auth/presentation/delete_account_dialog.dart';

@immutable
class SenderPermissionEntry {
  const SenderPermissionEntry({
    required this.groupId,
    required this.groupName,
    required this.senderId,
    required this.senderName,
    required this.allowDirectAlarms,
  });

  final String groupId;
  final String groupName;
  final String senderId;
  final String senderName;
  final bool allowDirectAlarms;
}

/// Group, Guardrails, Active Alarm Device & Account Settings (/settings/guardrails).
class GuardrailsSettingsScreen extends StatelessWidget {
  const GuardrailsSettingsScreen({
    super.key,
    required this.activeDeviceName,
    required this.isThisPhoneActiveDevice,
    required this.timezone,
    required this.quietHoursEnabled,
    required this.quietHoursStart,
    required this.quietHoursEnd,
    required this.inviteCode,
    required this.memberCount,
    required this.permissions,
    required this.onMakeThisMyAlarmDevice,
    required this.onToggleQuietHours,
    required this.onToggleSenderPermission,
    required this.onLeaveGroup,
    required this.onDeleteAccount,
  });

  final String activeDeviceName;
  final bool isThisPhoneActiveDevice;
  final String timezone;
  final bool quietHoursEnabled;
  final String quietHoursStart;
  final String quietHoursEnd;
  final String inviteCode;
  final int memberCount;
  final List<SenderPermissionEntry> permissions;
  final VoidCallback onMakeThisMyAlarmDevice;
  final ValueChanged<bool> onToggleQuietHours;
  final void Function(SenderPermissionEntry entry, bool allowDirect)
      onToggleSenderPermission;
  final VoidCallback onLeaveGroup;
  final Future<void> Function() onDeleteAccount;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final onDanger = Theme.of(context).colorScheme.onError;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bgCanvas,
        title: Semantics(
          header: true,
          child: Text('Guardrails & Settings', style: typography.cardTitle),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _SectionCard(
                title: 'Active Alarm Device',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isThisPhoneActiveDevice
                          ? 'This phone ($activeDeviceName) receives your alarms.'
                          : 'Active device: $activeDeviceName',
                      style: typography.bodyBase,
                    ),
                    if (!isThisPhoneActiveDevice) ...[
                      const SizedBox(height: AppSpacing.s3),
                      TactilePressable(
                        onPressed: onMakeThisMyAlarmDevice,
                        backgroundColor: colors.accentPrimary,
                        child: Text(
                          'Make this my alarm device',
                          textAlign: TextAlign.center,
                          style: typography.bodyBase.copyWith(
                            color: colors.accentPrimaryOn,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SectionCard(
                title: 'Quiet Hours',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      value: quietHoursEnabled,
                      onChanged: onToggleQuietHours,
                      title: Text(
                        '$quietHoursStart – $quietHoursEnd ($timezone)',
                        style: typography.bodyBase,
                      ),
                      subtitle: Text(
                        'Silences incoming alerts from others; your own alarms still ring.',
                        style: typography.labelBadge,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SectionCard(
                title: 'Alarm Permissions',
                child: permissions.isEmpty
                    ? Text(
                        'No co-members in this Group yet.',
                        style: typography.bodyBase.copyWith(
                          color: colors.textSecondary,
                        ),
                      )
                    : Column(
                        children: [
                          for (var i = 0; i < permissions.length; i++) ...[
                            if (i > 0)
                              Divider(color: colors.borderHairline, height: 24),
                            Builder(
                              builder: (context) {
                                final entry = permissions[i];
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${entry.senderName} (${entry.groupName})',
                                      style: typography.bodyBase.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.s2),
                                    Wrap(
                                      spacing: AppSpacing.s2,
                                      runSpacing: AppSpacing.s2,
                                      children: [
                                        Semantics(
                                          selected: entry.allowDirectAlarms,
                                          child: TactilePressable(
                                            onPressed: () =>
                                                onToggleSenderPermission(
                                              entry,
                                              true,
                                            ),
                                            backgroundColor:
                                                entry.allowDirectAlarms
                                                    ? colors.accentPrimary
                                                    : colors.bgSurfaceElevated,
                                            side: entry.allowDirectAlarms
                                                ? null
                                                : BorderSide(
                                                    color: colors.borderControl,
                                                  ),
                                            semanticLabel:
                                                'Allow direct alarms for ${entry.senderName}',
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (entry
                                                    .allowDirectAlarms) ...[
                                                  Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color:
                                                        colors.accentPrimaryOn,
                                                  ),
                                                  const SizedBox(
                                                    width: AppSpacing.s1,
                                                  ),
                                                ],
                                                Flexible(
                                                  child: Text(
                                                    'Allow direct alarms',
                                                    softWrap: true,
                                                    style: typography.labelBadge
                                                        .copyWith(
                                                      color: entry
                                                              .allowDirectAlarms
                                                          ? colors
                                                              .accentPrimaryOn
                                                          : colors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        Semantics(
                                          selected: !entry.allowDirectAlarms,
                                          child: TactilePressable(
                                            onPressed: () =>
                                                onToggleSenderPermission(
                                              entry,
                                              false,
                                            ),
                                            backgroundColor:
                                                !entry.allowDirectAlarms
                                                    ? colors.accentPrimary
                                                    : colors.bgSurfaceElevated,
                                            side: !entry.allowDirectAlarms
                                                ? null
                                                : BorderSide(
                                                    color: colors.borderControl,
                                                  ),
                                            semanticLabel:
                                                'Ask me to accept first for ${entry.senderName}',
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (!entry
                                                    .allowDirectAlarms) ...[
                                                  Icon(
                                                    Icons.check,
                                                    size: 16,
                                                    color:
                                                        colors.accentPrimaryOn,
                                                  ),
                                                  const SizedBox(
                                                    width: AppSpacing.s1,
                                                  ),
                                                ],
                                                Flexible(
                                                  child: Text(
                                                    'Ask me to accept first',
                                                    softWrap: true,
                                                    style: typography.labelBadge
                                                        .copyWith(
                                                      color: !entry
                                                              .allowDirectAlarms
                                                          ? colors
                                                              .accentPrimaryOn
                                                          : colors.textPrimary,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ],
                      ),
              ),
              const SizedBox(height: AppSpacing.s4),
              _SectionCard(
                title: 'Group & Account',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Invite code: $inviteCode • $memberCount / ${AppConfig.maxGroupMembers} Members',
                      style: typography.bodyBase,
                    ),
                    const SizedBox(height: AppSpacing.s3),
                    TactilePressable(
                      onPressed: onLeaveGroup,
                      backgroundColor: colors.bgSurfaceElevated,
                      side: BorderSide(color: colors.borderControl),
                      child: Text(
                        'Leave Group',
                        textAlign: TextAlign.center,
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
                        textAlign: TextAlign.center,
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

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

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
