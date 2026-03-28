//
//  SampleHandler.swift
//  screenrecorder
//
//  Created by Anaz Aijaz on 28/03/26.
//

import ReplayKit
import AVFoundation
import Photos

private let stopNotificationName = "com.webease.multiscreenrecorder.stopRecording"
private let startedNotificationName = "com.webease.multiscreenrecorder.broadcastStarted"
private let finishedNotificationName = "com.webease.multiscreenrecorder.broadcastFinished"

class SampleHandler: RPBroadcastSampleHandler {

    private var assetWriter: AVAssetWriter?
    private var videoInput: AVAssetWriterInput?
    private var audioInput: AVAssetWriterInput?
    private var sessionStarted = false
    private var startTime: CMTime?
    private var lastSampleTime: CMTime?
    private var outputURL: URL?

    // MARK: - Broadcast Lifecycle

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        let url = makeTempOutputURL()
        outputURL = url

        guard setupAssetWriter(outputURL: url) else {
            finishBroadcastWithError(makeError("Failed to configure video writer"))
            return
        }

        registerForStopNotification()
        postDarwinNotification(startedNotificationName)
    }

    override func broadcastPaused() {}

    override func broadcastResumed() {}

    override func broadcastFinished() {
        finishWriting()
    }

    // MARK: - Sample Buffer Processing

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard let writer = assetWriter, writer.status == .writing else { return }

        let timestamp = CMSampleBufferGetPresentationTimeStamp(sampleBuffer)

        if !sessionStarted {
            writer.startSession(atSourceTime: timestamp)
            sessionStarted = true
            startTime = timestamp
        }

        switch sampleBufferType {
        case .video:
            if let input = videoInput, input.isReadyForMoreMediaData {
                input.append(sampleBuffer)
                lastSampleTime = timestamp
            }
        case .audioApp:
            if let input = audioInput, input.isReadyForMoreMediaData {
                input.append(sampleBuffer)
            }
        case .audioMic:
            break
        @unknown default:
            break
        }
    }

    // MARK: - AVAssetWriter Setup

    private func setupAssetWriter(outputURL: URL) -> Bool {
        try? FileManager.default.removeItem(at: outputURL)

        guard let writer = try? AVAssetWriter(outputURL: outputURL, fileType: .mp4) else {
            return false
        }

        // Video input — medium quality defaults
        let videoSettings: [String: Any] = [
            AVVideoCodecKey: AVVideoCodecType.h264,
            AVVideoWidthKey: 1080,
            AVVideoHeightKey: 1920,
            AVVideoCompressionPropertiesKey: [
                AVVideoAverageBitRateKey: 5_000_000,
                AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel
            ]
        ]
        let vInput = AVAssetWriterInput(mediaType: .video, outputSettings: videoSettings)
        vInput.expectsMediaDataInRealTime = true
        guard writer.canAdd(vInput) else { return false }
        writer.add(vInput)
        videoInput = vInput

        // Audio input
        let audioSettings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVNumberOfChannelsKey: 2,
            AVSampleRateKey: 44100.0,
            AVEncoderBitRateKey: 128_000
        ]
        let aInput = AVAssetWriterInput(mediaType: .audio, outputSettings: audioSettings)
        aInput.expectsMediaDataInRealTime = true
        if writer.canAdd(aInput) {
            writer.add(aInput)
            audioInput = aInput
        }

        writer.startWriting()
        assetWriter = writer
        return true
    }

    // MARK: - Finish Writing & Save to Gallery

    private func finishWriting() {
        guard let writer = assetWriter, writer.status == .writing else {
            cleanup()
            postDarwinNotification(finishedNotificationName)
            return
        }

        videoInput?.markAsFinished()
        audioInput?.markAsFinished()

        let semaphore = DispatchSemaphore(value: 0)
        writer.finishWriting {
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 5.0)

        saveToPhotoLibrary()
    }

    private func saveToPhotoLibrary() {
        guard let url = outputURL, FileManager.default.fileExists(atPath: url.path) else {
            cleanup()
            postDarwinNotification(finishedNotificationName)
            return
        }

        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.creationRequestForAssetFromVideo(atFileURL: url)
        }) { [weak self] success, error in
            if success {
                // Clean up temp file after saving to gallery
                try? FileManager.default.removeItem(at: url)
            }
            self?.cleanup()
            self?.postDarwinNotification(finishedNotificationName)
        }
    }

    private func cleanup() {
        assetWriter = nil
        videoInput = nil
        audioInput = nil
        startTime = nil
        lastSampleTime = nil
        sessionStarted = false
        outputURL = nil
    }

    // MARK: - Temp Output URL

    private func makeTempOutputURL() -> URL {
        let tempDir = FileManager.default.temporaryDirectory
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd_HHmmss"
        let fileName = "Recording-\(formatter.string(from: Date())).mp4"
        return tempDir.appendingPathComponent(fileName)
    }

    // MARK: - Darwin Notifications

    private func registerForStopNotification() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterAddObserver(
            center, observer,
            { (_, observer, _, _, _) in
                guard let observer = observer else { return }
                let handler = Unmanaged<SampleHandler>.fromOpaque(observer).takeUnretainedValue()
                handler.handleStopNotification()
            },
            stopNotificationName as CFString,
            nil, .deliverImmediately
        )
    }

    private func handleStopNotification() {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let observer = Unmanaged.passUnretained(self).toOpaque()
        CFNotificationCenterRemoveObserver(center, observer, nil, nil)

        let error = NSError(
            domain: RPRecordingErrorDomain,
            code: RPRecordingErrorCode.userDeclined.rawValue,
            userInfo: [NSLocalizedDescriptionKey: "Recording stopped by user"]
        )
        finishBroadcastWithError(error)
    }

    private func postDarwinNotification(_ name: String) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterPostNotification(center, CFNotificationName(name as CFString), nil, nil, true)
    }

    // MARK: - Helpers

    private func makeError(_ message: String) -> NSError {
        return NSError(
            domain: "com.webease.multiscreenrecorder",
            code: -1,
            userInfo: [NSLocalizedDescriptionKey: message]
        )
    }
}
