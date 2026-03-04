import AVFoundation
import AppKit
import ApplicationServices
import Foundation
import Speech

public final class NativePermissionService: PermissionService {
    private final class AuthorizationBox: @unchecked Sendable {
        var value: PermissionAuthorizationStatus = .notDetermined
    }

    public init() {}

    public func status(for kind: PermissionKind) -> PermissionAuthorizationStatus {
        switch kind {
        case .microphone:
            return mapCaptureStatus(AVCaptureDevice.authorizationStatus(for: .audio))
        case .speechRecognition:
            return mapSpeechStatus(SFSpeechRecognizer.authorizationStatus())
        case .accessibility:
            return AXIsProcessTrusted() ? .authorized : .denied
        case .inputMonitoring:
            return CGPreflightListenEventAccess() ? .authorized : .denied
        }
    }

    @discardableResult
    public func requestPermission(_ kind: PermissionKind) -> PermissionAuthorizationStatus {
        switch kind {
        case .microphone:
            return requestMicrophonePermission()
        case .speechRecognition:
            return requestSpeechPermission()
        case .accessibility:
            return requestAccessibilityPermission()
        case .inputMonitoring:
            return requestInputMonitoringPermission()
        }
    }

    public func missingPermissions() -> [PermissionKind] {
        PermissionKind.allCases.filter { status(for: $0) != .authorized }
    }

    public func openSystemSettings(for kind: PermissionKind) -> Bool {
        let paneAnchors: [String]
        switch kind {
        case .microphone:
            paneAnchors = [
                "x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone",
                "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Microphone",
            ]
        case .speechRecognition:
            paneAnchors = [
                "x-apple.systempreferences:com.apple.preference.security?Privacy_SpeechRecognition",
                "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_SpeechRecognition",
            ]
        case .accessibility:
            paneAnchors = [
                "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility",
                "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_Accessibility",
            ]
        case .inputMonitoring:
            paneAnchors = [
                "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent",
                "x-apple.systempreferences:com.apple.settings.PrivacySecurity.extension?Privacy_ListenEvent",
            ]
        }

        for anchor in paneAnchors {
            if let url = URL(string: anchor), NSWorkspace.shared.open(url) {
                return true
            }
        }

        if let privacyURL = URL(string: "x-apple.systempreferences:com.apple.preference.security"),
            NSWorkspace.shared.open(privacyURL)
        {
            return true
        }

        return NSWorkspace.shared.open(
            URL(fileURLWithPath: "/System/Applications/System Settings.app"))
    }

    private func requestMicrophonePermission() -> PermissionAuthorizationStatus {
        let existing = status(for: .microphone)
        guard existing == .notDetermined else { return existing }
        guard hasUsageDescription(key: "NSMicrophoneUsageDescription") else {
            _ = openSystemSettings(for: .microphone)
            return status(for: .microphone)
        }

        let semaphore = DispatchSemaphore(value: 0)
        let box = AuthorizationBox()
        AVCaptureDevice.requestAccess(for: .audio) { granted in
            box.value = granted ? .authorized : .denied
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 60)
        return box.value
    }

    private func requestSpeechPermission() -> PermissionAuthorizationStatus {
        let existing = status(for: .speechRecognition)
        guard existing == .notDetermined else { return existing }
        guard hasUsageDescription(key: "NSSpeechRecognitionUsageDescription") else {
            _ = openSystemSettings(for: .speechRecognition)
            return status(for: .speechRecognition)
        }

        let semaphore = DispatchSemaphore(value: 0)
        let box = AuthorizationBox()
        SFSpeechRecognizer.requestAuthorization { authStatus in
            box.value = self.mapSpeechStatus(authStatus)
            semaphore.signal()
        }
        _ = semaphore.wait(timeout: .now() + 60)
        return box.value
    }

    private func requestAccessibilityPermission() -> PermissionAuthorizationStatus {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        let trusted = AXIsProcessTrustedWithOptions(options)
        return trusted ? .authorized : .denied
    }

    private func requestInputMonitoringPermission() -> PermissionAuthorizationStatus {
        if CGPreflightListenEventAccess() {
            return .authorized
        }
        return CGRequestListenEventAccess() ? .authorized : .denied
    }

    private func hasUsageDescription(key: String) -> Bool {
        guard let value = Bundle.main.object(forInfoDictionaryKey: key) as? String else {
            return false
        }
        return !value.isEmpty
    }

    private func mapCaptureStatus(_ status: AVAuthorizationStatus) -> PermissionAuthorizationStatus
    {
        switch status {
        case .notDetermined:
            return .notDetermined
        case .restricted:
            return .restricted
        case .denied:
            return .denied
        case .authorized:
            return .authorized
        @unknown default:
            return .restricted
        }
    }

    private func mapSpeechStatus(_ status: SFSpeechRecognizerAuthorizationStatus)
        -> PermissionAuthorizationStatus
    {
        switch status {
        case .notDetermined:
            return .notDetermined
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        case .authorized:
            return .authorized
        @unknown default:
            return .restricted
        }
    }
}
