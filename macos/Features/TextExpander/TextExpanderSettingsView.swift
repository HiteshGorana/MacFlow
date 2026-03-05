import FlowCore
import FlowUI
import SwiftUI

public struct TextExpanderSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var editorContext: SnippetEditorContext?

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

}

private struct SnippetEditorContext: Identifiable {
    let id = UUID()
    let snippet: TextExpanderSnippet?

    static let create = SnippetEditorContext(snippet: nil)

    static func edit(_ snippet: TextExpanderSnippet) -> SnippetEditorContext {
        SnippetEditorContext(snippet: snippet)
    }
}
