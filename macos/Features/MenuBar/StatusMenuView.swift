import AppKit
import FlowCore
import FlowUI
import SwiftUI

public struct StatusMenuView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            StatusPill(
                title: container.isListening ? "Listening" : "Idle",
                tone: container.lastError == nil
                    ? (container.isListening ? .active : .neutral) : .error
            )

            HoldToTalkButton(
                idleTitle: "Hold to Talk",
                activeTitle: "Release to Stop",
                isEnabled: container.holdToTalkEnabled && container.missingPermissions.isEmpty,
                isActive: container.isHoldToTalkActive,
                onPress: { container.beginHoldToTalk(triggerSource: .ui) },
                onRelease: { container.endHoldToTalk(reason: .userRelease) }
            )

            Button(container.isHoldToTalkActive ? "Release Trigger" : "Press Trigger") {
                if container.isHoldToTalkActive {
                    container.endHoldToTalk(reason: .userRelease)
                } else {
                    container.beginHoldToTalk(triggerSource: .hotkey)
                }
            }
            .keyboardShortcut(.space, modifiers: [.command, .shift])
            .disabled(!container.holdToTalkEnabled || !container.missingPermissions.isEmpty)
            .font(.caption)

            if !container.missingPermissions.isEmpty {
                Text(
                    "Permissions required: \(container.missingPermissions.map(\.displayName).joined(separator: ", "))"
                )
                .font(.caption2)
                .foregroundStyle(.orange)

                if let blocked = container.missingPermissions.first {
                    Button("Open \(blocked.displayName) Settings") {
                        container.openPermissionSettings(for: blocked)
                    }
                    .font(.caption)
                }
            }

            Button("Insert Sample Text") {
                container.handleFinalTranscript("Flow bootstrap transcript sample.")
            }

            if container.partialTranscriptionEnabled && container.isListening {
                if !container.partialTranscript.isEmpty {
                    Text(container.partialTranscript)
                        .font(.caption2)
                        .lineLimit(2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Live partial transcript")
                } else {
                    Text("Listening for partial transcript...")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Listening for partial transcript")
                }
            }

            if !container.lastTranscript.isEmpty {
                Text(container.lastTranscript)
                    .font(.caption)
                    .lineLimit(2)
            } else {
                Text("No transcript yet.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if let activeError = container.currentErrorEvent {
                Text(activeError.message)
                    .font(.caption2)
                    .foregroundStyle(.red)

                Text(activeError.code)
                    .font(.caption2.monospaced())
                    .foregroundStyle(.secondary)

                if activeError.recoverable {
                    Button("Retry Recovery") {
                        _ = container.retryLastRecoverableError()
                    }
                    .font(.caption)
                }
            }

            SettingsLink {
                Label("Open Settings", systemImage: "gearshape")
            }

            Divider()

            Button("Quit Flow") {
                NSApp.terminate(nil)
            }
        }
        .onAppear {
            container.refreshPermissionState()
        }
    }
}
