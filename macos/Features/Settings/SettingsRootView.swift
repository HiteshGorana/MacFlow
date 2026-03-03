import FlowCore
import FlowUI
import SwiftUI

public struct SettingsRootView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        TabView {
            DictationPlaceholderView()
                .tabItem { Label("Dictation", systemImage: "mic") }

            RecognitionPreferenceView()
                .tabItem { Label("Recognition", systemImage: "cpu") }

            PermissionsPlaceholderView()
                .tabItem { Label("Permissions", systemImage: "hand.raised") }

            InsertionPlaceholderView()
                .tabItem { Label("Insertion", systemImage: "text.cursor") }

            DiagnosticsPlaceholderView()
                .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
        }
    }
}

private struct RecognitionPreferenceView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Recognition")
                .font(.title3.bold())

            Toggle(
                "Prefer On-Device Recognition",
                isOn: Binding(
                    get: { container.preferOnDeviceRecognition },
                    set: { container.setPreferOnDeviceRecognition($0) }
                )
            )
            .accessibilityLabel("Prefer on-device recognition")

            StatusPill(title: preferenceTitle, tone: preferenceTone)
                .accessibilityValue(preferenceMessage)

            Text(preferenceMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel("On-device recognition status")

            Button("Refresh Recognition Capability") {
                container.refreshOnDeviceRecognitionStatus()
            }
            .accessibilityLabel("Refresh on-device recognition capability")

            Spacer()
        }
        .padding()
    }

    private var preferenceTitle: String {
        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return "On-Device Active"
        case .preferredFallback:
            return "Fallback Active"
        case .disabled:
            return "On-Device Disabled"
        }
    }

    private var preferenceTone: StatusPill.Tone {
        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return .success
        case .preferredFallback:
            return .error
        case .disabled:
            return .neutral
        }
    }

    private var preferenceMessage: String {
        if let message = container.onDeviceRecognitionMessage, !message.isEmpty {
            return message
        }

        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return "On-device recognition is active."
        case .preferredFallback:
            return "On-device recognition is unavailable. Fallback recognition is active."
        case .disabled:
            return "On-device recognition preference is disabled."
        }
    }
}

private struct DiagnosticsPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Diagnostics")
                .font(.title3.bold())
            Text("Local diagnostics are enabled in bootstrap mode.")
                .foregroundStyle(.secondary)

            if let activeError = container.currentErrorEvent {
                Text("Active Error: \(activeError.code)")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityLabel("Active diagnostic error code \(activeError.code)")
            } else {
                Text("Active Error: none")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Text("Recent error count: \(container.errorHistory.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}
