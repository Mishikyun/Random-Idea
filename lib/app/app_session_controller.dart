import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../core/config/app_config.dart';
import '../features/alarms/data/native_alarm_and_audio_service.dart';
import '../features/alarms/domain/alarm_models.dart';
import '../features/alarms/engine/android_alarm_engine.dart';
import '../features/auth/domain/user_profile.dart';
import '../features/dailies/domain/daily_view_model.dart';
import '../features/dailies/presentation/daily_editor_sheet.dart';
import '../features/groups/data/group_repository.dart';
import '../features/groups/domain/invite_code.dart';
import '../features/guardrails/domain/quiet_hours_evaluator.dart';
import '../features/guardrails/presentation/guardrails_settings_screen.dart';
import 'local_session_store.dart';

enum ActivityEventKind {
  dailyScheduled,
  dailyCompleted,
  quickReply,
  circleUpdated,
}

@immutable
class ActivityEventEntry {
  const ActivityEventEntry({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.kind,
  });

  final String id;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final ActivityEventKind kind;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toUtc().toIso8601String(),
        'kind': kind.name,
      };

  factory ActivityEventEntry.fromJson(Map<String, dynamic> json) {
    final kindName =
        json['kind'] as String? ?? ActivityEventKind.dailyScheduled.name;
    final parsedKind = ActivityEventKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => ActivityEventKind.dailyScheduled,
    );
    return ActivityEventEntry(
      id: json['id'] as String,
      title: json['title'] as String,
      subtitle: json['subtitle'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String).toUtc(),
      kind: parsedKind,
    );
  }
}

/// Holds live interactive offline-first app session state with automatic
/// serialized JSON persistence, Quiet Hours re-evaluation, snooze tracking,
/// 7-day voice-clip expiry, and native Android alarm arming.
class AppSessionController extends ChangeNotifier {
  AppSessionController({
    this.uuid = const Uuid(),
    LocalSessionStore? store,
    NativeAlarmService? alarmService,
    NativeVoiceAudioService? voiceAudioService,
  })  : _store = store ?? MemoryLocalSessionStore(),
        _alarmService = alarmService ?? const MethodChannelNativeAlarmService(),
        _voiceAudioService =
            voiceAudioService ?? const MethodChannelNativeVoiceAudioService();

  final Uuid uuid;
  final LocalSessionStore _store;
  final NativeAlarmService _alarmService;
  final NativeVoiceAudioService _voiceAudioService;

  String _displayName = 'You';
  String _detectedTimezone = 'Local';
  String _deviceName = 'This phone';
  bool _isThisPhoneActiveDevice = true;
  bool _onboardingCompleted = false;
  BatteryMode _batteryMode = BatteryMode.normal;
  ThemeMode _themeMode = ThemeMode.system;
  bool _quietHoursEnabled = false;
  String _quietHoursStart = '22:30';
  String _quietHoursEnd = '07:00';

  final List<GroupModel> _groups = <GroupModel>[];
  final List<DailyViewModel> _dailies = <DailyViewModel>[];
  final List<ScheduledAlarmRequest> _pendingApprovals =
      <ScheduledAlarmRequest>[];
  final List<SenderPermissionEntry> _senderPermissions =
      <SenderPermissionEntry>[];
  final List<ActivityEventEntry> _activityEvents = <ActivityEventEntry>[];
  final Map<String, int> _snoozeCounts = <String, int>{};

  String get displayName => _displayName;
  String get detectedTimezone => _detectedTimezone;
  String get deviceName => _deviceName;
  bool get isThisPhoneActiveDevice => _isThisPhoneActiveDevice;
  bool get onboardingCompleted => _onboardingCompleted;
  BatteryMode get batteryMode => _batteryMode;
  ThemeMode get themeMode => _themeMode;
  bool get quietHoursEnabled => _quietHoursEnabled;
  String get quietHoursStart => _quietHoursStart;
  String get quietHoursEnd => _quietHoursEnd;

  List<GroupModel> get groups => List<GroupModel>.unmodifiable(_groups);
  List<DailyViewModel> get dailies => List<DailyViewModel>.unmodifiable(_dailies);
  List<ScheduledAlarmRequest> get pendingApprovals =>
      List<ScheduledAlarmRequest>.unmodifiable(_pendingApprovals);
  List<SenderPermissionEntry> get senderPermissions =>
      List<SenderPermissionEntry>.unmodifiable(_senderPermissions);
  List<ActivityEventEntry> get activityEvents =>
      List<ActivityEventEntry>.unmodifiable(_activityEvents);

  int snoozeCountFor(String dailyId) => _snoozeCounts[dailyId] ?? 0;

  Map<String, String> get availableGroupNames => {
        for (final group in _groups) group.id: group.name,
      };

  String get activeInviteCode =>
      _groups.isNotEmpty ? _groups.first.inviteCode : 'No active Group';

  int get activeMemberCount => _groups.isNotEmpty ? 1 : 0;

  int get armedAlarmCount =>
      _dailies.where((d) => d.alarmType != DailyAlarmType.silent).length;

  Map<DateTime, int> scheduledCountsByLocalDate() {
    final counts = <DateTime, int>{};
    for (final daily in _dailies) {
      final local = daily.scheduledAt.toLocal();
      final key = DateTime(local.year, local.month, local.day);
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  List<DailyViewModel> dailiesForLocalDate(DateTime day) {
    final target = DateTime(day.year, day.month, day.day);
    final matches = _dailies.where((daily) {
      final local = daily.scheduledAt.toLocal();
      return DateTime(local.year, local.month, local.day) == target;
    }).toList()
      ..sort((a, b) => a.scheduledAt.compareTo(b.scheduledAt));
    return matches;
  }

  Future<void> hydrate() async {
    final data = await _store.read();
    if (data == null) return;

    _displayName = (data['display_name'] as String?) ?? 'You';
    _detectedTimezone = (data['timezone'] as String?) ?? 'Local';
    _deviceName = (data['device_name'] as String?) ?? 'This phone';
    _isThisPhoneActiveDevice = data['is_active_device'] as bool? ?? true;
    _onboardingCompleted = data['onboarding_completed'] as bool? ?? false;
    _batteryMode = BatteryMode.fromDb(
      (data['battery_mode'] as String?) ?? 'normal',
    );
    final themeName = data['theme_mode'] as String? ?? 'system';
    _themeMode = ThemeMode.values.firstWhere(
      (t) => t.name == themeName,
      orElse: () => ThemeMode.system,
    );
    _quietHoursEnabled = data['quiet_hours_enabled'] as bool? ?? false;
    _quietHoursStart = (data['quiet_hours_start'] as String?) ?? '22:30';
    _quietHoursEnd = (data['quiet_hours_end'] as String?) ?? '07:00';

    _groups
      ..clear()
      ..addAll(
        (data['groups'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(GroupModel.fromJson),
      );

    _dailies
      ..clear()
      ..addAll(
        (data['dailies'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(DailyViewModel.fromJson),
      );

    _activityEvents
      ..clear()
      ..addAll(
        (data['activity_events'] as List<dynamic>? ?? const [])
            .whereType<Map<String, dynamic>>()
            .map(ActivityEventEntry.fromJson),
      );

    _snoozeCounts.clear();
    final rawSnoozes = data['snooze_counts'] as Map<String, dynamic>?;
    if (rawSnoozes != null) {
      for (final entry in rawSnoozes.entries) {
        final count = (entry.value as num?)?.toInt();
        if (count != null && count > 0) {
          _snoozeCounts[entry.key] = count;
        }
      }
    }

    await purgeExpiredVoiceClips();
    notifyListeners();
  }

  /// ADR 0006 / Q12: Purge voice clip audio 7 days after scheduled_at while preserving Daily text/notes.
  Future<int> purgeExpiredVoiceClips({DateTime? nowUtc}) async {
    final now = (nowUtc ?? DateTime.now()).toUtc();
    var purged = 0;
    for (var i = 0; i < _dailies.length; i++) {
      final daily = _dailies[i];
      if (!daily.hasRetainedVoiceClip) continue;
      final expiry = daily.scheduledAt
          .toUtc()
          .add(const Duration(days: AppConfig.voiceClipRetentionDays));
      if (!now.isAfter(expiry)) continue;

      final oldPath = daily.voiceClipLocalPath;
      if (oldPath != null) {
        unawaited(_voiceAudioService.cancelRecording(oldPath));
      }
      _dailies[i] = DailyViewModel(
        id: daily.id,
        title: daily.title,
        scheduledAt: daily.scheduledAt,
        alarmType: daily.alarmType,
        isCreator: daily.isCreator,
        groupId: daily.groupId,
        groupName: daily.groupName,
        creatorName: daily.creatorName,
        createdByDeleted: daily.createdByDeleted,
        noteText: daily.noteText,
        fallbackNoteText: daily.fallbackNoteText,
        isEssential: daily.isEssential,
        isCompleted: daily.isCompleted,
        hasRetainedVoiceClip: false,
        hadVoiceClipExpired: true,
        voiceClipLocalPath: null,
        voiceClipDurationMs: null,
        checklistItems: daily.checklistItems,
        recipients: daily.recipients,
        latestQuickReply: daily.latestQuickReply,
      );
      purged++;
    }
    if (purged > 0) {
      _persist();
      notifyListeners();
    }
    return purged;
  }

  void _persist() {
    unawaited(
      _store.write(<String, dynamic>{
        'display_name': _displayName,
        'timezone': _detectedTimezone,
        'device_name': _deviceName,
        'is_active_device': _isThisPhoneActiveDevice,
        'onboarding_completed': _onboardingCompleted,
        'battery_mode': _batteryMode.dbValue,
        'theme_mode': _themeMode.name,
        'quiet_hours_enabled': _quietHoursEnabled,
        'quiet_hours_start': _quietHoursStart,
        'quiet_hours_end': _quietHoursEnd,
        'snooze_counts': _snoozeCounts,
        'groups': _groups
            .map(
              (g) => <String, dynamic>{
                'id': g.id,
                'name': g.name,
                'invite_code': g.inviteCode,
                'created_by': g.createdBy,
              },
            )
            .toList(),
        'dailies': _dailies.map((d) => d.toJson()).toList(),
        'activity_events': _activityEvents.map((e) => e.toJson()).toList(),
      }),
    );
  }

  void _recordActivity({
    required String title,
    required String subtitle,
    required ActivityEventKind kind,
  }) {
    _activityEvents.insert(
      0,
      ActivityEventEntry(
        id: uuid.v4(),
        title: title,
        subtitle: subtitle,
        timestamp: DateTime.now().toUtc(),
        kind: kind,
      ),
    );
    if (_activityEvents.length > 50) {
      _activityEvents.removeRange(50, _activityEvents.length);
    }
  }

  bool _isDowngradedByQuietHours(DailyViewModel daily) {
    if (!_quietHoursEnabled) return false;
    return QuietHoursEvaluator.shouldDowngrade(
      localTime: daily.scheduledAt.toLocal(),
      quietHoursStart: _quietHoursStart,
      quietHoursEnd: _quietHoursEnd,
      isSelfScheduled: daily.isCreator,
    );
  }

  void _syncNativeAlarm(DailyViewModel daily) {
    final alarmId = AndroidAlarmEngine.computeNativeAlarmId(daily.id);
    if (!_isThisPhoneActiveDevice ||
        daily.alarmType == DailyAlarmType.silent ||
        daily.isCompleted ||
        _isDowngradedByQuietHours(daily) ||
        daily.scheduledAt.toUtc().isBefore(DateTime.now().toUtc())) {
      unawaited(_alarmService.cancelAlarm(alarmId));
      return;
    }

    unawaited(
      _alarmService.scheduleAlarm(
        id: alarmId,
        scheduledAt: daily.scheduledAt,
        dailyId: daily.id,
        title: daily.title,
        body: daily.noteText ?? 'Scheduled Daily reminder',
        audioPath: daily.voiceClipLocalPath,
      ),
    );
  }

  void _resyncAllAlarms() {
    for (final daily in _dailies) {
      _syncNativeAlarm(daily);
    }
  }

  Future<bool> snoozeDailyAlarm(String dailyId, {DateTime? nowUtc}) async {
    final current = snoozeCountFor(dailyId);
    if (current >= AppConfig.maxSnoozes) {
      return false;
    }
    final nextCount = current + 1;
    _snoozeCounts[dailyId] = nextCount;
    final daily = findDailyById(dailyId);
    final snoozeTarget = (nowUtc ?? DateTime.now().toUtc())
        .add(const Duration(seconds: AppConfig.snoozeDurationSeconds));

    if (_isThisPhoneActiveDevice) {
      await _alarmService.scheduleAlarm(
        id: AndroidAlarmEngine.computeNativeAlarmId(dailyId),
        scheduledAt: snoozeTarget,
        dailyId: dailyId,
        title: daily?.title ?? 'Shared Daily Alarm',
        body: 'Snoozed ($nextCount/${AppConfig.maxSnoozes})',
        audioPath: daily?.voiceClipLocalPath,
      );
    }

    _recordActivity(
      title:
          'Snoozed "${daily?.title ?? 'Alarm'}" (${AppConfig.snoozeDurationSeconds ~/ 60}m)',
      subtitle: 'Snooze $nextCount of ${AppConfig.maxSnoozes}',
      kind: ActivityEventKind.dailyScheduled,
    );
    notifyListeners();
    _persist();
    return true;
  }

  void resetSnoozeCount(String dailyId) {
    if (_snoozeCounts.remove(dailyId) != null) {
      notifyListeners();
      _persist();
    }
  }

  Future<String?> consumeLaunchAlarmDailyId() =>
      _alarmService.consumeLaunchAlarmDailyId();

  Future<void> loadDeviceContext() async {
    try {
      final tz = await FlutterTimezone.getLocalTimezone();
      if (tz.trim().isNotEmpty && tz != _detectedTimezone) {
        _detectedTimezone = tz.trim();
        _resyncAllAlarms();
        notifyListeners();
        _persist();
      }
    } on MissingPluginException {
      // Safe fallback in headless tests / desktop shells.
    } on PlatformException {
      // Keep default timezone string.
    }
  }

  Future<void> sendEmailOtp(String rawEmail) async {
    final clean = rawEmail.trim();
    if (clean.isEmpty || !clean.contains('@')) {
      throw const FormatException('Enter a valid email address.');
    }
  }

  Future<void> verifyEmailOtp(String rawEmail, String rawCode) async {
    final cleanEmail = rawEmail.trim();
    final cleanCode = rawCode.trim();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      throw const FormatException('Enter a valid email address.');
    }
    if (cleanCode.length < 6) {
      throw const FormatException('Enter the 6-digit verification code.');
    }
  }

  Future<void> setProfile(String displayName) async {
    final clean = displayName.trim();
    if (clean.isEmpty || clean.length > 50) {
      throw const FormatException('Please enter a name (1–50 characters).');
    }
    _displayName = clean;
    notifyListeners();
    _persist();
  }

  Future<void> createGroup(String rawName) async {
    final clean = rawName.trim();
    if (clean.isEmpty || clean.length > 60) {
      throw const FormatException('Enter a Group name (1–60 characters).');
    }
    final group = GroupModel(
      id: uuid.v4(),
      name: clean,
      inviteCode: InviteCode.generate(),
      createdBy: 'local-user',
    );
    _groups.add(group);
    _recordActivity(
      title: 'Created circle "$clean"',
      subtitle: 'Invite code: ${group.inviteCode}',
      kind: ActivityEventKind.circleUpdated,
    );
    notifyListeners();
    _persist();
  }

  Future<void> joinGroup(String rawCode) async {
    final normalized = InviteCode.normalize(rawCode);
    if (!InviteCode.isValid(normalized)) {
      throw const FormatException(
        'Enter an 8-character invite code (XXXX-XXXX).',
      );
    }
    final existing = _groups.any((g) => g.inviteCode == normalized);
    if (!existing) {
      _groups.add(
        GroupModel(
          id: uuid.v4(),
          name: 'Joined Group',
          inviteCode: normalized,
          createdBy: 'member-owner',
        ),
      );
      _recordActivity(
        title: 'Joined Circle',
        subtitle: 'Invite code: $normalized',
        kind: ActivityEventKind.circleUpdated,
      );
      notifyListeners();
      _persist();
    }
  }

  void completeOnboarding() {
    _onboardingCompleted = true;
    if (_dailies.isEmpty) {
      final now = DateTime.now();
      final todayMorning = DateTime(now.year, now.month, now.day, 8, 30);
      final todayEvening = DateTime(now.year, now.month, now.day, 19, 0);
      final tomorrowMorning = DateTime(now.year, now.month, now.day)
          .add(const Duration(days: 1, hours: 9));

      _dailies.add(
        DailyViewModel(
          id: uuid.v4(),
          title: 'Morning water & sunlight',
          scheduledAt: todayMorning.toUtc(),
          alarmType: DailyAlarmType.ping,
          isCreator: true,
          creatorName: _displayName,
          isEssential: true,
          noteText: '5 minutes outside before checking messages.',
          checklistItems: const [
            DailyChecklistEntry(
              id: 'c1',
              label: 'Glass of water',
              isCompleted: false,
            ),
            DailyChecklistEntry(
              id: 'c2',
              label: 'Quick stretch',
              isCompleted: false,
            ),
          ],
          recipients: [
            DailyRecipientStatus(
              userId: 'local-user',
              displayName: _displayName,
              syncStatus: RecipientSyncStatus.synced,
            ),
          ],
        ),
      );

      final firstGroup = _groups.isNotEmpty ? _groups.first : null;
      _dailies.add(
        DailyViewModel(
          id: uuid.v4(),
          title: firstGroup != null
              ? 'Evening check-in (${firstGroup.name})'
              : 'Wind down & prep tomorrow',
          scheduledAt: todayEvening.toUtc(),
          alarmType: DailyAlarmType.silent,
          isCreator: true,
          groupId: firstGroup?.id,
          groupName: firstGroup?.name,
          creatorName: _displayName,
          isEssential: false,
          noteText: 'Jot down one small win from today.',
          fallbackNoteText: 'Too tired? Skip prep and head straight to rest.',
        ),
      );

      _dailies.add(
        DailyViewModel(
          id: uuid.v4(),
          title: 'Tomorrow gentle wake-up',
          scheduledAt: tomorrowMorning.toUtc(),
          alarmType: DailyAlarmType.voiceAlarm,
          isCreator: true,
          groupId: firstGroup?.id,
          groupName: firstGroup?.name,
          creatorName: _displayName,
          isEssential: true,
          noteText: 'Start tomorrow with a calm pace.',
          recipients: [
            DailyRecipientStatus(
              userId: 'local-user',
              displayName: _displayName,
              syncStatus: RecipientSyncStatus.synced,
            ),
          ],
        ),
      );

      _resyncAllAlarms();
      _recordActivity(
        title: 'Starter Dailies ready',
        subtitle: 'Added starter schedule for Today and Tomorrow',
        kind: ActivityEventKind.dailyScheduled,
      );
    }
    notifyListeners();
    _persist();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    _persist();
  }

  void setBatteryMode(BatteryMode mode) {
    if (_batteryMode == mode) return;
    _batteryMode = mode;
    notifyListeners();
    _persist();
  }

  void cycleBatteryMode() {
    switch (_batteryMode) {
      case BatteryMode.fullSend:
        _batteryMode = BatteryMode.normal;
      case BatteryMode.normal:
        _batteryMode = BatteryMode.survival;
      case BatteryMode.survival:
        _batteryMode = BatteryMode.fullSend;
    }
    notifyListeners();
    _persist();
  }

  DailyViewModel? findDailyById(String id) {
    for (final daily in _dailies) {
      if (daily.id == id) return daily;
    }
    return null;
  }

  Future<void> saveDaily({
    String? existingId,
    required DailyDraftPayload payload,
  }) async {
    final targetGroupName =
        payload.groupId != null ? availableGroupNames[payload.groupId] : null;
    final scheduled = payload.scheduledAt ??
        DateTime.now().add(const Duration(hours: 1)).toUtc();
    final hasClip = payload.alarmType == DailyAlarmType.voiceAlarm &&
        payload.voiceClipLocalPath != null;

    if (existingId != null) {
      final index = _dailies.indexWhere((d) => d.id == existingId);
      if (index != -1) {
        final existing = _dailies[index];
        final updated = DailyViewModel(
          id: existing.id,
          title: existing.isCreator ? payload.title : existing.title,
          scheduledAt: existing.isCreator ? scheduled : existing.scheduledAt,
          alarmType: existing.isCreator ? payload.alarmType : existing.alarmType,
          isCreator: existing.isCreator,
          groupId: existing.isCreator ? payload.groupId : existing.groupId,
          groupName: existing.isCreator ? targetGroupName : existing.groupName,
          creatorName: existing.creatorName,
          createdByDeleted: existing.createdByDeleted,
          noteText: payload.noteText,
          fallbackNoteText: payload.fallbackNoteText,
          isEssential:
              existing.isCreator ? payload.isEssential : existing.isEssential,
          isCompleted: existing.isCompleted,
          hasRetainedVoiceClip:
              existing.isCreator ? hasClip : existing.hasRetainedVoiceClip,
          hadVoiceClipExpired: existing.hadVoiceClipExpired,
          voiceClipLocalPath: existing.isCreator
              ? payload.voiceClipLocalPath
              : existing.voiceClipLocalPath,
          voiceClipDurationMs: existing.isCreator
              ? payload.voiceClipDurationMs
              : existing.voiceClipDurationMs,
          checklistItems: payload.checklistItems ?? existing.checklistItems,
          recipients: existing.recipients,
          latestQuickReply: existing.latestQuickReply,
        );
        _dailies[index] = updated;
        _syncNativeAlarm(updated);
        _recordActivity(
          title: 'Updated "${updated.title}"',
          subtitle: 'Schedule synced locally',
          kind: ActivityEventKind.dailyScheduled,
        );
        notifyListeners();
        _persist();
        return;
      }
    }

    final created = DailyViewModel(
      id: uuid.v4(),
      title: payload.title,
      scheduledAt: scheduled,
      alarmType: payload.alarmType,
      isCreator: true,
      groupId: payload.groupId,
      groupName: targetGroupName,
      creatorName: _displayName,
      noteText: payload.noteText,
      fallbackNoteText: payload.fallbackNoteText,
      isEssential: payload.isEssential,
      hasRetainedVoiceClip: hasClip,
      voiceClipLocalPath: payload.voiceClipLocalPath,
      voiceClipDurationMs: payload.voiceClipDurationMs,
      checklistItems: payload.checklistItems ?? const <DailyChecklistEntry>[],
      recipients: payload.includeSelfAsRecipient || payload.isPersonal
          ? [
              DailyRecipientStatus(
                userId: 'local-user',
                displayName: _displayName,
                syncStatus: RecipientSyncStatus.synced,
              ),
            ]
          : const [],
    );
    _dailies.add(created);
    _syncNativeAlarm(created);
    _recordActivity(
      title: 'Scheduled "${created.title}"',
      subtitle: '${created.scopeLabel} • ${created.alarmType.label}',
      kind: ActivityEventKind.dailyScheduled,
    );
    notifyListeners();
    _persist();
  }

  Future<void> deleteDaily(String dailyId) async {
    final index = _dailies.indexWhere((d) => d.id == dailyId);
    if (index == -1) return;
    final removed = _dailies.removeAt(index);
    _snoozeCounts.remove(dailyId);
    unawaited(
      _alarmService.cancelAlarm(
        AndroidAlarmEngine.computeNativeAlarmId(dailyId),
      ),
    );
    if (removed.voiceClipLocalPath != null) {
      unawaited(
        _voiceAudioService.cancelRecording(removed.voiceClipLocalPath),
      );
    }
    _recordActivity(
      title: 'Deleted "${removed.title}"',
      subtitle: 'Cancelled local alarm',
      kind: ActivityEventKind.dailyScheduled,
    );
    notifyListeners();
    _persist();
  }

  void toggleDailyCompleted(String dailyId) {
    final index = _dailies.indexWhere((d) => d.id == dailyId);
    if (index == -1) return;
    final existing = _dailies[index];
    final next = existing.copyWith(isCompleted: !existing.isCompleted);
    _dailies[index] = next;
    _syncNativeAlarm(next);
    if (next.isCompleted) {
      _recordActivity(
        title: 'Completed "${next.title}"',
        subtitle: next.scopeLabel,
        kind: ActivityEventKind.dailyCompleted,
      );
    }
    notifyListeners();
    _persist();
  }

  void toggleChecklistItem(String dailyId, String itemId) {
    final index = _dailies.indexWhere((d) => d.id == dailyId);
    if (index == -1) return;
    final existing = _dailies[index];
    final updatedItems = existing.checklistItems
        .map(
          (item) => item.id == itemId
              ? item.copyWith(isCompleted: !item.isCompleted)
              : item,
        )
        .toList();
    _dailies[index] = existing.copyWith(checklistItems: updatedItems);
    notifyListeners();
    _persist();
  }

  void duplicateDailyForTomorrow(DailyViewModel daily) {
    final nextLocal = daily.scheduledAt.toLocal().add(const Duration(days: 1));
    final copy = DailyViewModel(
      id: uuid.v4(),
      title: daily.title,
      scheduledAt: nextLocal.toUtc(),
      alarmType: daily.alarmType,
      isCreator: true,
      groupId: daily.groupId,
      groupName: daily.groupName,
      creatorName: _displayName,
      noteText: daily.noteText,
      fallbackNoteText: daily.fallbackNoteText,
      isEssential: daily.isEssential,
      hasRetainedVoiceClip: daily.hasRetainedVoiceClip,
      voiceClipLocalPath: daily.voiceClipLocalPath,
      voiceClipDurationMs: daily.voiceClipDurationMs,
      checklistItems: daily.checklistItems
          .map(
            (c) => DailyChecklistEntry(
              id: uuid.v4(),
              label: c.label,
              isCompleted: false,
            ),
          )
          .toList(),
    );
    _dailies.add(copy);
    _syncNativeAlarm(copy);
    _recordActivity(
      title: 'Duplicated "${copy.title}" for tomorrow',
      subtitle: copy.scopeLabel,
      kind: ActivityEventKind.dailyScheduled,
    );
    notifyListeners();
    _persist();
  }

  Future<void> recordQuickReply(String dailyId, String message) async {
    final clean = message.trim();
    if (clean.isEmpty) return;
    final index = _dailies.indexWhere((d) => d.id == dailyId);
    if (index != -1) {
      final existing = _dailies[index];
      _dailies[index] = existing.copyWith(
        latestQuickReply: DailyQuickReplyEntry(
          senderName: _displayName,
          message: clean,
        ),
      );
    }
    _recordActivity(
      title: 'Quick Reply sent',
      subtitle: '"$clean"',
      kind: ActivityEventKind.quickReply,
    );
    notifyListeners();
    _persist();
  }

  void makeThisMyAlarmDevice() {
    _isThisPhoneActiveDevice = true;
    _deviceName = 'This phone';
    _resyncAllAlarms();
    notifyListeners();
    _persist();
  }

  void toggleQuietHours(bool enabled) {
    _quietHoursEnabled = enabled;
    _resyncAllAlarms();
    notifyListeners();
    _persist();
  }

  void setQuietHoursWindow({required String start, required String end}) {
    _quietHoursStart = start;
    _quietHoursEnd = end;
    _resyncAllAlarms();
    notifyListeners();
    _persist();
  }

  void toggleSenderPermission(
    SenderPermissionEntry entry,
    bool allowDirectAlarms,
  ) {
    final index = _senderPermissions.indexWhere(
      (e) => e.groupId == entry.groupId && e.senderId == entry.senderId,
    );
    if (index != -1) {
      _senderPermissions[index] = SenderPermissionEntry(
        groupId: entry.groupId,
        groupName: entry.groupName,
        senderId: entry.senderId,
        senderName: entry.senderName,
        allowDirectAlarms: allowDirectAlarms,
      );
      notifyListeners();
      _persist();
    }
  }

  Future<void> acceptPendingApproval(ScheduledAlarmRequest item) async {
    _pendingApprovals.removeWhere((p) => p.dailyId == item.dailyId);
    notifyListeners();
    _persist();
  }

  Future<void> declinePendingApproval(ScheduledAlarmRequest item) async {
    _pendingApprovals.removeWhere((p) => p.dailyId == item.dailyId);
    notifyListeners();
    _persist();
  }

  void leaveGroupById(String groupId) {
    _groups.removeWhere((g) => g.id == groupId);
    final removed = _dailies.where((d) => d.groupId == groupId).toList();
    for (final d in removed) {
      _snoozeCounts.remove(d.id);
      unawaited(
        _alarmService.cancelAlarm(AndroidAlarmEngine.computeNativeAlarmId(d.id)),
      );
      if (d.voiceClipLocalPath != null) {
        unawaited(_voiceAudioService.cancelRecording(d.voiceClipLocalPath));
      }
    }
    _dailies.removeWhere((d) => d.groupId == groupId);
    _senderPermissions.removeWhere((s) => s.groupId == groupId);
    notifyListeners();
    _persist();
  }

  void leaveActiveGroup() {
    if (_groups.isNotEmpty) {
      leaveGroupById(_groups.first.id);
    }
  }

  void signOut() {
    _onboardingCompleted = false;
    notifyListeners();
    _persist();
  }

  Future<void> resetSession() async {
    for (final d in _dailies) {
      unawaited(
        _alarmService.cancelAlarm(AndroidAlarmEngine.computeNativeAlarmId(d.id)),
      );
      if (d.voiceClipLocalPath != null) {
        unawaited(_voiceAudioService.cancelRecording(d.voiceClipLocalPath));
      }
    }
    _groups.clear();
    _dailies.clear();
    _pendingApprovals.clear();
    _senderPermissions.clear();
    _activityEvents.clear();
    _snoozeCounts.clear();
    _displayName = 'You';
    _onboardingCompleted = false;
    _batteryMode = BatteryMode.normal;
    _themeMode = ThemeMode.system;
    _quietHoursEnabled = false;
    _quietHoursStart = '22:30';
    _quietHoursEnd = '07:00';
    await _store.clear();
    notifyListeners();
  }
}
