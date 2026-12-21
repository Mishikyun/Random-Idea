import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/config/app_config.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../data/group_repository.dart';

/// Circles Hub (/groups) for managing Groups, copying invite codes,
/// joining/creating circles, opening Pending Approvals, and previewing Alarms.
class CirclesScreen extends StatelessWidget {
  const CirclesScreen({
    super.key,
    required this.groups,
    required this.pendingApprovalCount,
    required this.onCreateGroup,
    required this.onJoinGroup,
    required this.onLeaveGroup,
    required this.onOpenApprovals,
    required this.onPreviewAlarm,
  });

  final List<GroupModel> groups;
  final int pendingApprovalCount;
  final Future<void> Function(String name) onCreateGroup;
  final Future<void> Function(String code) onJoinGroup;
  final ValueChanged<GroupModel> onLeaveGroup;
  final VoidCallback onOpenApprovals;
  final VoidCallback onPreviewAlarm;

  Future<void> _showCreateDialog(BuildContext context) async {
    final controller = TextEditingController();
    String? errorText;
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          actionsOverflowButtonSpacing: AppSpacing.s2,
          title: Semantics(
            header: true,
            child: const Text('Create Circle'),
          ),
          content: SingleChildScrollView(
            child: TextField(
              controller: controller,
              maxLength: 60,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Circle name',
                hintText: 'Home & Us',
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
                  await onCreateGroup(controller.text);
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                } catch (e) {
                  setDialogState(() => errorText = e.toString());
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
  }

  Future<void> _showJoinDialog(BuildContext context) async {
    final controller = TextEditingController();
    String? errorText;
    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          actionsOverflowButtonSpacing: AppSpacing.s2,
          title: Semantics(
            header: true,
            child: const Text('Join with Invite Code'),
          ),
          content: SingleChildScrollView(
            child: TextField(
              controller: controller,
              autofocus: true,
              textCapitalization: TextCapitalization.characters,
              decoration: InputDecoration(
                labelText: 'Invite code (XXXX-XXXX)',
                hintText: 'ABCD-2345',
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
                  await onJoinGroup(controller.text);
                  if (dialogCtx.mounted) Navigator.of(dialogCtx).pop();
                } catch (e) {
                  setDialogState(() => errorText = e.toString());
                }
              },
              child: const Text('Join'),
            ),
          ],
        ),
      ),
    );
    controller.dispose();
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
          child: Text('Circles', style: typography.screenTitle),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.s4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TactilePressable(
                      onPressed: () => _showCreateDialog(context),
                      backgroundColor: colors.accentPrimary,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.add_circle_outline,
                            size: 18,
                            color: colors.accentPrimaryOn,
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          Flexible(
                            child: Text(
                              'Create Circle',
                              style: typography.labelBadge.copyWith(
                                color: colors.accentPrimaryOn,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.s2),
                  Expanded(
                    child: TactilePressable(
                      onPressed: () => _showJoinDialog(context),
                      backgroundColor: colors.bgSurface,
                      side: BorderSide(color: colors.borderControl),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.vpn_key_outlined,
                            size: 18,
                            color: colors.accentPrimary,
                          ),
                          const SizedBox(width: AppSpacing.s2),
                          Flexible(
                            child: Text(
                              'Join by Code',
                              style: typography.labelBadge.copyWith(
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s4),
              if (groups.isEmpty)
                Container(
                  padding: const EdgeInsets.all(AppSpacing.s5),
                  decoration: BoxDecoration(
                    color: colors.bgSurface,
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    border: Border.all(color: colors.borderHairline),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.groups_outlined,
                        size: 32,
                        color: colors.accentPrimary,
                      ),
                      const SizedBox(height: AppSpacing.s2),
                      Text(
                        'Personal mode only',
                        style: typography.cardTitle,
                      ),
                      const SizedBox(height: AppSpacing.s1),
                      Text(
                        'Create a Circle or enter an invite code to share Dailies and gentle voice alarms with up to ${AppConfig.maxGroupMembers} Members.',
                        textAlign: TextAlign.center,
                        style: typography.bodyBase.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                )
              else
                for (final group in groups) ...[
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.s3),
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      decoration: BoxDecoration(
                        color: colors.bgSurface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: colors.borderHairline),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s1,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                group.name,
                                style: typography.cardTitle,
                              ),
                              Text(
                                '1 / ${AppConfig.maxGroupMembers} Members',
                                style: typography.labelBadge.copyWith(
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.s2),
                          Text(
                            'Invite code: ${group.inviteCode}',
                            style: typography.timeTabular.copyWith(
                              color: colors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.s3),
                          Wrap(
                            spacing: AppSpacing.s2,
                            runSpacing: AppSpacing.s2,
                            children: [
                              TactilePressable(
                                semanticLabel:
                                    'Copy invite code for ${group.name}',
                                onPressed: () {
                                  unawaited(
                                    Clipboard.setData(
                                      ClipboardData(text: group.inviteCode),
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Copied invite code ${group.inviteCode}',
                                      ),
                                    ),
                                  );
                                },
                                backgroundColor: colors.bgSurfaceElevated,
                                side: BorderSide(color: colors.borderControl),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s3,
                                  vertical: AppSpacing.s2,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.copy_rounded,
                                      size: 16,
                                      color: colors.accentPrimary,
                                    ),
                                    const SizedBox(width: AppSpacing.s1),
                                    Text(
                                      'Copy code',
                                      style: typography.labelBadge,
                                    ),
                                  ],
                                ),
                              ),
                              TactilePressable(
                                semanticLabel: 'Leave ${group.name} circle',
                                onPressed: () => onLeaveGroup(group),
                                backgroundColor: colors.bgSurfaceElevated,
                                side: BorderSide(color: colors.borderControl),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.s3,
                                  vertical: AppSpacing.s2,
                                ),
                                child: Text(
                                  'Leave Circle',
                                  style: typography.labelBadge.copyWith(
                                    color: colors.statusDanger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              const SizedBox(height: AppSpacing.s4),
              Material(
                color: colors.bgSurface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  side: BorderSide(color: colors.borderHairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.s4,
                        AppSpacing.s4,
                        AppSpacing.s4,
                        AppSpacing.s2,
                      ),
                      child: Semantics(
                        header: true,
                        child: Text('Inbox & Tools', style: typography.cardTitle),
                      ),
                    ),
                    ListTile(
                      leading: Icon(
                        Icons.mark_email_unread_outlined,
                        color: colors.accentPrimary,
                      ),
                      title: Text('Pending Approvals', style: typography.bodyBase),
                      subtitle: Text(
                        pendingApprovalCount == 0
                            ? 'No incoming requests right now'
                            : '$pendingApprovalCount incoming alarm(s) waiting',
                        style: typography.labelBadge,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onOpenApprovals,
                    ),
                    Divider(height: 1, color: colors.borderHairline),
                    ListTile(
                      leading: Icon(
                        Icons.nightlight_round,
                        color: colors.accentPrimary,
                      ),
                      title: Text(
                        'Preview Nightstand Alarm',
                        style: typography.bodyBase,
                      ),
                      subtitle: Text(
                        'Test the full-screen Dismiss, Snooze & Quick Reply view',
                        style: typography.labelBadge,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: onPreviewAlarm,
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
