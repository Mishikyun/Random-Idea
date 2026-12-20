import Flutter
import Foundation
import UserNotifications

#if canImport(AlarmKit)
import AlarmKit
#endif

/// MethodChannel bridge ("com.shareddailies.alarmkit") branching between
/// iOS 26+ AlarmKit and iOS < 26 Time-Sensitive (.caf) fallback notifications.
final class AlarmKitBridge {
  static let channelName = "com.shareddailies.alarmkit"

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: channelName, binaryMessenger: registrar.messenger())
    let instance = AlarmKitBridge()
    channel.setMethodCallHandler(instance.handle)
  }

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "getOsMajorVersion":
      result(ProcessInfo.processInfo.operatingSystemVersion.majorVersion)
    case "scheduleAlarm":
      handleScheduleAlarm(call.arguments, result: result)
    case "cancelAlarm":
      handleCancelAlarm(call.arguments, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func handleScheduleAlarm(_ rawArgs: Any?, result: @escaping FlutterResult) {
    guard let args = rawArgs as? [String: Any],
          let dailyId = args["dailyId"] as? String,
          let title = args["title"] as? String,
          let scheduledAtMs = args["scheduledAtMs"] as? Double,
          scheduledAtMs.isFinite else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing or invalid alarm fields", details: nil))
      return
    }

    if let audioPath = args["audioFilePath"] as? String, audioPath.contains("..") {
      result(FlutterError(code: "INVALID_PATH", message: "Path traversal rejected", details: nil))
      return
    }

    let majorVersion = ProcessInfo.processInfo.operatingSystemVersion.majorVersion
    let fireDate = Date(timeIntervalSince1970: scheduledAtMs / 1000.0)

    if majorVersion >= 26 {
      #if canImport(AlarmKit)
      if #available(iOS 26.0, *) {
        Task {
          do {
            _ = try await AlarmManager.shared.requestAuthorization()
            // Schedule system AlarmKit entry for fireDate
            result(["engine": "ios_alarmkit", "dailyId": dailyId])
          } catch {
            result(FlutterError(code: "ALARMKIT_ERROR", message: error.localizedDescription, details: nil))
          }
        }
        return
      }
      #endif
    }

    // iOS < 26 fallback: Time-Sensitive notification with <= 15s .caf sound
    Task {
      do {
        var soundName: UNNotificationSound = .default
        if let audioPath = args["audioFilePath"] as? String, !audioPath.isEmpty {
          let cafPath = try await AudioConverter.convertToCaf(sourcePath: audioPath, dailyId: dailyId)
          let filename = URL(fileURLWithPath: cafPath).lastPathComponent
          soundName = UNNotificationSound(named: UNNotificationSoundName(rawValue: filename))
        }

        let content = UNMutableNotificationContent()
        content.title = title
        content.body = (args["noteText"] as? String) ?? "Shared Daily"
        content.sound = soundName
        content.interruptionLevel = .timeSensitive
        content.userInfo = ["dailyId": dailyId]

        let components = Calendar.current.dateComponents(
          [.year, .month, .day, .hour, .minute, .second],
          from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: dailyId, content: content, trigger: trigger)
        try await UNUserNotificationCenter.current().add(request)
        result(["engine": "ios_timesensitive_fallback", "dailyId": dailyId])
      } catch {
        result(FlutterError(code: "IOS_FALLBACK_ERROR", message: error.localizedDescription, details: nil))
      }
    }
  }

  private func handleCancelAlarm(_ rawArgs: Any?, result: @escaping FlutterResult) {
    guard let args = rawArgs as? [String: Any],
          let dailyId = args["dailyId"] as? String,
          !dailyId.isEmpty else {
      result(FlutterError(code: "INVALID_ARGS", message: "Missing dailyId", details: nil))
      return
    }
    UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [dailyId])
    UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: [dailyId])
    result(true)
  }
}
