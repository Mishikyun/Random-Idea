import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';

/// In-app Account Deletion confirmation dialog (App Store & Play Store compliant).
class DeleteAccountDialog extends StatelessWidget {
  const DeleteAccountDialog({
    super.key,
    required this.onConfirmDelete,
    this.isDeleting = false,
  });

  final VoidCallback onConfirmDelete;
  final bool isDeleting;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;
    final onDanger = Theme.of(context).colorScheme.onError;

    return AlertDialog(
      backgroundColor: colors.bgSurface,
      actionsOverflowButtonSpacing: AppSpacing.s2,
      title: Semantics(
        header: true,
        child: Text('Delete account?', style: typography.cardTitle),
      ),
      content: SingleChildScrollView(
        child: Text(
          'This permanently deletes your profile, Personal Dailies, Alarm Permissions, and uploaded voice clips. '
          'Future Shared Dailies you created will be cancelled, Group ownership will pass to the next Member, '
          'and past shared items will appear as "Former Member".',
          style: typography.bodyBase.copyWith(color: colors.textSecondary),
        ),
      ),
      actions: [
        TactilePressable(
          onPressed: isDeleting ? null : () => Navigator.of(context).pop(false),
          backgroundColor: colors.bgSurfaceElevated,
          side: BorderSide(color: colors.borderControl),
          child: Text(
            'Cancel',
            style: typography.bodyBase.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        TactilePressable(
          onPressed: isDeleting ? null : onConfirmDelete,
          backgroundColor: colors.statusDanger,
          semanticLabel:
              isDeleting ? 'Deleting account...' : 'Delete Account, permanent',
          child: Text(
            isDeleting ? 'Deleting...' : 'Delete Account',
            style: typography.bodyBase.copyWith(
              color: onDanger,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
