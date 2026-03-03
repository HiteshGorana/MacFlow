import FlowCore
import SwiftUI
import FlowUI

public struct DictationPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Dictation")
                .font(.title3.bold())

            StatusPill(title: statusTitle, tone: statusTone)
                .accessibilityValue(statusDescription)

            Text(statusDescription)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button(container.isListening ? "Stop Dictation" : "Start Dictation") {
                    if container.isListening {
                        container.stopDictation()
                    } else {
                        container.startDictation(triggerSource: .ui)
                    }
                }
                .keyboardShortcut(.space, modifiers: [.command, .shift])
                .accessibilityLabel(container.isListening ? "Stop dictation session" : "Start dictation session")
                .help("Command+Shift+Space")

                Button("Simulate Interruption") {
                    container.handleInterruption()
                }
                .accessibilityLabel("Simulate dictation interruption")

                if container.lastError != nil {
                    Button("Clear Error") {
                        container.clearError()
                    }
                    .accessibilityLabel("Clear last error")
                }
            }

            if let sessionId = container.activeSessionId {
                Text("Active Session: \(sessionId.uuidString)")
                    .font(.caption2)
                    .textSelection(.enabled)
            }

            if !container.lastTranscript.isEmpty {
                Text(container.lastTranscript)
                    .font(.caption)
                    .lineLimit(3)
                    .textSelection(.enabled)
                    .accessibilityLabel("Last transcript")
            }

            if let lastError = container.lastError {
                Text(lastError)
                    .font(.caption)
                    .foregroundStyle(.red)
                    .accessibilityLabel("Last error")
            }

            Spacer()
        }
        .padding()
    }

    private var statusTitle: String {
        switch container.sessionState {
        case .idle:
            return "Idle"
        case .listening:
            return "Listening"
        case .completed:
            return "Last Session Succeeded"
        case .failed:
            return "Attention Required"
        }
    }

    private var statusTone: StatusPill.Tone {
        switch container.sessionState {
        case .idle:
            return .neutral
        case .listening:
            return .active
        case .completed:
            return .success
        case .failed:
            return .error
        }
    }

    private var statusDescription: String {
        switch container.sessionState {
        case .idle:
            return "No active dictation session."
        case .listening(let sessionId):
            return "Dictation is active for session \(sessionId.uuidString)."
        case .completed(let sessionId):
            return "Session \(sessionId.uuidString) ended successfully."
        case .failed:
            return container.lastError ?? "Session failed. Retry dictation."
        }
    }
}
