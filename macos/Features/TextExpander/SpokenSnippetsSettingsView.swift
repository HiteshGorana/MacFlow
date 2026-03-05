import FlowCore
import FlowUI
import SwiftUI

public struct SpokenSnippetsSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var editorContext: SpokenSnippetEditorContext?
    @State private var spokenPreviewInput = ""
    @State private var searchQuery = ""
    @State private var showEnabledOnly = false

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            headerSection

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

                    HStack(spacing: 8) {
                        SpokenSnippetMetricCard(title: "Total", value: "\(container.spokenSnippets.count)")
                        SpokenSnippetMetricCard(title: "Active", value: "\(enabledSnippetCount)")
                        SpokenSnippetMetricCard(title: "Expansions", value: "\(container.spokenSnippetExpansionCount)")
                    }

                    if container.spokenSnippetExpansionCount == 0 {
                        Text("No expansions used yet. Dictate a trigger phrase to start tracking usage.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            GroupBox("Snippets") {
                VStack(alignment: .leading, spacing: 10) {
                    TextField("Search by trigger phrase or expanded text", text: $searchQuery)
                        .textFieldStyle(.roundedBorder)
                        .accessibilityLabel("Search spoken snippets")

                    HStack(spacing: 10) {
                        Toggle("Show enabled only", isOn: $showEnabledOnly)
                            .font(.caption)
                            .accessibilityLabel("Show only enabled spoken snippets")

                        Spacer(minLength: 0)

                        Button {
                            editorContext = .create
                        } label: {
                            Label("New Spoken Snippet", systemImage: "plus")
                        }
                        .buttonStyle(.borderedProminent)
                        .accessibilityLabel("Create new spoken snippet")
                    }

                    SpokenSnippetResultCountBadge(
                        text: filteredSummary,
                        isFiltered: isFilteringActive
                    )

                    if container.spokenSnippets.isEmpty {
                        SpokenSnippetEmptyStateView(
                            systemImage: "waveform.badge.plus",
                            title: "No spoken snippets yet",
                            message: "Add reusable spoken triggers to expand common phrases automatically.",
                            actionTitle: "Create First Spoken Snippet",
                            onAction: { editorContext = .create }
                        )
                    } else if filteredSnippets.isEmpty {
                        SpokenSnippetEmptyStateView(
                            systemImage: "line.3.horizontal.decrease.circle",
                            title: "No matches",
                            message: "Try another search or disable the enabled-only filter.",
                            actionTitle: "Clear Filters",
                            onAction: {
                                searchQuery = ""
                                showEnabledOnly = false
                            }
                        )
                    } else {
                        SpokenSnippetScrollViewport(height: snippetListViewportHeight) {
                            LazyVStack(alignment: .leading, spacing: 10) {
                                ForEach(filteredSnippets) { snippet in
                                    spokenSnippetRow(snippet: snippet)
                                }
                            }
                        }

                        Text("Scrollable list: shows about 5 snippets at a time.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            GroupBox("Preview") {
                let previewResult = container.previewSpokenSnippetExpansion(spokenPreviewInput)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Try sample triggers")
                        .font(.caption2)
                        .foregroundStyle(.secondary)

                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 6) {
                            ForEach(previewSuggestions) { snippet in
                                Button(snippet.triggerPhrase) {
                                    spokenPreviewInput = snippet.triggerPhrase
                                }
                                .buttonStyle(.bordered)
                                .font(.caption)
                                .accessibilityLabel("Use preview trigger \(snippet.triggerPhrase)")
                            }
                        }
                    }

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
                        .background(
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.primary.opacity(0.06))
                        )
                        .accessibilityLabel("Spoken snippets preview output")

                    if previewResult.matches.isEmpty {
                        Text("No triggers matched.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6) {
                                ForEach(previewResult.matchedTriggerPhrases, id: \.self) { trigger in
                                    SpokenSnippetTag(title: trigger, tone: .active)
                                }
                            }
                        }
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

    private var headerSection: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Spoken Snippets")
                    .font(.title3.bold())
                Text("Expand spoken trigger phrases in final transcript before insertion.")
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

    private var filteredSnippets: [SpokenSnippet] {
        let normalizedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return container.spokenSnippets.filter { snippet in
            if showEnabledOnly && !snippet.isEnabled {
                return false
            }
            guard !normalizedQuery.isEmpty else { return true }
            return snippet.triggerPhrase.lowercased().contains(normalizedQuery)
                || snippet.expandedText.lowercased().contains(normalizedQuery)
        }
    }

    private var enabledSnippetCount: Int {
        container.spokenSnippets.filter(\.isEnabled).count
    }

    private var previewSuggestions: [SpokenSnippet] {
        Array(container.spokenSnippets.filter(\.isEnabled).prefix(6))
    }

    private var filteredSummary: String {
        var summary = "Showing \(filteredSnippets.count) of \(container.spokenSnippets.count) spoken snippets"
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
    private func spokenSnippetRow(snippet: SpokenSnippet) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Text("\"\(snippet.triggerPhrase)\"")
                    .font(.body.weight(.semibold))

                Spacer(minLength: 0)

                SpokenSnippetTag(
                    title: snippet.isEnabled ? "Enabled" : "Disabled",
                    tone: snippet.isEnabled ? .active : .neutral
                )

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

            VStack(alignment: .leading, spacing: 5) {
                Text("Expanded text")
                    .font(.caption2.weight(.semibold))
                    .foregroundStyle(.secondary)

                Text(snippet.expandedText)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(4)
                    .textSelection(.enabled)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(Color.primary.opacity(0.06))
                    )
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
                .accessibilityLabel("Edit spoken snippet \(snippet.triggerPhrase)")

                Button("Delete", role: .destructive) {
                    _ = container.deleteSpokenSnippet(id: snippet.id)
                }
                .font(.caption)
                .accessibilityLabel("Delete spoken snippet \(snippet.triggerPhrase)")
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
                .fill(Color.purple.opacity(0.30))
                .frame(width: 3)
                .padding(.vertical, 10)
        }
        .contextMenu {
            Button("Edit") {
                editorContext = .edit(snippet)
            }
            Button(snippet.isEnabled ? "Disable" : "Enable") {
                _ = container.setSpokenSnippetEnabled(id: snippet.id, isEnabled: !snippet.isEnabled)
            }
            Divider()
            Button("Delete", role: .destructive) {
                _ = container.deleteSpokenSnippet(id: snippet.id)
            }
        }
    }

    private func formattedTimestamp(_ timestampMs: Int64) -> String {
        Self.timestampFormatter.string(from: Date(timeIntervalSince1970: Double(timestampMs) / 1000))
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

    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        formatter.locale = Locale.autoupdatingCurrent
        return formatter
    }()
}

private struct SpokenSnippetEditorContext: Identifiable {
    let id = UUID()
    let snippet: SpokenSnippet?

    static let create = SpokenSnippetEditorContext(snippet: nil)

    static func edit(_ snippet: SpokenSnippet) -> SpokenSnippetEditorContext {
        SpokenSnippetEditorContext(snippet: snippet)
    }
}

private struct SpokenSnippetMetricCard: View {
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

private struct SpokenSnippetTag: View {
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

private struct SpokenSnippetResultCountBadge: View {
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

private struct SpokenSnippetEmptyStateView: View {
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

private struct SpokenSnippetScrollViewport<Content: View>: View {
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
