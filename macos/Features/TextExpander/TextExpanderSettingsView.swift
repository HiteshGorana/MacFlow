import FlowCore
import FlowUI
import SwiftUI

public struct TextExpanderSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var editorContext: SnippetEditorContext?
    @State private var searchQuery = ""
    @State private var showEnabledOnly = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerSection

            GroupBox("Runtime") {
                VStack(alignment: .leading, spacing: 10) {
                    if container.textExpanderRuntimeState == .permissionRequired {
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundStyle(.orange)
                                .font(.caption.weight(.semibold))

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Input Monitoring required")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.orange)
                                Text("Grant Input Monitoring before enabling Text Expander monitoring.")
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                            }
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.orange.opacity(0.12))
                        )

                        Button("Open Input Monitoring Settings") {
                            container.openPermissionSettings(for: .inputMonitoring)
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(.orange)
                        .font(.caption)
                        .accessibilityLabel("Open Input Monitoring settings")
                    }

                    Toggle(
                        "Enable Text Expander",
                        isOn: Binding(
                            get: { container.textExpanderEnabled },
                            set: { container.setTextExpanderEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable text expander")

                    HStack(spacing: 8) {
                        StatusPill(title: runtimeTitle, tone: runtimeTone)
                            .accessibilityValue(runtimeMessage)
                    }

                    Text(runtimeMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Text expander runtime status")

                    HStack(spacing: 8) {
                        SnippetMetricCard(title: "Total", value: "\(container.textExpanderSnippets.count)")
                        SnippetMetricCard(title: "Active", value: "\(enabledSnippetCount)")
                        SnippetMetricCard(title: "Dynamic", value: "\(dynamicSnippetCount)")
                    }
                }
            }

            GroupBox("Snippets") {
                VStack(alignment: .leading, spacing: 10) {
                    TextField("Search by trigger or expansion text", text: $searchQuery)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityLabel("Search text expander snippets")

                    HStack(spacing: 10) {
                        Toggle("Show enabled only", isOn: $showEnabledOnly)
                            .font(.caption)
                            .accessibilityLabel("Show only enabled snippets")

                        Spacer(minLength: 0)

                        Button {
                            editorContext = .create
                        } label: {
                            Label("New Snippet", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityLabel("Create new snippet")
                    }

                    SnippetResultCountBadge(
                        text: filteredSummary,
                        isFiltered: isFilteringActive
                    )

                    if container.textExpanderSnippets.isEmpty {
                        SnippetEmptyStateView(
                            systemImage: "text.badge.plus",
                            title: "No snippets yet",
                            message: "Create a snippet to expand repeated text instantly while typing.",
                            actionTitle: "Create First Snippet",
                            onAction: { editorContext = .create }
                        )
                    } else if filteredSnippets.isEmpty {
                        SnippetEmptyStateView(
                            systemImage: "line.3.horizontal.decrease.circle",
                            title: "No matches",
                            message: "Try a different search or disable the enabled-only filter.",
                            actionTitle: "Clear Filters",
                            onAction: {
                                searchQuery = ""
                                showEnabledOnly = false
                            }
                        )
                    } else {
                        SnippetScrollViewport(height: snippetListViewportHeight) {
                            LazyVStack(alignment: .leading, spacing: 10) {
                                ForEach(filteredSnippets) { snippet in
                                    snippetRow(snippet: snippet)
                                }
                            }
                        }

                        Text("Scrollable list: shows about 5 snippets at a time.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if container.developerModeEnabled {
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

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Text Expander")
                    .font(.title3.bold())
                Text("Expand typed shortcuts into full text with local, low-latency matching.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Spacer(minLength: 0)

            StatusPill(
                title: enabledSnippetCount == 0 ? "No Active Snippets" : "\(enabledSnippetCount) Active",
                tone: enabledSnippetCount == 0 ? .neutral : .active
            )
        }
    }

    private var filteredSnippets: [TextExpanderSnippet] {
        let normalizedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return container.textExpanderSnippets.filter { snippet in
            if showEnabledOnly && !snippet.isEnabled {
                return false
            }
            guard !normalizedQuery.isEmpty else { return true }
            return snippet.trigger.lowercased().contains(normalizedQuery)
                || snippet.replacement.lowercased().contains(normalizedQuery)
                || snippet.appFilter.summary.lowercased().contains(normalizedQuery)
        }
    }

    private var enabledSnippetCount: Int {
        container.textExpanderSnippets.filter(\.isEnabled).count
    }

    private var dynamicSnippetCount: Int {
        container.textExpanderSnippets.filter { snippet in
            snippet.replacement.contains("{{") && snippet.replacement.contains("}}")
        }.count
    }

    private var filteredSummary: String {
        var summary = "Showing \(filteredSnippets.count) of \(container.textExpanderSnippets.count) snippets"
        if isFilteringActive {
            summary += " (filtered)"
        }
        return summary
    }

    private var isFilteringActive: Bool {
        showEnabledOnly || !searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var snippetListViewportHeight: CGFloat {
        470
    }

    @ViewBuilder
    private func snippetRow(snippet: TextExpanderSnippet) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text(snippet.trigger)
                    .font(.system(size: 14, weight: .semibold, design: .monospaced))
                    .padding(.horizontal, 9)
                    .padding(.vertical, 4)
                    .background(
                        Capsule(style: .continuous)
                            .fill(Color.blue.opacity(0.14))
                    )

                Spacer(minLength: 0)

                SnippetTag(
                    title: snippet.isEnabled ? "Enabled" : "Disabled",
                    tone: snippet.isEnabled ? .active : .neutral
                )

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

            VStack(alignment: .leading, spacing: 5) {
                Text("Expansion")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(snippet.replacement)
                    .font(.system(size: 12, weight: .regular, design: .monospaced))
                    .lineLimit(4)
                    .textSelection(.enabled)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.primary.opacity(0.06))
                    )
            }

            HStack(spacing: 6) {
                SnippetTag(title: "Scope: \(snippet.appFilter.summary)", tone: .neutral)

                if snippet.replacement.contains("{{args}}") || snippet.replacement.contains("{{arg") {
                    SnippetTag(title: "Arguments", tone: .active)
                }

                if snippet.replacement.contains("{{date}}")
                    || snippet.replacement.contains("{{time}}")
                    || snippet.replacement.contains("{{datetime}}")
                {
                    SnippetTag(title: "Date/Time", tone: .active)
                }
            }

            HStack(spacing: 10) {
                Text("Updated \(formattedTimestamp(snippet.updatedAtMs))")
                    .font(.caption2)
                    .foregroundStyle(.secondary)

                Spacer(minLength: 0)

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
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.gray.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 1.5, style: .continuous)
                .fill(Color.blue.opacity(0.28))
                .frame(width: 3)
                .padding(.vertical, 10)
        }
        .contextMenu {
            Button("Edit") {
                editorContext = .edit(snippet)
            }
            Button(snippet.isEnabled ? "Disable" : "Enable") {
                _ = container.setTextExpanderSnippetEnabled(id: snippet.id, isEnabled: !snippet.isEnabled)
            }
            Divider()
            Button("Delete", role: .destructive) {
                _ = container.deleteTextExpanderSnippet(id: snippet.id)
            }
        }
    }

    private func formattedTimestamp(_ timestampMs: Int64) -> String {
        Self.timestampFormatter.string(from: Date(timeIntervalSince1970: Double(timestampMs) / 1000))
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

    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale.autoupdatingCurrent
        return formatter
    }()
}

private struct SnippetEditorContext: Identifiable {
    let id = UUID()
    let snippet: TextExpanderSnippet?

    static let create = SnippetEditorContext(snippet: nil)

    static func edit(_ snippet: TextExpanderSnippet) -> SnippetEditorContext {
        SnippetEditorContext(snippet: snippet)
    }
}

private struct SnippetMetricCard: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(value)
                .font(.headline.weight(.semibold))
            Text(title)
                .font(.caption2)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(10)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(Color.primary.opacity(0.06))
        )
    }
}

private struct SnippetTag: View {
    enum Tone {
        case neutral
        case active
    }

    let title: String
    let tone: Tone

    var body: some View {
        Text(title)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(backgroundColor)
            .foregroundStyle(foregroundColor)
            .clipShape(Capsule(style: .continuous))
    }

    private var backgroundColor: Color {
        switch tone {
        case .neutral:
            return Color.primary.opacity(0.10)
        case .active:
            return Color.blue.opacity(0.16)
        }
    }

    private var foregroundColor: Color {
        switch tone {
        case .neutral:
            return .secondary
        case .active:
            return .blue
        }
    }
}

private struct SnippetResultCountBadge: View {
    let text: String
    let isFiltered: Bool

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(isFiltered ? Color.orange : Color.secondary.opacity(0.6))
                .frame(width: 6, height: 6)
            Text(text)
                .font(.caption2.weight(.semibold))
                .foregroundStyle(isFiltered ? .orange : .secondary)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 5)
        .background(
            Capsule(style: .continuous)
                .fill((isFiltered ? Color.orange : Color.primary).opacity(0.12))
        )
    }
}

private struct SnippetEmptyStateView: View {
    let systemImage: String
    let title: String
    let message: String
    let actionTitle: String
    let onAction: () -> Void

    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: systemImage)
                .font(.title3)
                .foregroundStyle(.secondary)

            Text(title)
                .font(.subheadline.weight(.semibold))

            Text(message)
                .font(.caption)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)

            Button(actionTitle, action: onAction)
                .buttonStyle(.bordered)
                .font(.caption)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(Color.primary.opacity(0.05))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(Color.primary.opacity(0.08), lineWidth: 1)
        )
    }
}

private struct SnippetScrollViewport<Content: View>: View {
    let height: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.vertical, 2)
        }
        .frame(minHeight: min(240, height), maxHeight: height)
        .scrollIndicators(.visible)
    }
}
