import Foundation
import Capacitor
import ReplayKit

@objc(MultiScreenRecorderPlugin)
public class MultiScreenRecorderPlugin: CAPPlugin, CAPBridgedPlugin {
    public let identifier = "MultiScreenRecorderPlugin"
    public let jsName = "MultiScreenRecorder"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "echo", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "startRecording", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "stopRecording", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getStatus", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setOutputPath", returnType: CAPPluginReturnPromise)
    ]
    private let implementation = MultiScreenRecorder()

    @objc func echo(_ call: CAPPluginCall) {
        let value = call.getString("value") ?? ""
        call.resolve([
            "value": implementation.echo(value)
        ])
    }

    @objc func startRecording(_ call: CAPPluginCall) {
        let path = call.getString("path")
        let audioEnabled = call.getBool("audioEnabled") ?? true
        let quality = call.getString("quality") ?? "medium"

        implementation.setRecordingOptions(path: path, audioEnabled: audioEnabled, quality: quality)

        DispatchQueue.main.async {
            self.showBroadcastPicker()
        }

        call.resolve()
    }

    @objc func stopRecording(_ call: CAPPluginCall) {
        implementation.stopRecording()

        let result = implementation.getRecordingResult()
        call.resolve([
            "filePath": result.filePath,
            "duration": result.duration,
            "size": result.size
        ])
    }

    @objc func getStatus(_ call: CAPPluginCall) {
        let isRecording = implementation.isRecording()
        call.resolve([
            "isRecording": isRecording,
            "duration": implementation.getCurrentDuration()
        ])
    }

    @objc func setOutputPath(_ call: CAPPluginCall) {
        guard let path = call.getString("path"), !path.isEmpty else {
            call.reject("path is required")
            return
        }
        implementation.setOutputPath(path)
        call.resolve()
    }

    private func showBroadcastPicker() {
        let picker = RPSystemBroadcastPickerView(frame: CGRect(x: 0, y: 0, width: 1, height: 1))
        picker.showsMicrophoneButton = false
        picker.preferredExtension = implementation.getBroadcastExtensionBundleId()

        if let window = self.bridge?.webView?.window {
            window.addSubview(picker)
            // Find the button inside the picker and trigger a tap
            for subview in picker.subviews {
                if let button = subview as? UIButton {
                    button.sendActions(for: .touchUpInside)
                    break
                }
            }
            // Remove the hidden picker after a short delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                picker.removeFromSuperview()
            }
        }
    }
}
