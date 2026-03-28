import Foundation

public struct RecordingResult {
    public let filePath: String
    public let duration: Double
    public let size: Int64
}

@objc public class MultiScreenRecorder: NSObject {

    private var recording = false
    private var recordingStartTime: Date?

    override public init() {
        super.init()
        registerForDarwinNotifications()
    }

    // MARK: - Echo

    @objc public func echo(_ value: String) -> String {
        print(value)
        return value
    }

    // MARK: - Recording Options

    public func setRecordingOptions(path: String?, audioEnabled: Bool, quality: String) {
        // Options are not shared with the extension without App Groups.
        // The extension uses sensible defaults (medium quality, audio on).
    }

    public func setOutputPath(_ path: String) {
        // Without App Groups the extension cannot read this.
        // Recordings are saved directly to the Photos library.
    }

    // MARK: - Stop Recording

    public func stopRecording() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let name = CFNotificationName(BroadcastConstants.stopRecordingNotification as CFString)
        CFNotificationCenterPostNotification(center, name, nil, nil, true)
    }

    // MARK: - Status

    public func isRecording() -> Bool {
        return recording
    }

    public func getCurrentDuration() -> Double {
        guard recording, let start = recordingStartTime else { return 0 }
        return Date().timeIntervalSince(start)
    }

    // MARK: - Recording Result

    public func getRecordingResult() -> RecordingResult {
        let duration = getCurrentDuration()
        recording = false
        recordingStartTime = nil
        return RecordingResult(
            filePath: "Saved to Photos Library",
            duration: duration,
            size: 0
        )
    }

    // MARK: - Broadcast Extension Bundle ID

    public func getBroadcastExtensionBundleId() -> String {
        return BroadcastConstants.broadcastExtensionBundleId
    }

    // MARK: - Darwin Notification Observers

    private func registerForDarwinNotifications() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()

        // Listen for broadcast started
        CFNotificationCenterAddObserver(
            center, observer,
            { (_, observer, _, _, _) in
                guard let observer = observer else { return }
                let recorder = Unmanaged<MultiScreenRecorder>.fromOpaque(observer).takeUnretainedValue()
                recorder.recording = true
                recorder.recordingStartTime = Date()
            },
            BroadcastConstants.broadcastStartedNotification as CFString,
            nil, .deliverImmediately
        )

        // Listen for broadcast finished
        CFNotificationCenterAddObserver(
            center, observer,
            { (_, observer, _, _, _) in
                guard let observer = observer else { return }
                let recorder = Unmanaged<MultiScreenRecorder>.fromOpaque(observer).takeUnretainedValue()
                recorder.recording = false
            },
            BroadcastConstants.broadcastFinishedNotification as CFString,
            nil, .deliverImmediately
        )
    }

    deinit {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterRemoveObserver(center, observer, nil, nil)
    }
}
