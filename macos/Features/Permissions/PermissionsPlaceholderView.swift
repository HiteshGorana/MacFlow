import FlowCore
import FlowUI
import SwiftUI

public struct PermissionsPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Permissions")
                .font(.title3.bold())
            StatusPill(title: onboardingTitle, tone: onboardingTone)
                .accessibilityValue(onboardingDescription)

            Text(onboardingDescription)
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

            ForEach(PermissionKind.allCases, id: \.self) { kind in
                PermissionRow(
                    kind: kind,
                    status: container.permissionStatuses[kind] ?? .notDetermined,
                    requestAction: { container.requestPermission(kind) },
                    openSettingsAction: { container.openPermissionSettings(for: kind) }
                )
            }

            if let recoveryMessage = container.permissionRecoveryMessage {
                Text(recoveryMessage)
                    .font(.caption)
                    .foregroundStyle(.orange)
                    .accessibilityLabel("Permission recovery guidance")
            }

            if let lastError = container.lastError {
                Text(lastError)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityLabel("Permission error")
            }

            Spacer()
        }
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
            return "Grant microphone, speech recognition, and accessibility access to use dictation."
        case .ready:
            return "All required permissions are granted."
        case .recoveryRequired(let kind):
            return "\(kind.displayName) permission needs recovery. Open System Settings and grant access."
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
