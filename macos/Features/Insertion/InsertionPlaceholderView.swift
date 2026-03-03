import FlowCore
import FlowUI
import SwiftUI

public struct InsertionPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insertion")
                .font(.title3.bold())

            Toggle(
                "Enable Accessibility-First Insertion",
                isOn: Binding(
                    get: { container.accessibilityInsertionEnabled },
                    set: { container.setAccessibilityInsertionEnabled($0) }
                )
            )
            .accessibilityLabel("Enable accessibility first insertion")

            StatusPill(title: insertionTitle, tone: insertionTone)
                .accessibilityValue(insertionDescription)

            Text(insertionDescription)
                .font(.caption)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Accessibility insertion status")

            HStack(spacing: 10) {
                Button("Insert Last Transcript") {
                    _ = container.retryAccessibilityInsertion()
                }
                .disabled(container.lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityLabel("Insert last transcript via accessibility")

                if container.currentErrorEvent?.recoverable == true {
                    Button("Retry Recovery") {
                        _ = container.retryLastRecoverableError()
                    }
                    .accessibilityLabel("Retry insertion recovery")
                }
            }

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

            Spacer()
        }
        .padding()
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
}
