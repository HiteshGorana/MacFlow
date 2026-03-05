import FlowCore
import FlowUI
import SwiftUI

public struct InsertionPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Insertion")
                .font(.title3.bold())
            Text("Control direct insertion, fallback behavior, and undo window.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Insertion Strategy") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Accessibility-First Insertion",
                        isOn: Binding(
                            get: { container.accessibilityInsertionEnabled },
                            set: { container.setAccessibilityInsertionEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable accessibility first insertion")

                    Toggle(
                        "Enable Fallback Insertion Path",
                        isOn: Binding(
                            get: { container.fallbackInsertionEnabled },
                            set: { container.setFallbackInsertionEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable fallback insertion path")

                    Toggle(
                        "Enable Post-Insert Undo",
                        isOn: Binding(
                            get: { container.postInsertUndoEnabled },
                            set: { container.setPostInsertUndoEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable post insert undo")
                }
            }

            if container.developerModeEnabled {
                GroupBox("Current Status") {
                    VStack(alignment: .leading, spacing: 10) {
                        StatusPill(title: insertionTitle, tone: insertionTone)
                            .accessibilityValue(insertionDescription)
                        Text(insertionDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Accessibility insertion status")

                        StatusPill(title: undoTitle, tone: undoTone)
                            .accessibilityValue(undoDescription)
                        Text(undoDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Post insert undo status")

                        StatusPill(title: fallbackTitle, tone: fallbackTone)
                            .accessibilityValue(fallbackDescription)
                        Text(fallbackDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Fallback insertion status")

                        if let fallbackText = container.fallbackBufferText, !fallbackText.isEmpty {
                            Text("Fallback buffer: \(fallbackText)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(2)
                                .textSelection(.enabled)
                                .accessibilityLabel("Fallback transcript buffer")
                        }
                    }
                }
            }

            GroupBox("Actions") {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 10) {
                        Button("Insert Last Transcript") {
                            _ = container.retryAccessibilityInsertion()
                        }
                        .disabled(!hasLastTranscript)
                        .help(insertLastTranscriptHint)
                        .accessibilityLabel("Insert last transcript via accessibility")

                        if container.currentErrorEvent?.recoverable == true {
                            Button("Retry Recovery") {
                                _ = container.retryLastRecoverableError()
                            }
                            .accessibilityLabel("Retry insertion recovery")
                        }
                    }

                    if !hasLastTranscript {
                        Text(insertLastTranscriptHint)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        Button("Undo Last Insert") {
                            _ = container.performPostInsertUndo()
                        }
                        .keyboardShortcut("z", modifiers: [.command])
                        .disabled(!isUndoAvailable)
                        .help(undoHint)
                        .accessibilityLabel("Undo last insertion")

                        Button("Refresh Undo Window") {
                            container.refreshPostInsertUndoState()
                        }
                            .accessibilityLabel("Refresh post insert undo window")
                    }

                    if !isUndoAvailable {
                        Text(undoHint)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    HStack(spacing: 10) {
                        Button("Fallback Insert") {
                            _ = container.performFallbackInsert()
                        }
                        .disabled(!hasFallbackBufferText)
                        .help(fallbackHint)
                        .accessibilityLabel("Run fallback insert")

                        Button("Fallback Copy") {
                            _ = container.performFallbackCopy()
                        }
                        .disabled(!hasFallbackBufferText)
                        .help(fallbackHint)
                        .accessibilityLabel("Copy transcript using fallback")
                    }

                    if !hasFallbackBufferText {
                        Text(fallbackHint)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if container.developerModeEnabled {
                GroupBox("Recent Context") {
                    VStack(alignment: .leading, spacing: 8) {
                        if !container.postInsertUndoLastText.isEmpty {
                            Text("Undo target: \(container.postInsertUndoLastText)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .lineLimit(1)
                                .textSelection(.enabled)
                                .accessibilityLabel("Post insert undo target text")
                        }

                        Text("Fallback inserts: \(container.fallbackInsertCount), copies: \(container.fallbackCopyCount)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel(
                                "Fallback insert count \(container.fallbackInsertCount), fallback copy count \(container.fallbackCopyCount)"
                            )

                        Text("Attempts: \(container.insertionAttemptCount)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Insertion attempt count \(container.insertionAttemptCount)")

                        if let method = container.lastInsertionMethod {
                            Text("Last method: \(method.rawValue)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .accessibilityLabel("Last insertion method \(method.rawValue)")
                        }

                        if let targetApp = container.lastInsertionTargetAppBundleId, !targetApp.isEmpty {
                            Text("Target app: \(targetApp)")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                                .textSelection(.enabled)
                                .accessibilityLabel("Last insertion target app \(targetApp)")
                        }

                        if !container.lastInsertedText.isEmpty {
                            Text(container.lastInsertedText)
                                .font(.caption)
                                .lineLimit(3)
                                .textSelection(.enabled)
                                .accessibilityLabel("Last inserted text")
                        } else if !container.lastTranscript.isEmpty {
                            Text("Ready to insert: \(container.lastTranscript)")
                                .font(.caption)
                                .lineLimit(2)
                                .foregroundStyle(.secondary)
                                .accessibilityLabel("Ready to insert last transcript")
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .onAppear {
            container.refreshPostInsertUndoState()
        }
        .task(id: container.postInsertUndoState) {
            await refreshUndoStateWhileAvailable()
        }
    }

    private var insertionTitle: String {
        switch container.insertionState {
        case .idle:
            return "Insertion Idle"
        case .inserting:
            return "Inserting"
        case .success:
            return "Insertion Success"
        case .failed:
            return "Insertion Failed"
        }
    }

    private var insertionTone: StatusPill.Tone {
        switch container.insertionState {
        case .idle:
            return .neutral
        case .inserting:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var insertionDescription: String {
        if let message = container.insertionStatusMessage, !message.isEmpty {
            return message
        }

        if !container.accessibilityInsertionEnabled {
            return "Accessibility insertion is disabled."
        }

        switch container.insertionState {
        case .idle:
            return "Final transcript insertion will use Accessibility APIs."
        case .inserting:
            return "Inserting transcript into the focused app."
        case .success:
            return "Transcript inserted successfully."
        case .failed:
            return "Insertion failed. Retry or use fallback flow."
        }
    }

    private var fallbackTitle: String {
        switch container.fallbackInsertionState {
        case .idle:
            return "Fallback Idle"
        case .available:
            return "Fallback Available"
        case .copying:
            return "Copying Fallback"
        case .copied:
            return "Fallback Copied"
        case .inserting:
            return "Fallback Inserting"
        case .inserted:
            return "Fallback Inserted"
        case .failed:
            return "Fallback Failed"
        }
    }

    private var fallbackTone: StatusPill.Tone {
        switch container.fallbackInsertionState {
        case .idle:
            return .neutral
        case .available, .copying, .inserting:
            return .active
        case .copied, .inserted:
            return .success
        case .failed:
            return .error
        }
    }

    private var fallbackDescription: String {
        if let message = container.fallbackStatusMessage, !message.isEmpty {
            return message
        }

        if !container.fallbackInsertionEnabled {
            return "Fallback insertion is disabled."
        }

        switch container.fallbackInsertionState {
        case .idle:
            return "Fallback actions become available when direct insertion fails."
        case .available:
            return "Retry with fallback insert or copy transcript."
        case .copying:
            return "Copying transcript for manual paste."
        case .copied:
            return "Transcript copied successfully."
        case .inserting:
            return "Retrying insertion via fallback path."
        case .inserted:
            return "Fallback insertion succeeded."
        case .failed:
            return "Fallback action failed."
        }
    }

    private var undoTitle: String {
        switch container.postInsertUndoState {
        case .idle:
            return "Undo Idle"
        case .available:
            return "Undo Available"
        case .inProgress:
            return "Undo In Progress"
        case .success:
            return "Undo Success"
        case .expired:
            return "Undo Expired"
        case .failed:
            return "Undo Failed"
        }
    }

    private var undoTone: StatusPill.Tone {
        switch container.postInsertUndoState {
        case .idle, .expired:
            return .neutral
        case .available, .inProgress:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var undoDescription: String {
        if let message = container.postInsertUndoMessage, !message.isEmpty {
            return message
        }

        if !container.postInsertUndoEnabled {
            return "Post-insert undo is disabled."
        }

        switch container.postInsertUndoState {
        case .idle:
            return "Undo is offered for the most recent insertion for 5 seconds."
        case .available:
            return "Undo is available."
        case .inProgress:
            return "Undoing most recent insertion."
        case .success:
            return "Most recent insertion was undone."
        case .expired:
            return "Undo window expired."
        case .failed:
            return "Unable to undo the most recent insertion."
        }
    }

    private var hasLastTranscript: Bool {
        !container.lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var hasFallbackBufferText: Bool {
        !(container.fallbackBufferText?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
    }

    private var isUndoAvailable: Bool {
        container.postInsertUndoState == .available
    }

    private var insertLastTranscriptHint: String {
        hasLastTranscript
            ? "Re-inserts the latest final transcript."
            : "Requires a captured final transcript from an active session."
    }

    private var undoHint: String {
        switch container.postInsertUndoState {
        case .available:
            return "Undo is ready for the most recent insertion."
        case .expired:
            return "Undo expired. Start a new insertion to reopen the undo window."
        case .inProgress:
            return "Undo is currently running."
        case .failed:
            return "Undo failed. Retry after the next insertion."
        case .success:
            return "Last insertion already undone."
        case .idle:
            return "Requires a recent insertion with an active undo window."
        }
    }

    private var fallbackHint: String {
        hasFallbackBufferText
            ? "Uses the buffered transcript when direct insertion fails."
            : "Requires fallback text from a recent insertion failure."
    }

    private func refreshUndoStateWhileAvailable() async {
        while await MainActor.run(body: { container.postInsertUndoState == .available }) {
            do {
                try await Task.sleep(nanoseconds: 300_000_000)
            } catch {
                return
            }
            guard !Task.isCancelled else { return }
            await MainActor.run {
                container.refreshPostInsertUndoState()
            }
        }
    }
}
