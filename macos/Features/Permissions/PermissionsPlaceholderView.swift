import FlowCore
import FlowUI
import SwiftUI

public struct PermissionsPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Permissions")
                .font(.title3.bold())
            Text("Grant required macOS permissions once, then Flow can dictate and insert text across apps.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Onboarding Status") {
                VStack(alignment: .leading, spacing: 10) {
                    StatusPill(title: onboardingTitle, tone: onboardingTone)
                        .accessibilityValue(onboardingDescription)

                    Text(onboardingDescription)
                        .font(.caption)
                        .foregroundStyle(.secondary)

                    HStack(spacing: 10) {
                        Button("Request Missing") {
                            container.requestMissingPermissions()
                        }
                        .accessibilityLabel("Request all missing permissions")

                        Button("Refresh") {
                            container.refreshPermissionState()
                        }
                        .accessibilityLabel("Refresh permission status")
                        .keyboardShortcut("r", modifiers: [.command])
                    }
                }
            }

            GroupBox("Permission Access") {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(PermissionKind.allCases, id: \.self) { kind in
                        PermissionRow(
                            kind: kind,
                            status: container.permissionStatuses[kind] ?? .notDetermined,
                            requestAction: { container.requestPermission(kind) },
                            openSettingsAction: { container.openPermissionSettings(for: kind) }
                        )
                        if kind != PermissionKind.allCases.last {
                            Divider()
                        }
                    }
                }
            }

            if container.developerModeEnabled {
                GroupBox("Recovery & Errors") {
                    VStack(alignment: .leading, spacing: 10) {
                        if let recoveryMessage = container.permissionRecoveryMessage {
                            Text(recoveryMessage)
                                .font(.caption)
                                .foregroundStyle(.orange)
                                .accessibilityLabel("Permission recovery guidance")
                        }

                        ErrorPipelinePanel(container: container)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .onAppear {
            container.startPermissionOnboarding()
        }
    }

    private var onboardingTitle: String {
        switch container.permissionOnboardingState {
        case .onboarding:
            return "Setup Required"
        case .ready:
            return "Ready"
        case .recoveryRequired:
            return "Recovery Needed"
        }
    }

    private var onboardingTone: StatusPill.Tone {
        switch container.permissionOnboardingState {
        case .onboarding:
            return .active
        case .ready:
            return .success
        case .recoveryRequired:
            return .error
        }
    }

    private var onboardingDescription: String {
        switch container.permissionOnboardingState {
        case .onboarding:
            return
                "Grant microphone, speech recognition, and accessibility for dictation. Input Monitoring is required for Text Expander."
        case .ready:
            return "All required permissions are granted."
        case .recoveryRequired(let kind):
            return
                "\(kind.displayName) permission needs recovery. Open System Settings and grant access."
        }
    }
}

private struct ErrorPipelinePanel: View {
    @ObservedObject var container: AppContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            if let activeError = container.currentErrorEvent {
                Divider()
                Text("Active Error")
                    .font(.headline)
                Text(activeError.message)
                    .font(.subheadline)
                    .foregroundStyle(.red)
                    .accessibilityLabel("Active error message")

                Text("Code: \(activeError.code)")
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)
                    .textSelection(.enabled)
                    .accessibilityLabel("Error code \(activeError.code)")

                if let action = activeError.recommendedAction {
                    Text("Recommended: \(action)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Recommended recovery action")
                }

                HStack(spacing: 10) {
                    if activeError.recoverable {
                        Button("Retry Recovery") {
                            _ = container.retryLastRecoverableError()
                        }
                        .keyboardShortcut("e", modifiers: [.command, .shift])
                        .accessibilityLabel("Retry recommended recovery action")

                        Button("Copy Transcript") {
                            _ = container.copyRecoveryTranscriptToClipboard()
                        }
                        .keyboardShortcut("c", modifiers: [.command, .shift])
                        .accessibilityLabel("Copy transcript using recovery shortcut")

                        Button("Open Settings") {
                            _ = container.openRecoverySettings()
                        }
                        .keyboardShortcut("o", modifiers: [.command, .shift])
                        .accessibilityLabel("Open recovery settings")
                    }

                    Button("Dismiss Error") {
                        container.dismissCurrentError()
                    }
                    .accessibilityLabel("Dismiss current error")
                }
            }

            if !container.errorHistory.isEmpty {
                Divider()
                Text("Recent Errors")
                    .font(.headline)

                let recentErrors = Array(container.errorHistory.suffix(3).reversed())
                ForEach(Array(recentErrors.enumerated()), id: \.offset) { _, event in
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        Text(event.code)
                            .font(.caption2.monospaced())
                            .foregroundStyle(.secondary)
                        Text(event.message)
                            .font(.caption)
                            .lineLimit(2)
                    }
                    .accessibilityLabel("Recent error \(event.code): \(event.message)")
                }
            }
        }
    }
}

private struct PermissionRow: View {
    let kind: PermissionKind
    let status: PermissionAuthorizationStatus
    let requestAction: () -> Void
    let openSettingsAction: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(kind.displayName)
                    .font(.headline)
                Text(statusTitle)
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            switch status {
            case .authorized:
                StatusPill(title: "Granted", tone: .success)
                    .accessibilityLabel("\(kind.displayName) granted")
            case .notDetermined:
                Button("Allow") {
                    requestAction()
                }
                .accessibilityLabel("Allow \(kind.displayName) permission")
            case .denied, .restricted:
                Button("Open Settings") {
                    openSettingsAction()
                }
                .accessibilityLabel("Open System Settings for \(kind.displayName)")
            }
        }
        .padding(.vertical, 4)
    }

    private var statusTitle: String {
        switch status {
        case .notDetermined:
            return "Not requested yet"
        case .authorized:
            return "Granted"
        case .denied:
            return "Denied"
        case .restricted:
            return "Restricted by system policy"
        }
    }
}
