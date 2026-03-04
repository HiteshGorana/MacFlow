import FlowCore
import FlowUI
import Foundation
import SwiftUI

public struct QuickEntryPanelView: View {
    @EnvironmentObject private var container: AppContainer
    @Environment(\.dismiss) private var dismiss
    @FocusState private var editorFocused: Bool

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Entry")
                .font(.title3.bold())

            StatusPill(title: panelStatusTitle, tone: panelStatusTone)
                .accessibilityValue(panelStatusMessage)

            Text(panelStatusMessage)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Quick entry panel status")

            TextEditor(
                text: Binding(
                    get: { container.quickEntryDraftText },
                    set: { container.setQuickEntryDraftText($0) }
                )
            )
            .font(.body)
            .frame(minHeight: 150)
            .padding(8)
            .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(.gray.opacity(0.2), lineWidth: 1)
            )
            .focused($editorFocused)
            .accessibilityLabel("Quick entry draft text")

            Text("Draft length: \(container.quickEntryDraftText.count) characters")
                .font(.caption2)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Quick entry draft length \(container.quickEntryDraftText.count) characters")

            if container.quickEntryPanelState == .dictating {
                Text(container.partialTranscript.isEmpty ? "Listening..." : "Live partial: \(container.partialTranscript)")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .accessibilityLabel("Live dictation preview")
            }

            HStack(spacing: 10) {
                Button(dictationButtonTitle) {
                    if container.quickEntryPanelState == .dictating {
                        container.stopQuickEntryDictation()
                    } else {
                        container.startQuickEntryDictation()
                    }
                }
                .keyboardShortcut("d", modifiers: [.command])
                .accessibilityLabel("Toggle quick entry dictation")

                Button("Insert") {
                    let inserted = container.insertQuickEntryDraft()
                    if inserted {
                        dismiss()
                    }
                }
                .keyboardShortcut(.return, modifiers: [.command])
                .disabled(container.quickEntryDraftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Insert quick entry text")

                Button("Clear") {
                    container.clearQuickEntryDraft()
                }
                .accessibilityLabel("Clear quick entry draft")

                Button("Close") {
                    container.closeQuickEntryPanel()
                    dismiss()
                }
                .keyboardShortcut(.escape, modifiers: [])
                .accessibilityLabel("Close quick entry panel")
            }

            Spacer(minLength: 0)
        }
        .padding()
        .onAppear {
            container.openQuickEntryPanel()
            editorFocused = true
        }
        .onDisappear {
            if container.quickEntryPanelState != .hidden {
                container.closeQuickEntryPanel()
            }
        }
    }

    private var dictationButtonTitle: String {
        container.quickEntryPanelState == .dictating ? "Stop Dictation" : "Start Dictation"
    }

    private var panelStatusTitle: String {
        switch container.quickEntryPanelState {
        case .hidden:
            return "Hidden"
        case .ready:
            return "Ready"
        case .dictating:
            return "Listening"
        case .reviewing:
            return "Reviewing"
        case .inserting:
            return "Inserting"
        case .success:
            return "Success"
        case .error:
            return "Error"
        }
    }

    private var panelStatusTone: StatusPill.Tone {
        switch container.quickEntryPanelState {
        case .hidden, .ready, .reviewing:
            return .neutral
        case .dictating, .inserting:
            return .active
        case .success:
            return .success
        case .error:
            return .error
        }
    }

    private var panelStatusMessage: String {
        if let message = container.quickEntryStatusMessage, !message.isEmpty {
            return message
        }

        switch container.quickEntryPanelState {
        case .hidden:
            return "Quick Entry is hidden."
        case .ready:
            return "Start dictation or paste text, then insert."
        case .dictating:
            return "Dictating into Quick Entry..."
        case .reviewing:
            return "Review and edit text before inserting."
        case .inserting:
            return "Inserting text into the focused app..."
        case .success:
            return "Inserted successfully."
        case .error:
            return "Quick Entry encountered an error."
        }
    }
}
