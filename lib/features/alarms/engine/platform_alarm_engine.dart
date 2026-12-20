import '../domain/alarm_models.dart';

abstract interface class PlatformAlarmEngine {
  AlarmEngineType get engineType;

  Future<int> scheduleAlarm(ScheduledAlarmRequest request);

  Future<void> cancelAlarm({
    required String dailyId,
    required int nativeAlarmId,
  });

  Future<int> rescheduleAllAfterBoot(List<ScheduledAlarmRequest> futureAlarms);
}
