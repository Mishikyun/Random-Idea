import 'package:flutter/foundation.dart';

enum BatteryMode {
  fullSend('full_send', 'Full Send'),
  normal('normal', 'Normal'),
  survival('survival', 'Survival Mode');

  const BatteryMode(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static BatteryMode fromDb(String value) {
    return BatteryMode.values.firstWhere(
      (mode) => mode.dbValue == value,
      orElse: () => BatteryMode.normal,
    );
  }
}

@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    required this.displayName,
    required this.batteryMode,
    required this.timezone,
    this.avatarUrl,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.activeDeviceId,
    this.activeDeviceName,
    this.fcmToken,
    this.platform,
    this.osMajorVersion,
  });

  final String id;
  final String displayName;
  final String? avatarUrl;
  final BatteryMode batteryMode;
  final String timezone;
  final String? quietHoursStart;
  final String? quietHoursEnd;
  final String? activeDeviceId;
  final String? activeDeviceName;
  final String? fcmToken;
  final String? platform;
  final int? osMajorVersion;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      displayName: json['display_name'] as String,
      avatarUrl: json['avatar_url'] as String?,
      batteryMode: BatteryMode.fromDb(
        (json['battery_mode'] as String?) ?? 'normal',
      ),
      timezone: (json['timezone'] as String?) ?? 'UTC',
      quietHoursStart: json['quiet_hours_start'] as String?,
      quietHoursEnd: json['quiet_hours_end'] as String?,
      activeDeviceId: json['active_device_id'] as String?,
      activeDeviceName: json['active_device_name'] as String?,
      fcmToken: json['fcm_token'] as String?,
      platform: json['platform'] as String?,
      osMajorVersion: (json['os_major_version'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toUpsertPayload() {
    return <String, dynamic>{
      'id': id,
      'display_name': displayName.trim(),
      'avatar_url': avatarUrl,
      'battery_mode': batteryMode.dbValue,
      'timezone': timezone,
      'quiet_hours_start': quietHoursStart,
      'quiet_hours_end': quietHoursEnd,
      'active_device_id': activeDeviceId,
      'active_device_name': activeDeviceName,
      'fcm_token': fcmToken,
      'platform': platform,
      'os_major_version': osMajorVersion,
    };
  }
}
