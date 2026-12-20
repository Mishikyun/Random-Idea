import AVFoundation
import Foundation

enum AudioConverterError: Error {
  case invalidPath
  case invalidAsset
  case exportFailed
}

/// Converts cached .m4a voice clips into <= 15s Linear PCM .caf files in Library/Sounds/
/// for iOS < 26 Time-Sensitive local notification fallback.
final class AudioConverter {
  static let maxDurationSeconds: Double = 15.0

  static func convertToCaf(
    sourcePath: String,
    dailyId: String
  ) async throws -> String {
    guard !sourcePath.contains("..") else {
      throw AudioConverterError.invalidPath
    }

    let sourceUrl = URL(fileURLWithPath: sourcePath).standardizedFileURL
    let fileManager = FileManager.default
    guard fileManager.fileExists(atPath: sourceUrl.path) else {
      throw AudioConverterError.invalidPath
    }

    let libraryDir = fileManager.urls(for: .libraryDirectory, in: .userDomainMask).first!
    let soundsDir = libraryDir.appendingPathComponent("Sounds", isDirectory: true)
    try fileManager.createDirectory(at: soundsDir, withIntermediateDirectories: true)

    let safeDailyId = dailyId.replacingOccurrences(of: "[^a-zA-Z0-9_-]", with: "", options: .regularExpression)
    let outputUrl = soundsDir.appendingPathComponent("\(safeDailyId).caf")
    if fileManager.fileExists(atPath: outputUrl.path) {
      try fileManager.removeItem(at: outputUrl)
    }

    let asset = AVURLAsset(url: sourceUrl)
    let duration = try await asset.load(.duration)
    let clampedSeconds = min(CMTimeGetSeconds(duration), maxDurationSeconds)
    guard clampedSeconds > 0 else {
      throw AudioConverterError.invalidAsset
    }

    guard let exportSession = AVAssetExportSession(asset: asset, presetName: AVAssetExportPresetPassthrough) else {
      throw AudioConverterError.exportFailed
    }
    exportSession.outputURL = outputUrl
    exportSession.outputFileType = .caf
    exportSession.timeRange = CMTimeRange(
      start: .zero,
      duration: CMTime(seconds: clampedSeconds, preferredTimescale: 600)
    )

    await exportSession.export()
    guard exportSession.status == .completed else {
      throw AudioConverterError.exportFailed
    }
    return outputUrl.path
  }
}
