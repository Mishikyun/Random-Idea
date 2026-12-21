import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

@immutable
class DevicePermissionsStatus {
  const DevicePermissionsStatus({
    required this.notificationsGranted,
    required this.exactAlarmsGranted,
  });

  const DevicePermissionsStatus.unknown()
      : notificationsGranted = false,
        exactAlarmsGranted = false;

  final bool notificationsGranted;
  final bool exactAlarmsGranted;

  bool get allGranted => notificationsGranted && exactAlarmsGranted;

  DevicePermissionsStatus copyWith({
    bool? notificationsGranted,
    bool? exactAlarmsGranted,
  }) {
    return DevicePermissionsStatus(
      notificationsGranted: notificationsGranted ?? this.notificationsGranted,
      exactAlarmsGranted: exactAlarmsGranted ?? this.exactAlarmsGranted,
    );
  }
}

/// Bridge to native alarm & notification permission checks/requests.
abstract interface class DevicePermissionsService {
  Future<DevicePermissionsStatus> getStatus();
  Future<bool> requestNotifications();
  Future<bool> requestExactAlarms();
}

/// MethodChannel implementation backed by MainActivity on Android.
/// Gracefully falls back when running in widget tests or unsupported hosts.
class MethodChannelDevicePermissionsService implements DevicePermissionsService {
  const MethodChannelDevicePermissionsService({
    MethodChannel channel = const MethodChannel('com.shareddailies/permissions'),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<DevicePermissionsStatus> getStatus() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>('getStatus');
      if (result == null) {
        return const DevicePermissionsStatus.unknown();
      }
      return DevicePermissionsStatus(
        notificationsGranted: result['notifications'] == true,
        exactAlarmsGranted: result['exactAlarms'] == true,
      );
    } on MissingPluginException {
      return const DevicePermissionsStatus.unknown();
    } on PlatformException {
      return const DevicePermissionsStatus.unknown();
    }
  }

  @override
  Future<bool> requestNotifications() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestNotifications');
      return granted == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> requestExactAlarms() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestExactAlarms');
      return granted == true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}
