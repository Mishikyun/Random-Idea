import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/tactile_pressable.dart';
import '../../../auth/domain/user_profile.dart';

@immutable
class MemberBatteryStatus {
  const MemberBatteryStatus({
    required this.userId,
    required this.displayName,
    required this.batteryMode,
    required this.isCurrentUser,
  });

  final String userId;
  final String displayName;
  final BatteryMode batteryMode;
  final bool isCurrentUser;
}

/// Unified live Battery Status bar (ADR 0004: single switch drives Survival Mode).
class BatteryStatusBar extends StatelessWidget {
  const BatteryStatusBar({
    super.key,
    required this.members,
    required this.onSwitchMyBatteryMode,
  });

  final List<MemberBatteryStatus> members;
  final ValueChanged<BatteryMode> onSwitchMyBatteryMode;

  Color _accentFor(BuildContext context, BatteryMode mode) {
    final colors = context.appColors;
    switch (mode) {
      case BatteryMode.fullSend:
        return colors.batteryFullSend;
      case BatteryMode.normal:
        return colors.batteryNormal;
      case BatteryMode.survival:
        return colors.batterySurvival;
    }
  }

  BatteryMode _nextMode(BatteryMode current) {
    switch (current) {
      case BatteryMode.fullSend:
        return BatteryMode.normal;
      case BatteryMode.normal:
        return BatteryMode.survival;
      case BatteryMode.survival:
        return BatteryMode.fullSend;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final typography = context.appTypography;

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.s4,
          vertical: AppSpacing.s1,
        ),
        child: Row(
          children: [
            for (var i = 0; i < members.length; i++) ...[
              if (i > 0) const SizedBox(width: AppSpacing.s2),
              Builder(
                builder: (context) {
                  final m = members[i];
                  final accent = _accentFor(context, m.batteryMode);
                  final initial = m.displayName.trim().isEmpty
                      ? '?'
                      : m.displayName.trim().substring(0, 1).toUpperCase();

                  final content = Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 24,
                            minHeight: 24,
                          ),
                          padding: const EdgeInsets.all(AppSpacing.s1),
                          decoration: BoxDecoration(
                            color: accent,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            initial,
                            style: typography.labelBadge.copyWith(
                              color: colors.accentPrimaryOn,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.s2),
                      Text(
                        '${m.isCurrentUser ? 'You' : m.displayName}: ${m.batteryMode.label}',
                        style: typography.labelBadge.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  );

                  if (m.isCurrentUser) {
                    return TactilePressable(
                      onPressed: () =>
                          onSwitchMyBatteryMode(_nextMode(m.batteryMode)),
                      backgroundColor: accent.withValues(alpha: 0.14),
                      side: BorderSide(color: accent, width: 1.5),
                      borderRadius: 999,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s3,
                        vertical: AppSpacing.s2,
                      ),
                      semanticLabel:
                          'You: ${m.batteryMode.label}, battery status. Activate to cycle mode.',
                      child: content,
                    );
                  }

                  return Semantics(
                    label:
                        '${m.displayName}: ${m.batteryMode.label}, battery status',
                    excludeSemantics: true,
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.s3,
                        vertical: AppSpacing.s2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.bgSurface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: colors.borderHairline),
                      ),
                      child: Center(widthFactor: 1, child: content),
                    ),
                  );
                },
              ),
            ],
          ],
        ),
      ),
    );
  }
}
