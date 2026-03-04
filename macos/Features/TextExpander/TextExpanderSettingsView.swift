import FlowCore
import FlowUI
import SwiftUI

public struct TextExpanderSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var editorContext: SnippetEditorContext?
    @State private var spokenEditorContext: SpokenSnippetEditorContext?
    @State private var spokenPreviewInput = ""

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Text Expander")
                .font(.title3.bold())
            Text("Expand triggers into full text across apps with low-latency local matching.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Runtime") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Text Expander",
                        isOn: Binding(
                            get: { container.textExpanderEnabled },
                            set: { container.setTextExpanderEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable text expander")

                    StatusPill(title: runtimeTitle, tone: runtimeTone)
                        .accessibilityValue(runtimeMessage)

                    Text(runtimeMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Text expander runtime status")

                    if container.textExpanderRuntimeState == .permissionRequired {
                        Button("Open Input Monitoring Settings") {
                            container.openPermissionSettings(for: .inputMonitoring)
                        }
                        .accessibilityLabel("Open Input Monitoring settings")
                    }
                }
            }

            GroupBox("Snippets") {
                VStack(alignment: .leading, spacing: 10) {
                    Button("New Snippet") {
                        editorContext = .create
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityLabel("Create new snippet")

                    if container.textExpanderSnippets.isEmpty {
                        Text("No snippets yet. Create one to start expanding text.")
                            .font(.caption)
                            .foregroundStyle(.secondary)
                    } else {
                        LazyVStack(alignment: .leading, spacing: 8) {
                            ForEach(container.textExpanderSnippets) { snippet in
                                snippetRow(snippet: snippet)
                            }
                        }
                    }
                }
            }

            GroupBox("Spoken Snippets") {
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

                    Button("New Spoken Snippet") {
                        spokenEditorContext = .create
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

                    Divider()

                    let previewResult = container.previewSpokenSnippetExpansion(spokenPreviewInput)
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Preview")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.secondary)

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
            }

            GroupBox("Diagnostics") {
                VStack(alignment: .leading, spacing: 8) {
                    Text(
                        "Events: \(container.textExpanderMonitorEventCount) · Matches: \(container.textExpanderMatchCount) · Expansions: \(container.textExpanderExpansionCount)"
                    )
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                    Text("Skipped: \(container.textExpanderSkipCount)")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    if let trigger = container.textExpanderLastExpandedTrigger {
                        Text("Last trigger: \(trigger)")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }

                    if let latency = container.textExpanderLastExpansionLatencyMs {
                        Text("Last expansion latency: \(latency) ms")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .sheet(item: $editorContext) { context in
            TextExpanderSnippetEditorView(
                snippet: context.snippet,
                existingSnippets: container.textExpanderSnippets,
                onSave: saveSnippet
            )
        }
        .sheet(item: $spokenEditorContext) { context in
            SpokenSnippetEditorView(
                snippet: context.snippet,
                existingSnippets: container.spokenSnippets,
                onSave: saveSpokenSnippet
            )
        }
    }

    @ViewBuilder
    private func snippetRow(snippet: TextExpanderSnippet) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(snippet.trigger)
                    .font(.body.monospaced())
                    .fontWeight(.semibold)

                Spacer(minLength: 0)

                Toggle(
                    "",
                    isOn: Binding(
                        get: { snippet.isEnabled },
                        set: { _ = container.setTextExpanderSnippetEnabled(id: snippet.id, isEnabled: $0) }
                    )
                )
                .labelsHidden()
                .accessibilityLabel("Enable snippet \(snippet.trigger)")
            }

            Text(snippet.replacement)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineLimit(2)

            Text("Scope: \(snippet.appFilter.summary)")
                .font(.caption2)
                .foregroundStyle(.secondary)

            HStack(spacing: 10) {
                Button("Edit") {
                    editorContext = .edit(snippet)
                }
                .font(.caption)
                .accessibilityLabel("Edit snippet \(snippet.trigger)")

                Button("Delete", role: .destructive) {
                    _ = container.deleteTextExpanderSnippet(id: snippet.id)
                }
                .font(.caption)
                .accessibilityLabel("Delete snippet \(snippet.trigger)")
            }
        }
        .padding(10)
        .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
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
                    spokenEditorContext = .edit(snippet)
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

    private var runtimeTitle: String {
        switch container.textExpanderRuntimeState {
        case .disabled:
            return "Disabled"
        case .monitoring:
            return "Monitoring"
        case .paused:
            return "Paused"
        case .permissionRequired:
            return "Permission Required"
        case .failed:
            return "Runtime Failed"
        }
    }

    private var runtimeTone: StatusPill.Tone {
        switch container.textExpanderRuntimeState {
        case .disabled, .paused:
            return .neutral
        case .monitoring:
            return .active
        case .permissionRequired, .failed:
            return .error
        }
    }

    private var runtimeMessage: String {
        if let message = container.textExpanderStatusMessage, !message.isEmpty {
            return message
        }
        return "Text Expander runtime status unavailable."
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

    private func saveSnippet(
        trigger: String,
        replacement: String,
        isEnabled: Bool,
        appFilter: TextExpanderAppFilter,
        snippetId: UUID?
    ) -> Bool {
        if let snippetId,
            let existing = container.textExpanderSnippets.first(where: { $0.id == snippetId })
        {
            var updated = existing
            updated.trigger = trigger
            updated.replacement = replacement
            updated.isEnabled = isEnabled
            updated.appFilter = appFilter
            return container.updateTextExpanderSnippet(updated)
        }

        return container.createTextExpanderSnippet(
            trigger: trigger,
            replacement: replacement,
            isEnabled: isEnabled,
            appFilter: appFilter
        )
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

private struct SnippetEditorContext: Identifiable {
    let id = UUID()
    let snippet: TextExpanderSnippet?

    static let create = SnippetEditorContext(snippet: nil)

    static func edit(_ snippet: TextExpanderSnippet) -> SnippetEditorContext {
        SnippetEditorContext(snippet: snippet)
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
