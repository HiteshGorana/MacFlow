import FlowCore
import FlowUI
import SwiftUI

public struct SpokenSnippetsSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var editorContext: SpokenSnippetEditorContext?
    @State private var spokenPreviewInput = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Spoken Snippets")
                .font(.title3.bold())
            Text("Expand spoken trigger phrases in final transcripts with local matching.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Runtime") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Spoken Snippets",
                        isOn: Binding(
                            get: { container.spokenSnippetsEnabled },
                            set: { container.setSpokenSnippetsEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable spoken snippets")

                    StatusPill(title: spokenSnippetStatusTitle, tone: spokenSnippetStatusTone)
                        .accessibilityValue(spokenSnippetStatusMessage)

                    Text(spokenSnippetStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Spoken snippets runtime status")
                }
            }

            GroupBox("Snippets") {
                VStack(alignment: .leading, spacing: 10) {
                    Button("New Spoken Snippet") {
                        editorContext = .create
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Create new spoken snippet")

                    if container.spokenSnippets.isEmpty {
                        Text("No spoken snippets yet. Add one to auto-expand repeated phrases in final transcript.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(container.spokenSnippets) { snippet in
                                spokenSnippetRow(snippet: snippet)
                            }
                        }
                    }
                }
            }

            GroupBox("Preview") {
                let previewResult = container.previewSpokenSnippetExpansion(spokenPreviewInput)
                VStack(alignment: .leading, spacing: 8) {
                    TextField(
                        "Preview input transcript (example: my flow referral)",
                        text: $spokenPreviewInput,
                        axis: .vertical
                    )
                    .lineLimit(2...4)
                    .textFieldStyle(.roundedBorder)
                    .accessibilityLabel("Spoken snippets preview input")

                    Text(previewResult.text.isEmpty ? "Expanded output appears here." : previewResult.text)
                        .font(.caption.monospaced())
                        .textSelection(.enabled)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                        .accessibilityLabel("Spoken snippets preview output")

                    if previewResult.matches.isEmpty {
                        Text("No triggers matched.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Matched: \(previewResult.matchedTriggerPhrases.joined(separator: ", "))")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if container.developerModeEnabled {
                GroupBox("Diagnostics") {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Expansions: \(container.spokenSnippetExpansionCount)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)

                        if let latency = container.spokenSnippetLastExpansionLatencyMs {
                            Text("Last expansion latency: \(latency) ms")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        if !container.spokenSnippetLastMatchedTriggers.isEmpty {
                            Text("Last matched triggers: \(container.spokenSnippetLastMatchedTriggers.joined(separator: ", "))")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .sheet(item: $editorContext) { context in
            SpokenSnippetEditorView(
                snippet: context.snippet,
                existingSnippets: container.spokenSnippets,
                onSave: saveSpokenSnippet
            )
        }
    }

    @ViewBuilder
    private func spokenSnippetRow(snippet: SpokenSnippet) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(snippet.triggerPhrase)
                    .font(.body)
                    .fontWeight(.semibold)

                Spacer(minLength: 0)

                Toggle(
                    "",
                    isOn: Binding(
                        get: { snippet.isEnabled },
                        set: { _ = container.setSpokenSnippetEnabled(id: snippet.id, isEnabled: $0) }
                    )
                )
                .labelsHidden()
                .accessibilityLabel("Enable spoken snippet \(snippet.triggerPhrase)")
            }

            Text(snippet.expandedText)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(3)

            HStack(spacing: 10) {
                Button("Edit") {
                    editorContext = .edit(snippet)
                }
                .font(.caption)
                .accessibilityLabel("Edit spoken snippet \(snippet.triggerPhrase)")

                Button("Delete", role: .destructive) {
                    _ = container.deleteSpokenSnippet(id: snippet.id)
                }
                .font(.caption)
                .accessibilityLabel("Delete spoken snippet \(snippet.triggerPhrase)")
            }
        }
        .padding(10)
        .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
    }

    private var spokenSnippetStatusTitle: String {
        guard container.spokenSnippetsEnabled else { return "Disabled" }
        let enabledCount = container.spokenSnippets.filter(\.isEnabled).count
        if enabledCount == 0 {
            return "No Active Snippets"
        }
        return "Active"
    }

    private var spokenSnippetStatusTone: StatusPill.Tone {
        guard container.spokenSnippetsEnabled else { return .neutral }
        let enabledCount = container.spokenSnippets.filter(\.isEnabled).count
        return enabledCount == 0 ? .neutral : .active
    }

    private var spokenSnippetStatusMessage: String {
        if let message = container.spokenSnippetStatusMessage, !message.isEmpty {
            return message
        }
        return "Spoken snippets status unavailable."
    }

    private func saveSpokenSnippet(
        triggerPhrase: String,
        expandedText: String,
        isEnabled: Bool,
        snippetId: UUID?
    ) -> Bool {
        if let snippetId,
            let existing = container.spokenSnippets.first(where: { $0.id == snippetId })
        {
            var updated = existing
            updated.triggerPhrase = triggerPhrase
            updated.expandedText = expandedText
            updated.isEnabled = isEnabled
            return container.updateSpokenSnippet(updated)
        }

        return container.createSpokenSnippet(
            triggerPhrase: triggerPhrase,
            expandedText: expandedText,
            isEnabled: isEnabled
        )
    }
}

private struct SpokenSnippetEditorContext: Identifiable {
    let id = UUID()
    let snippet: SpokenSnippet?

    static let create = SpokenSnippetEditorContext(snippet: nil)

    static func edit(_ snippet: SpokenSnippet) -> SpokenSnippetEditorContext {
        SpokenSnippetEditorContext(snippet: snippet)
    }
}
