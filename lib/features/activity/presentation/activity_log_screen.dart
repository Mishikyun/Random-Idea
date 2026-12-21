import 'package:material_ui/material_ui.dart';

import '../../../app/app_session_controller.dart';
import '../../../core/theme/app_motion.dart';
import '../../../core/theme/app_theme.dart';

/// Chronological Activity Log (/activity) displaying recent schedules,
/// completions, Quick Replies, and Circle changes.
class ActivityLogScreen extends StatelessWidget {
  const ActivityLogScreen({
    super.key,
    required this.events,
  });

  final List<ActivityEventEntry> events;

  IconData _iconFor(ActivityEventKind kind) {
    switch (kind) {
      case ActivityEventKind.dailyScheduled:
        return Icons.alarm_add_outlined;
      case ActivityEventKind.dailyCompleted:
        return Icons.check_circle_outline;
      case ActivityEventKind.quickReply:
        return Icons.chat_bubble_outline_rounded;
      case ActivityEventKind.circleUpdated:
        return Icons.groups_outlined;
    }
  }

  String _formatLocalTimestamp(DateTime utc) {
    final local = utc.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return '${local.month}/${local.day} • $hh:$mm';
  }

  String _spokenLocalTimestamp(DateTime utc) {
    final local = utc.toLocal();
    final hh = local.hour.toString().padLeft(2, '0');
    final mm = local.minute.toString().padLeft(2, '0');
    return 'Month ${local.month}, day ${local.day} at $hh:$mm';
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
          child: Text('Activity', style: typography.cardTitle),
        ),
      ),
      body: SafeArea(
        child: events.isEmpty
            ? Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.s6),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.s6),
                    decoration: BoxDecoration(
                      color: colors.bgSurface,
                      borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                      border: Border.all(color: colors.borderHairline),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 32,
                          color: colors.accentPrimary,
                        ),
                        const SizedBox(height: AppSpacing.s3),
                        Semantics(
                          header: true,
                          child: Text(
                            'No activity yet',
                            style: typography.cardTitle,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.s1),
                        Text(
                          'Scheduled Dailies, completions, and Quick Replies will appear here.',
                          textAlign: TextAlign.center,
                          style: typography.bodyBase.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.s4),
                itemCount: events.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.s2),
                itemBuilder: (context, index) {
                  final event = events[index];
                  return MergeSemantics(
                    child: Container(
                      padding: const EdgeInsets.all(AppSpacing.s4),
                      decoration: BoxDecoration(
                        color: colors.bgSurface,
                        borderRadius:
                            BorderRadius.circular(AppSpacing.radiusLg),
                        border: Border.all(color: colors.borderHairline),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _iconFor(event.kind),
                            color: colors.accentPrimary,
                          ),
                          const SizedBox(width: AppSpacing.s3),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(event.title, style: typography.cardTitle),
                                const SizedBox(height: AppSpacing.s1),
                                Text(
                                  event.subtitle,
                                  style: typography.bodyBase.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.s1),
                                Semantics(
                                  label: _spokenLocalTimestamp(event.timestamp),
                                  excludeSemantics: true,
                                  child: Text(
                                    _formatLocalTimestamp(event.timestamp),
                                    style: typography.labelBadge,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
