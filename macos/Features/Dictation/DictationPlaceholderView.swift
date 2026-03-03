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

            Toggle(
                "Enable Hold-to-Talk",
                isOn: Binding(
                    get: { container.holdToTalkEnabled },
                    set: { container.setHoldToTalkEnabled($0) }
                )
            )
            .accessibilityLabel("Enable hold to talk dictation")

            StatusPill(title: statusTitle, tone: statusTone)
                .accessibilityValue(statusDescription)

            Text(statusDescription)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                HoldToTalkButton(
                    isEnabled: container.holdToTalkEnabled && container.missingPermissions.isEmpty,
                    isActive: container.isHoldToTalkActive,
                    onPress: { container.beginHoldToTalk(triggerSource: .ui) },
                    onRelease: { container.endHoldToTalk(reason: .userRelease) }
                )
                .frame(maxWidth: 220)

                Button(container.isHoldToTalkActive ? "Release Trigger" : "Press Trigger") {
                    if container.isHoldToTalkActive {
                        container.endHoldToTalk(reason: .userRelease)
                    } else {
                        container.beginHoldToTalk(triggerSource: .hotkey)
                    }
                }
                .keyboardShortcut(.space, modifiers: [.command, .shift])
                .accessibilityLabel("Keyboard hold-to-talk trigger")
                .help("Command+Shift+Space to start and release trigger in bootstrap mode.")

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

            if let holdDuration = container.lastHoldToTalkDurationMs {
                Text("Last hold duration: \(holdDuration) ms")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Last hold duration \(holdDuration) milliseconds")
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
            if !container.holdToTalkEnabled {
                return "Hold-to-talk is disabled. Enable it to start press-and-hold dictation."
            }
            return "No active dictation session. Press and hold the trigger to dictate."
        case .listening(let sessionId):
            if container.isHoldToTalkActive {
                return "Hold trigger active for session \(sessionId.uuidString). Release to stop."
            }
            return "Dictation is active for session \(sessionId.uuidString)."
        case .completed(let sessionId):
            return "Session \(sessionId.uuidString) ended successfully."
        case .failed:
            return container.lastError ?? "Session failed. Retry dictation."
        }
    }
}
