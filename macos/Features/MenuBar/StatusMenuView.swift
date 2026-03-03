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

            if let lastError = container.lastError {
                Text(lastError)
                    .font(.caption2)
                    .foregroundStyle(.red)
            }

            SettingsLink {
                Label("Open Settings", systemImage: "gearshape")
            }

            Divider()

            Button("Quit Flow") {
                NSApp.terminate(nil)
            }
        }
    }
}
