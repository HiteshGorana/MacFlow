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

            Button(container.isListening ? "Stop Dictation" : "Start Dictation") {
                if container.isListening {
                    container.stopDictation()
                } else {
                    container.startDictation()
                }
            }
            .keyboardShortcut(.space, modifiers: [.command, .shift])
            .disabled(!container.isListening && !container.missingPermissions.isEmpty)

            if !container.missingPermissions.isEmpty {
                Text("Permissions required: \(container.missingPermissions.map(\.displayName).joined(separator: ", "))")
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
