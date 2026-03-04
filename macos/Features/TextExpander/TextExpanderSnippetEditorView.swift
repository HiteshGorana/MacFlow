import FlowCore
import SwiftUI

struct TextExpanderSnippetEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let snippet: TextExpanderSnippet?
    let existingSnippets: [TextExpanderSnippet]
    let onSave: (
        _ trigger: String,
        _ replacement: String,
        _ isEnabled: Bool,
        _ appFilter: TextExpanderAppFilter,
        _ snippetId: UUID?
    ) -> Bool

    @State private var trigger: String
    @State private var replacement: String
    @State private var isEnabled: Bool
    @State private var filterMode: TextExpanderAppFilterMode
    @State private var bundleIDsText: String

    init(
        snippet: TextExpanderSnippet?,
        existingSnippets: [TextExpanderSnippet],
        onSave: @escaping (
            _ trigger: String,
            _ replacement: String,
            _ isEnabled: Bool,
            _ appFilter: TextExpanderAppFilter,
            _ snippetId: UUID?
        ) -> Bool
    ) {
        self.snippet = snippet
        self.existingSnippets = existingSnippets
        self.onSave = onSave
        _trigger = State(initialValue: snippet?.trigger ?? "")
        _replacement = State(initialValue: snippet?.replacement ?? "")
        _isEnabled = State(initialValue: snippet?.isEnabled ?? true)
        _filterMode = State(initialValue: snippet?.appFilter.mode ?? .allowAll)
        _bundleIDsText = State(initialValue: snippet?.appFilter.bundleIDs.joined(separator: ", ") ?? "")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(snippet == nil ? "New Snippet" : "Edit Snippet")
                .font(.title3.bold())

            TextField("Trigger (example: :sig)", text: $trigger)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel("Snippet trigger")

            Toggle("Snippet Enabled", isOn: $isEnabled)
                .accessibilityLabel("Snippet enabled")

            VStack(alignment: .leading, spacing: 6) {
                Text("Replacement")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextEditor(text: $replacement)
                    .font(.body.monospaced())
                    .frame(minHeight: 120)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(Color.secondary.opacity(0.25))
                    )
                Text(
                    "Tokens: {{args}}, {{arg1}}, {{arg2}}..., {{date}}, {{time}}, {{datetime}}. For args, type trigger + args + double-space."
                )
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            Picker("App Filter", selection: $filterMode) {
                Text("All Apps").tag(TextExpanderAppFilterMode.allowAll)
                Text("Only These").tag(TextExpanderAppFilterMode.allowList)
                Text("Exclude These").tag(TextExpanderAppFilterMode.denyList)
            }
            .pickerStyle(.segmented)
            .accessibilityLabel("App filter mode")

            if filterMode != .allowAll {
                TextField(
                    "Bundle IDs (comma separated, example: com.apple.TextEdit, com.apple.Terminal)",
                    text: $bundleIDsText,
                    axis: .vertical
                )
                .lineLimit(2...4)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel("Bundle IDs list")
            }

            if let validationError {
                Text(validationError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            HStack(spacing: 10) {
                Spacer(minLength: 0)
                Button("Cancel") {
                    dismiss()
                }
                Button(snippet == nil ? "Create Snippet" : "Save Changes") {
                    let didSave = onSave(
                        normalizedTrigger,
                        normalizedReplacement,
                        isEnabled,
                        appFilter,
                        snippet?.id
                    )
                    if didSave {
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(validationError != nil)
            }
            .padding(.top, 4)
        }
        .padding(16)
        .frame(minWidth: 540, minHeight: 420, alignment: .topLeading)
    }

    private var normalizedTrigger: String {
        trigger.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var normalizedReplacement: String {
        replacement
    }

    private var appFilter: TextExpanderAppFilter {
        TextExpanderAppFilter(mode: filterMode, bundleIDs: parsedBundleIDs)
    }

    private var parsedBundleIDs: [String] {
        bundleIDsText
            .components(separatedBy: CharacterSet(charactersIn: ",\n"))
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }
            .filter { !$0.isEmpty }
    }

    private var validationError: String? {
        if normalizedTrigger.isEmpty {
            return "Trigger is required."
        }
        if normalizedReplacement.isEmpty {
            return "Replacement is required."
        }
        if normalizedTrigger.count > 64 {
            return "Trigger must be 64 characters or fewer."
        }

        let duplicate = existingSnippets.contains { existing in
            if let snippetId = snippet?.id, existing.id == snippetId {
                return false
            }
            return existing.normalizedTrigger.caseInsensitiveCompare(normalizedTrigger) == .orderedSame
        }
        if duplicate {
            return "Trigger already exists."
        }

        if filterMode != .allowAll && parsedBundleIDs.isEmpty {
            return "Add at least one bundle ID for this filter mode."
        }

        return nil
    }
}

struct SpokenSnippetEditorView: View {
    @Environment(\.dismiss) private var dismiss

    let snippet: SpokenSnippet?
    let existingSnippets: [SpokenSnippet]
    let onSave: (
        _ triggerPhrase: String,
        _ expandedText: String,
        _ isEnabled: Bool,
        _ snippetId: UUID?
    ) -> Bool

    @State private var triggerPhrase: String
    @State private var expandedText: String
    @State private var isEnabled: Bool

    init(
        snippet: SpokenSnippet?,
        existingSnippets: [SpokenSnippet],
        onSave: @escaping (
            _ triggerPhrase: String,
            _ expandedText: String,
            _ isEnabled: Bool,
            _ snippetId: UUID?
        ) -> Bool
    ) {
        self.snippet = snippet
        self.existingSnippets = existingSnippets
        self.onSave = onSave
        _triggerPhrase = State(initialValue: snippet?.triggerPhrase ?? "")
        _expandedText = State(initialValue: snippet?.expandedText ?? "")
        _isEnabled = State(initialValue: snippet?.isEnabled ?? true)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(snippet == nil ? "New Spoken Snippet" : "Edit Spoken Snippet")
                .font(.title3.bold())

            TextField("Trigger phrase (example: my flow referral)", text: $triggerPhrase)
                .textFieldStyle(.roundedBorder)
                .accessibilityLabel("Spoken snippet trigger phrase")

            Toggle("Spoken Snippet Enabled", isOn: $isEnabled)
                .accessibilityLabel("Spoken snippet enabled")

            VStack(alignment: .leading, spacing: 6) {
                Text("Expanded Text")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(.secondary)
                TextEditor(text: $expandedText)
                    .font(.body)
                    .frame(minHeight: 130)
                    .overlay(
                        RoundedRectangle(cornerRadius: 8)
                            .strokeBorder(Color.secondary.opacity(0.25))
                    )
                Text("When the spoken trigger is detected in final transcript, this full text is inserted.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            if let validationError {
                Text(validationError)
                    .font(.caption)
                    .foregroundStyle(.red)
            }

            HStack(spacing: 10) {
                Spacer(minLength: 0)
                Button("Cancel") {
                    dismiss()
                }
                Button(snippet == nil ? "Create Spoken Snippet" : "Save Changes") {
                    let didSave = onSave(
                        normalizedTriggerPhrase,
                        normalizedExpandedText,
                        isEnabled,
                        snippet?.id
                    )
                    if didSave {
                        dismiss()
                    }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(validationError != nil)
            }
            .padding(.top, 4)
        }
        .padding(16)
        .frame(minWidth: 540, minHeight: 360, alignment: .topLeading)
    }

    private var normalizedTriggerPhrase: String {
        SpokenSnippet.normalizeTriggerPhrase(triggerPhrase)
    }

    private var normalizedExpandedText: String {
        expandedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var validationError: String? {
        if normalizedTriggerPhrase.isEmpty {
            return "Trigger phrase is required."
        }
        if normalizedExpandedText.isEmpty {
            return "Expanded text is required."
        }
        if normalizedTriggerPhrase.count > 128 {
            return "Trigger phrase must be 128 characters or fewer."
        }

        let duplicate = existingSnippets.contains { existing in
            if let snippetId = snippet?.id, existing.id == snippetId {
                return false
            }
            return existing.normalizedTriggerPhrase == normalizedTriggerPhrase
        }
        if duplicate {
            return "Trigger phrase already exists."
        }

        return nil
    }
}
