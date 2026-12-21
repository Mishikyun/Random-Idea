import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/activity/presentation/activity_log_screen.dart';
import '../features/alarms/data/native_alarm_and_audio_service.dart';
import '../features/alarms/domain/alarm_models.dart';
import '../features/alarms/presentation/alarm_overlay_screen.dart';
import '../features/auth/domain/user_profile.dart';
import '../features/auth/presentation/auth_screen.dart';
import '../features/auth/presentation/profile_setup_screen.dart';
import '../features/dailies/domain/daily_view_model.dart';
import '../features/dailies/presentation/daily_editor_sheet.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/groups/presentation/circles_screen.dart';
import '../features/groups/presentation/group_onboarding_screen.dart';
import '../features/guardrails/presentation/guardrails_settings_screen.dart';
import '../features/guardrails/presentation/pending_approvals_screen.dart';
import '../features/guardrails/presentation/permissions_onboarding_screen.dart';
import '../features/settings/presentation/legal_document_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/timeline/presentation/timeline_screen.dart';
import '../features/timeline/presentation/widgets/battery_status_bar.dart';
import 'app_session_controller.dart';
import 'main_app_shell.dart';

class AppRouter {
  const AppRouter._();

  static const _audioService = MethodChannelNativeVoiceAudioService();

  static DateTime? _parseInitialDate(String? rawDate) {
    if (rawDate == null || rawDate.trim().isEmpty) return null;
    final parsed = DateTime.tryParse(rawDate.trim());
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day, 9, 0);
  }

  static GoRouter createRouter({
    required AppSessionController controller,
    String initialLocation = '/auth',
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          path: '/auth',
          builder: (context, state) => AuthScreen(
            onSendEmailOtp: controller.sendEmailOtp,
            onVerifyEmailOtp: (email, code) async {
              await controller.verifyEmailOtp(email, code);
              if (context.mounted) {
                context.go('/onboarding/profile');
              }
            },
            onGoogleSignIn: () async {
              if (context.mounted) {
                context.go('/onboarding/profile');
              }
            },
            onAppleSignIn: () async {
              if (context.mounted) {
                context.go('/onboarding/profile');
              }
            },
          ),
        ),
        GoRoute(
          path: '/onboarding/profile',
          builder: (context, state) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) => ProfileSetupScreen(
              detectedTimezone: controller.detectedTimezone,
              deviceName: controller.deviceName,
              onSubmit: (displayName) async {
                await controller.setProfile(displayName);
                if (context.mounted) {
                  context.go('/onboarding/group');
                }
              },
            ),
          ),
        ),
        GoRoute(
          path: '/onboarding/group',
          builder: (context, state) => GroupOnboardingScreen(
            onCreateGroup: (name) async {
              await controller.createGroup(name);
              if (context.mounted) {
                context.go('/onboarding/permissions');
              }
            },
            onJoinGroup: (code) async {
              await controller.joinGroup(code);
              if (context.mounted) {
                context.go('/onboarding/permissions');
              }
            },
            onSkipToPersonal: () => context.go('/onboarding/permissions'),
          ),
        ),
        GoRoute(
          path: '/onboarding/permissions',
          builder: (context, state) {
            final fromSettings =
                state.uri.queryParameters['from'] == 'settings';
            return PermissionsOnboardingScreen(
              continueLabel:
                  fromSettings ? 'Done' : 'Continue to Dashboard',
              showStepHeader: !fromSettings,
              onContinue: () {
                if (fromSettings) {
                  context.pop();
                } else {
                  controller.completeOnboarding();
                  context.go('/dashboard');
                }
              },
            );
          },
        ),
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) =>
              MainAppShell(navigationShell: navigationShell),
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/dashboard',
                  builder: (context, state) => ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => DashboardScreen(
                      displayName: controller.displayName,
                      today: DateTime.now(),
                      dailies: controller.dailies,
                      currentBatteryMode: controller.batteryMode,
                      pendingApprovalCount: controller.pendingApprovals.length,
                      groupCount: controller.groups.length,
                      onSelectBatteryMode: controller.setBatteryMode,
                      onCreateDailyForDate: (date) {
                        final dateIso =
                            '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                        unawaited(context.push('/dailies/new?date=$dateIso'));
                      },
                      onOpenDaily: (daily) =>
                          context.push('/dailies/${daily.id}/edit'),
                      onOpenTimeline: () => context.go('/timeline'),
                      onOpenApprovals: () => context.push('/approvals'),
                      onToggleCompleted: (daily) =>
                          controller.toggleDailyCompleted(daily.id),
                      onOpenActivity: () => context.push('/activity'),
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/timeline',
                  builder: (context, state) => ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => TimelineScreen(
                      groups: controller.groups,
                      dailies: controller.dailies,
                      currentBatteryMode: controller.batteryMode,
                      pendingApprovalCount: controller.pendingApprovals.length,
                      anchorToday: DateTime.now(),
                      batteryMembers: [
                        MemberBatteryStatus(
                          userId: 'local-user',
                          displayName: controller.displayName,
                          batteryMode: controller.batteryMode,
                          isCurrentUser: true,
                        ),
                      ],
                      onSelectBatteryMode: controller.setBatteryMode,
                      onBatteryModeTap: controller.cycleBatteryMode,
                      onOpenPendingApprovals: () => context.push('/approvals'),
                      onOpenSettings: () => context.push('/settings/guardrails'),
                      onCreateDaily: () => context.push('/dailies/new'),
                      onQuickVoiceAlarm: () => context.push('/dailies/new'),
                      onOpenDaily: (daily) =>
                          context.push('/dailies/${daily.id}/edit'),
                      onDuplicateDailyForTomorrow:
                          controller.duplicateDailyForTomorrow,
                      onToggleCompleted: (daily) =>
                          controller.toggleDailyCompleted(daily.id),
                      onToggleChecklistItem: (daily, itemId) =>
                          controller.toggleChecklistItem(daily.id, itemId),
                      onReplayVoiceClip: (daily) {
                        final path = daily.voiceClipLocalPath;
                        if (path != null) {
                          unawaited(_audioService.playFile(path));
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/groups',
                  builder: (context, state) => ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => CirclesScreen(
                      groups: controller.groups,
                      pendingApprovalCount: controller.pendingApprovals.length,
                      onCreateGroup: controller.createGroup,
                      onJoinGroup: controller.joinGroup,
                      onLeaveGroup: (group) =>
                          controller.leaveGroupById(group.id),
                      onOpenApprovals: () => context.push('/approvals'),
                      onPreviewAlarm: () => context.push('/alarm/preview'),
                    ),
                  ),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/settings',
                  builder: (context, state) => ListenableBuilder(
                    listenable: controller,
                    builder: (context, _) => SettingsScreen(
                      displayName: controller.displayName,
                      timezone: controller.detectedTimezone,
                      activeDeviceName: controller.deviceName,
                      isThisPhoneActiveDevice:
                          controller.isThisPhoneActiveDevice,
                      themeMode: controller.themeMode,
                      quietHoursEnabled: controller.quietHoursEnabled,
                      quietHoursStart: controller.quietHoursStart,
                      quietHoursEnd: controller.quietHoursEnd,
                      onUpdateDisplayName: controller.setProfile,
                      onMakeThisMyAlarmDevice: controller.makeThisMyAlarmDevice,
                      onChangeThemeMode: controller.setThemeMode,
                      onToggleQuietHours: controller.toggleQuietHours,
                      onUpdateQuietHoursWindow: ({
                        required String start,
                        required String end,
                      }) =>
                          controller.setQuietHoursWindow(
                        start: start,
                        end: end,
                      ),
                      onOpenDevicePermissions: () =>
                          context.push('/onboarding/permissions?from=settings'),
                      onOpenGuardrails: () =>
                          context.push('/settings/guardrails'),
                      onOpenTerms: () => context.push('/legal/terms'),
                      onOpenPrivacy: () => context.push('/legal/privacy'),
                      onSignOut: () {
                        controller.signOut();
                        context.go('/auth');
                      },
                      onDeleteAccount: () async {
                        await controller.resetSession();
                        if (context.mounted) {
                          context.go('/auth');
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: '/activity',
          builder: (context, state) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) => ActivityLogScreen(
              events: controller.activityEvents,
            ),
          ),
        ),
        GoRoute(
          path: '/dailies/new',
          builder: (context, state) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) => DailyEditorSheet(
              isCreator: true,
              availableGroupNames: controller.availableGroupNames,
              initialScheduledAt:
                  _parseInitialDate(state.uri.queryParameters['date']),
              onSave: (payload) async {
                await controller.saveDaily(payload: payload);
                if (context.mounted) {
                  context.pop();
                }
              },
            ),
          ),
        ),
        GoRoute(
          path: '/dailies/:id/edit',
          builder: (context, state) {
            final dailyId = state.pathParameters['id'];
            return ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final existing =
                    dailyId != null ? controller.findDailyById(dailyId) : null;
                return DailyEditorSheet(
                  isCreator: existing?.isCreator ?? true,
                  availableGroupNames: controller.availableGroupNames,
                  initialTitle: existing?.title ?? '',
                  initialAlarmType:
                      existing?.alarmType ?? DailyAlarmType.ping,
                  initialScheduledAt: existing?.scheduledAt,
                  initialGroupId: existing?.groupId,
                  initialNoteText: existing?.noteText ?? '',
                  initialFallbackNoteText: existing?.fallbackNoteText ?? '',
                  initialIsEssential: existing?.isEssential ?? false,
                  initialIncludeSelf: existing != null &&
                      existing.recipients.any((r) => r.userId == 'local-user'),
                  initialChecklistItems:
                      existing?.checklistItems ?? const <DailyChecklistEntry>[],
                  initialVoiceClipPath: existing?.voiceClipLocalPath,
                  initialVoiceClipDurationMs: existing?.voiceClipDurationMs,
                  onSave: (payload) async {
                    await controller.saveDaily(
                      existingId: existing?.id,
                      payload: payload,
                    );
                    if (context.mounted) {
                      context.pop();
                    }
                  },
                  onDelete: existing == null
                      ? null
                      : () async {
                          await controller.deleteDaily(existing.id);
                          if (context.mounted) {
                            context.pop();
                          }
                        },
                );
              },
            );
          },
        ),
        GoRoute(
          path: '/alarm/:dailyId',
          builder: (context, state) {
            final dailyId = state.pathParameters['dailyId'] ?? 'unknown';
            return ListenableBuilder(
              listenable: controller,
              builder: (context, _) {
                final existing = controller.findDailyById(dailyId);
                final audioPath = existing?.voiceClipLocalPath;
                return AlarmOverlayScreen(
                  alarm: ScheduledAlarmRequest(
                    dailyId: dailyId,
                    groupId: existing?.groupId,
                    title: existing?.title ?? 'Shared Daily Alarm',
                    senderName: existing?.effectiveCreatorLabel ?? 'Member',
                    noteText: existing?.noteText ??
                        'Gentle morning check-in from Shared Dailies.',
                    fallbackNoteText: existing?.fallbackNoteText,
                    audioFilePath: audioPath,
                    clipDurationMs: existing?.voiceClipDurationMs,
                    scheduledAt: existing?.scheduledAt ?? DateTime.now(),
                    snoozeCount: controller.snoozeCountFor(dailyId),
                  ),
                  isSurvivalMode:
                      controller.batteryMode == BatteryMode.survival,
                  onStartAudioPlayback: audioPath == null
                      ? null
                      : () => unawaited(_audioService.playFile(audioPath)),
                  onDismiss: () async {
                    controller.resetSnoozeCount(dailyId);
                    await _audioService.stopPlayback();
                    if (!context.mounted) return;
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/dashboard');
                    }
                  },
                  onSnooze: () async {
                    await controller.snoozeDailyAlarm(dailyId);
                    await _audioService.stopPlayback();
                    if (!context.mounted) return;
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/dashboard');
                    }
                  },
                  onSendQuickReply: (msg) =>
                      controller.recordQuickReply(dailyId, msg),
                );
              },
            );
          },
        ),
        GoRoute(
          path: '/settings/guardrails',
          builder: (context, state) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) => GuardrailsSettingsScreen(
              activeDeviceName: controller.deviceName,
              isThisPhoneActiveDevice: controller.isThisPhoneActiveDevice,
              timezone: controller.detectedTimezone,
              quietHoursEnabled: controller.quietHoursEnabled,
              quietHoursStart: controller.quietHoursStart,
              quietHoursEnd: controller.quietHoursEnd,
              inviteCode: controller.activeInviteCode,
              memberCount: controller.activeMemberCount,
              permissions: controller.senderPermissions,
              onMakeThisMyAlarmDevice: controller.makeThisMyAlarmDevice,
              onToggleQuietHours: controller.toggleQuietHours,
              onToggleSenderPermission: controller.toggleSenderPermission,
              onLeaveGroup: () {
                controller.leaveActiveGroup();
                context.go('/groups');
              },
              onDeleteAccount: () async {
                await controller.resetSession();
                if (context.mounted) {
                  context.go('/auth');
                }
              },
            ),
          ),
        ),
        GoRoute(
          path: '/legal/terms',
          builder: (context, state) => const LegalDocumentScreen(
            type: LegalDocumentType.terms,
          ),
        ),
        GoRoute(
          path: '/legal/privacy',
          builder: (context, state) => const LegalDocumentScreen(
            type: LegalDocumentType.privacy,
          ),
        ),
        GoRoute(
          path: '/approvals',
          builder: (context, state) => ListenableBuilder(
            listenable: controller,
            builder: (context, _) => PendingApprovalsScreen(
              pendingItems: controller.pendingApprovals,
              onAccept: controller.acceptPendingApproval,
              onDecline: controller.declinePendingApproval,
            ),
          ),
        ),
      ],
    );
  }
}
