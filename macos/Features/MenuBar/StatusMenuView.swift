import AppKit
import FlowCore
import FlowUI
import SwiftUI

public struct StatusMenuView: View {
    @EnvironmentObject private var container: AppContainer
    @Environment(\.openWindow) private var openWindow

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            StatusPill(
                title: container.isListening ? "Listening" : "Idle",
                tone: container.lastError == nil
                    ? (container.isListening ? .active : .neutral) : .error
            )

            if container.handsFreeModeEnabled {
                Button(container.isListening ? "Stop Hands-Free" : "Start Hands-Free") {
                    container.toggleHandsFreeDictation(triggerSource: .ui)
                }
                .buttonStyle(.borderedProminent)
                .disabled(!container.missingPermissions.isEmpty)
                .accessibilityLabel("Toggle hands free dictation")

                Button(container.isListening ? "Stop Trigger" : "Start Trigger") {
                    container.toggleHandsFreeDictation(triggerSource: .hotkey)
                }
                .keyboardShortcut(.space, modifiers: [.command, .shift])
                .disabled(!container.missingPermissions.isEmpty)
                .font(.caption)
                .accessibilityLabel("Keyboard hands free trigger")
            } else {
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
            }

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

            Button("Open Quick Entry Panel") {
                container.openQuickEntryPanel()
                openWindow(id: "quick-entry-panel")
            }
            .keyboardShortcut("k", modifiers: [.command, .shift])
            .disabled(!container.quickEntryPanelEnabled)
            .accessibilityLabel("Open quick entry panel")

            if !container.quickEntryLastCommittedText.isEmpty {
                Text("Last Quick Entry insert: \(container.quickEntryLastCommittedText)")
                    .font(.caption2)
                    .lineLimit(1)
                    .foregroundStyle(.secondary)
                    .accessibilityLabel("Last quick entry insert")
            }

            if container.partialTranscriptionEnabled && container.isListening {
                if !container.partialTranscript.isEmpty {
                    Text(
                        highlightedTranscript(
                            text: container.partialTranscript,
                            spans: container.partialTranscriptConfidenceSpans
                        )
                    )
                    .font(.caption2)
                    .lineLimit(2)
                    .accessibilityLabel("Live partial transcript")
                } else {
                    Text("Listening for partial transcript...")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Listening for partial transcript")
                }
            }

            if container.confidenceHighlightingEnabled {
                Text(confidenceStatusText)
                    .font(.caption2)
                    .foregroundStyle(confidenceStatusColor)
                    .accessibilityLabel("Confidence highlighting status")
            }

            if container.handsFreeModeEnabled || container.handsFreeModeState != .disabled {
                Text(handsFreeStatusText)
                    .font(.caption2)
                    .foregroundStyle(handsFreeStatusColor)
                    .accessibilityLabel("Hands free mode status")
            }

            if container.adaptiveTriggerCoachingEnabled {
                Text(adaptiveCoachingStatusText)
                    .font(.caption2)
                    .foregroundStyle(adaptiveCoachingStatusColor)
                    .accessibilityLabel("Adaptive trigger coaching status")

                if let coachingTip = container.adaptiveTriggerCoachingTip {
                    Text("Tip: \(coachingTip.title)")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                        .accessibilityLabel("Adaptive trigger coaching tip title")

                    Text(coachingTip.recommendedAction)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Adaptive trigger coaching tip action")

                    Button("Dismiss Coaching Tip") {
                        container.dismissAdaptiveTriggerCoachingTip()
                    }
                    .font(.caption)
                    .accessibilityLabel("Dismiss adaptive trigger coaching tip")
                }
            }

            Text(finalCommitStatusText)
                .font(.caption2)
                .foregroundStyle(finalCommitColor)
                .accessibilityLabel("Final transcript commit status")

            if !container.lastTranscript.isEmpty {
                Text(
                    highlightedTranscript(
                        text: container.lastTranscript,
                        spans: container.lastTranscriptConfidenceSpans
                    )
                )
                    .font(.caption)
                    .lineLimit(2)
            } else {
                Text("No transcript yet.")
                .font(.caption)
                    .foregroundStyle(.secondary)
            }

            if !container.recentTranscriptSnippets.isEmpty {
                Text("Recent snippets:")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)

                ForEach(container.recentTranscriptSnippets) { snippet in
                    HStack(spacing: 8) {
                        Text(snippet.text)
                            .font(.caption2)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .accessibilityLabel("Recent transcript snippet")

                        Button("Copy") {
                            _ = container.copyRecentSnippetToClipboard(snippetId: snippet.id)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.mini)
                        .accessibilityLabel("Copy recent transcript snippet")
                    }
                }

                if let snippetMessage = container.recentSnippetActionMessage, !snippetMessage.isEmpty {
                    Text(snippetMessage)
                        .font(.caption2)
                        .foregroundStyle(snippetActionColor)
                        .accessibilityLabel("Recent snippet action status")
                }
            } else {
                Text("No recent snippets yet.")
                    .font(.caption2)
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

    private var finalCommitStatusText: String {
        if let message = container.finalTranscriptCommitMessage, !message.isEmpty {
            return message
        }

        switch container.finalTranscriptCommitState {
        case .idle:
            return container.finalTranscriptCommitEnabled
                ? "Final commit ready."
                : "Final commit disabled."
        case .pending:
            return "Finalizing transcript..."
        case .committed:
            return "Final transcript committed."
        case .failed:
            return "Final transcript commit failed."
        }
    }

    private var finalCommitColor: Color {
        switch container.finalTranscriptCommitState {
        case .idle:
            return .secondary
        case .pending:
            return .blue
        case .committed:
            return .green
        case .failed:
            return .red
        }
    }

    private var snippetActionColor: Color {
        switch container.recentSnippetActionState {
        case .idle:
            return .secondary
        case .active:
            return .blue
        case .success:
            return .green
        case .failed:
            return .red
        }
    }

    private var confidenceStatusText: String {
        if let message = container.confidenceHighlightingMessage, !message.isEmpty {
            return message
        }

        switch container.confidenceHighlightingState {
        case .disabled:
            return "Confidence hints disabled."
        case .idle:
            return "Confidence hints ready."
        case .active:
            return "Confidence hints active."
        case .success:
            return "Confidence hints applied."
        case .failed:
            return "Confidence hints unavailable."
        }
    }

    private var confidenceStatusColor: Color {
        switch container.confidenceHighlightingState {
        case .disabled, .idle:
            return .secondary
        case .active:
            return .blue
        case .success:
            return .green
        case .failed:
            return .red
        }
    }

    private var handsFreeStatusText: String {
        if let message = container.handsFreeModeMessage, !message.isEmpty {
            return message
        }
        switch container.handsFreeModeState {
        case .disabled:
            return "Hands-free mode disabled."
        case .ready:
            return "Hands-free mode ready."
        case .listening:
            return "Hands-free dictation active."
        case .success:
            return "Hands-free session completed."
        case .failed:
            return "Hands-free session failed."
        }
    }

    private var handsFreeStatusColor: Color {
        switch container.handsFreeModeState {
        case .disabled, .ready:
            return .secondary
        case .listening:
            return .blue
        case .success:
            return .green
        case .failed:
            return .red
        }
    }

    private var adaptiveCoachingStatusText: String {
        if let message = container.adaptiveTriggerCoachingMessage, !message.isEmpty {
            return message
        }
        switch container.adaptiveTriggerCoachingState {
        case .disabled:
            return "Adaptive trigger coaching disabled."
        case .monitoring:
            return "Adaptive trigger coaching monitoring."
        case .tipAvailable:
            return "Adaptive trigger coaching tip available."
        case .resolved:
            return "Adaptive trigger coaching resolved."
        case .failed:
            return "Adaptive trigger coaching unavailable."
        }
    }

    private var adaptiveCoachingStatusColor: Color {
        switch container.adaptiveTriggerCoachingState {
        case .disabled:
            return .secondary
        case .monitoring, .tipAvailable:
            return .blue
        case .resolved:
            return .green
        case .failed:
            return .red
        }
    }

    private func highlightedTranscript(
        text: String,
        spans: [TranscriptConfidenceSpan]
    ) -> AttributedString {
        var attributed = AttributedString(text)
        guard container.confidenceHighlightingEnabled else { return attributed }

        for span in spans {
            let range = NSRange(location: span.location, length: span.length)
            guard let stringRange = Range(range, in: text) else { continue }
            guard
                let lowerBound = AttributedString.Index(stringRange.lowerBound, within: attributed),
                let upperBound = AttributedString.Index(stringRange.upperBound, within: attributed)
            else {
                continue
            }
            let attributedRange = lowerBound..<upperBound
            attributed[attributedRange].backgroundColor = .yellow.opacity(0.35)
            attributed[attributedRange].foregroundColor = .orange
            attributed[attributedRange].underlineStyle = .single
        }
        return attributed
    }
}
