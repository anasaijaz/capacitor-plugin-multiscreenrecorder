import Foundation

public struct BroadcastConstants {
    // MARK: - Broadcast Extension Bundle ID
    // Consumers MUST override this to match their extension target
    public static var broadcastExtensionBundleId = "com.example.plugin.BroadcastUpload"

    // MARK: - Darwin Notification Names
    public static let stopRecordingNotification = "com.webease.multiscreenrecorder.stopRecording"
    public static let broadcastStartedNotification = "com.webease.multiscreenrecorder.broadcastStarted"
    public static let broadcastFinishedNotification = "com.webease.multiscreenrecorder.broadcastFinished"
}
