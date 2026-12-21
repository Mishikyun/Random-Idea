import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_dailies/app/app_session_controller.dart';
import 'package:shared_dailies/app/local_session_store.dart';
import 'package:shared_dailies/core/config/app_config.dart';
import 'package:shared_dailies/features/alarms/data/native_alarm_and_audio_service.dart';
import 'package:shared_dailies/features/auth/domain/user_profile.dart';
import 'package:shared_dailies/features/dailies/domain/daily_view_model.dart';
import 'package:shared_dailies/features/dailies/presentation/daily_editor_sheet.dart';

class _SpyNativeAlarmService implements NativeAlarmService {
  final List<int> scheduledIds = <int>[];
  final List<int> canceledIds = <int>[];

  @override
  Future<void> cancelAlarm(int id) async {
    canceledIds.add(id);
  }

  @override
  Future<String?> consumeLaunchAlarmDailyId() async => null;

  @override
  Future<void> scheduleAlarm({
    required int id,
    required DateTime scheduledAt,
    required String dailyId,
    required String title,
    required String body,
    String? audioPath,
  }) async {
    scheduledIds.add(id);
  }
}

class _SpyVoiceAudioService implements NativeVoiceAudioService {
  final List<String?> canceledPaths = <String?>[];

  @override
  Future<void> cancelRecording(String? filePath) async {
    canceledPaths.add(filePath);
  }

  @override
  Future<void> playFile(String filePath) async {}

  @override
  Future<bool> startRecording() async => true;

  @override
  Future<RecordedVoiceClip?> stopRecording() async => null;

  @override
  Future<void> stopPlayback() async {}
}

void main() {
  test(
      'AppSessionController persists & hydrates profile, Dailies, checklists, completion, Quick Replies, and native alarms',
      () async {
    final store = MemoryLocalSessionStore();
    final spyAlarms = _SpyNativeAlarmService();

    final first = AppSessionController(store: store, alarmService: spyAlarms);
    await first.setProfile('Maya');
    await first.createGroup('Morning Crew');
    first.setThemeMode(ThemeMode.dark);
    first.setBatteryMode(BatteryMode.survival);
    first.completeOnboarding();

    final futureTime = DateTime.now().add(const Duration(hours: 3)).toUtc();
    await first.saveDaily(
      payload: DailyDraftPayload(
        title: 'Take Tea & Pills',
        alarmType: DailyAlarmType.voiceAlarm,
        includeSelfAsRecipient: true,
        isEssential: true,
        isPersonal: false,
        groupId: first.groups.first.id,
        scheduledAt: futureTime,
        checklistItems: const [
          DailyChecklistEntry(id: 'i1', label: 'Boil water', isCompleted: false),
        ],
      ),
    );

    final addedDaily =
        first.dailies.firstWhere((d) => d.title == 'Take Tea & Pills');
    first.toggleChecklistItem(addedDaily.id, 'i1');
    first.toggleDailyCompleted(addedDaily.id);
    await first.recordQuickReply(addedDaily.id, 'Already awake!');

    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(spyAlarms.scheduledIds, isNotEmpty);

    // Rehydrate in a fresh controller simulating app restart.
    final second = AppSessionController(store: store, alarmService: spyAlarms);
    await second.hydrate();

    expect(second.onboardingCompleted, isTrue);
    expect(second.displayName, 'Maya');
    expect(second.themeMode, ThemeMode.dark);
    expect(second.batteryMode, BatteryMode.survival);
    expect(second.groups.single.name, 'Morning Crew');

    final rehydrated = second.findDailyById(addedDaily.id);
    expect(rehydrated, isNotNull);
    expect(rehydrated!.isCompleted, isTrue);
    expect(rehydrated.checklistItems.single.isCompleted, isTrue);
    expect(rehydrated.latestQuickReply?.message, 'Already awake!');
    expect(second.activityEvents, isNotEmpty);

    await second.deleteDaily(addedDaily.id);
    expect(second.findDailyById(addedDaily.id), isNull);
    expect(spyAlarms.canceledIds, isNotEmpty);
  });

  test(
      'FileLocalSessionStore serializes rapid concurrent writes without .tmp collision',
      () async {
    final tempDir = Directory.systemTemp.createTempSync('sd_store_test_');
    try {
      final store = FileLocalSessionStore(
        directoryProvider: () async => tempDir,
      );
      await Future.wait([
        for (var i = 0; i < 20; i++) store.write(<String, dynamic>{'seq': i}),
      ]);

      final loaded = await store.read();
      expect(loaded?['seq'], 19);
    } finally {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
      'AppSessionController enforces Snooze max 3/3, Quiet Hours downgrade, and 7-day voice clip expiry',
      () async {
    final store = MemoryLocalSessionStore();
    final spyAlarms = _SpyNativeAlarmService();
    final spyAudio = _SpyVoiceAudioService();

    final nowUtc = DateTime.now().toUtc();
    final futureNonCreator = DateTime(
      nowUtc.toLocal().year,
      nowUtc.toLocal().month,
      nowUtc.toLocal().day,
      23,
      0,
    ).add(const Duration(days: 1)).toUtc();
    final expiredAt = nowUtc.subtract(
      const Duration(days: AppConfig.voiceClipRetentionDays, minutes: 5),
    );
    final freshAt = nowUtc.subtract(const Duration(days: 2));

    await store.write(<String, dynamic>{
      'display_name': 'Sam',
      'onboarding_completed': true,
      'quiet_hours_enabled': false,
      'quiet_hours_start': '22:00',
      'quiet_hours_end': '07:00',
      'dailies': [
        DailyViewModel(
          id: 'incoming-night',
          title: 'Night Check',
          scheduledAt: futureNonCreator,
          alarmType: DailyAlarmType.ping,
          isCreator: false,
          groupId: 'g1',
        ).toJson(),
        DailyViewModel(
          id: 'expired-clip',
          title: 'Old Greeting',
          scheduledAt: expiredAt,
          alarmType: DailyAlarmType.voiceAlarm,
          isCreator: true,
          hasRetainedVoiceClip: true,
          voiceClipLocalPath: '/cache/voice_clips/old.m4a',
          voiceClipDurationMs: 6000,
        ).toJson(),
        DailyViewModel(
          id: 'fresh-clip',
          title: 'Recent Greeting',
          scheduledAt: freshAt,
          alarmType: DailyAlarmType.voiceAlarm,
          isCreator: true,
          hasRetainedVoiceClip: true,
          voiceClipLocalPath: '/cache/voice_clips/fresh.m4a',
          voiceClipDurationMs: 6500,
        ).toJson(),
      ],
    });

    final controller = AppSessionController(
      store: store,
      alarmService: spyAlarms,
      voiceAudioService: spyAudio,
    );
    await controller.hydrate();

    // 7-day clip expiry check on hydrate
    final expiredDaily = controller.findDailyById('expired-clip')!;
    expect(expiredDaily.hasRetainedVoiceClip, isFalse);
    expect(expiredDaily.hadVoiceClipExpired, isTrue);
    expect(expiredDaily.voiceClipLocalPath, isNull);
    expect(spyAudio.canceledPaths, contains('/cache/voice_clips/old.m4a'));

    final freshDaily = controller.findDailyById('fresh-clip')!;
    expect(freshDaily.hasRetainedVoiceClip, isTrue);

    // Quiet Hours re-evaluation cancels future incoming alarm during 22:00-07:00
    spyAlarms.canceledIds.clear();
    controller.toggleQuietHours(true);
    await Future<void>.delayed(const Duration(milliseconds: 10));
    expect(spyAlarms.canceledIds, isNotEmpty);

    // Snooze strictly caps at 3/3 and resets on Dismiss
    for (var i = 1; i <= AppConfig.maxSnoozes; i++) {
      final ok = await controller.snoozeDailyAlarm('fresh-clip');
      expect(ok, isTrue);
      expect(controller.snoozeCountFor('fresh-clip'), i);
    }
    expect(await controller.snoozeDailyAlarm('fresh-clip'), isFalse);
    expect(controller.snoozeCountFor('fresh-clip'), AppConfig.maxSnoozes);

    // Ensure jsonEncode works cleanly on stored snapshot
    final snapshot = await store.read();
    expect(jsonDecode(jsonEncode(snapshot))['snooze_counts']['fresh-clip'], 3);

    controller.resetSnoozeCount('fresh-clip');
    expect(controller.snoozeCountFor('fresh-clip'), 0);
  });
}
