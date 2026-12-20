import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/tactile_pressable.dart';
import '../../alarms/domain/alarm_models.dart';

/// Pending Approval Inbox (/approvals) for incoming alarms from senders
/// whose Alarm Permission is set to "Ask me to accept first".
class PendingApprovalsScreen extends StatelessWidget {
  const PendingApprovalsScreen({
    super.key,
    required this.pendingItems,
    required this.onAccept,
    required this.onDecline,
  });

  final List<ScheduledAlarmRequest> pendingItems;
  final Future<void> Function(ScheduledAlarmRequest item) onAccept;
  final Future<void> Function(ScheduledAlarmRequest item) onDecline;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.bgCanvas,
        title: Semantics(
          header: true,
          child: Text('Pending Approval', style: typography.cardTitle),
        ),
      ),
      body: SafeArea(
        child: pendingItems.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  child: Text(
                    'No incoming alarms waiting for approval.',
                    textAlign: TextAlign.center,
                    style: typography.bodyBase.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.s4),
                itemCount: pendingItems.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s3),
                itemBuilder: (context, index) {
                  final item = pendingItems[index];
                  return Container(
                    padding: const EdgeInsets.all(AppSpacing.s4),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: colors.borderHairline),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'From ${item.senderName}',
                          style: typography.labelBadge,
                        ),
                        const SizedBox(height: AppSpacing.s1),
                        Text(item.title, style: typography.cardTitle),
                        if (item.noteText != null &&
                            item.noteText!.trim().isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.s1),
                          Text(
                            item.noteText!,
                            style: typography.bodyBase.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.s3),
                        Wrap(
                          spacing: AppSpacing.s2,
                          runSpacing: AppSpacing.s2,
                          children: [
                            TactilePressable(
                              onPressed: () => onAccept(item),
                              backgroundColor: colors.accentPrimary,
                              semanticLabel:
                                  'Accept & Arm ${item.title} from ${item.senderName}',
                              child: Text(
                                'Accept & Arm',
                                style: typography.labelBadge.copyWith(
                                  color: colors.accentPrimaryOn,
                                ),
                              ),
                            ),
                            TactilePressable(
                              onPressed: () => onDecline(item),
                              backgroundColor: colors.bgSurfaceElevated,
                              side: BorderSide(color: colors.borderControl),
                              semanticLabel:
                                  'Decline ${item.title} from ${item.senderName}',
                              child: Text(
                                'Decline',
                                style: typography.labelBadge.copyWith(
                                  color: colors.statusDanger,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
