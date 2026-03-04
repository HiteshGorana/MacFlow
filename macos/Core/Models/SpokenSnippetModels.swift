import Foundation

public struct SpokenSnippet: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var triggerPhrase: String
    public var expandedText: String
    public var isEnabled: Bool
    public var createdAtMs: Int64
    public var updatedAtMs: Int64

    public init(
        id: UUID = UUID(),
        triggerPhrase: String,
        expandedText: String,
        isEnabled: Bool = true,
        createdAtMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000),
        updatedAtMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    ) {
        self.id = id
        self.triggerPhrase = triggerPhrase
        self.expandedText = expandedText
        self.isEnabled = isEnabled
        self.createdAtMs = createdAtMs
        self.updatedAtMs = updatedAtMs
    }

    public var normalizedTriggerPhrase: String {
        Self.normalizeTriggerPhrase(triggerPhrase)
    }

    public static func normalizeTriggerPhrase(_ input: String) -> String {
        input
            .lowercased()
            .split(whereSeparator: { $0.isWhitespace })
            .map(String.init)
            .joined(separator: " ")
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case triggerPhrase
        case expandedText
        case isEnabled
        case createdAtMs
        case updatedAtMs
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
        let id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        let triggerPhrase = try container.decodeIfPresent(String.self, forKey: .triggerPhrase) ?? ""
        let expandedText = try container.decodeIfPresent(String.self, forKey: .expandedText) ?? ""
        let isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        let createdAtMs = try container.decodeIfPresent(Int64.self, forKey: .createdAtMs) ?? nowMs
        let updatedAtMs = try container.decodeIfPresent(Int64.self, forKey: .updatedAtMs) ?? createdAtMs

        self.init(
            id: id,
            triggerPhrase: triggerPhrase.trimmingCharacters(in: .whitespacesAndNewlines),
            expandedText: expandedText,
            isEnabled: isEnabled,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs
        )
    }
}

public struct SpokenSnippetExpansionMatch: Sendable, Equatable {
    public var snippetId: UUID
    public var triggerPhrase: String
    public var replacementText: String
    public var location: Int
    public var length: Int

    public init(
        snippetId: UUID,
        triggerPhrase: String,
        replacementText: String,
        location: Int,
        length: Int
    ) {
        self.snippetId = snippetId
        self.triggerPhrase = triggerPhrase
        self.replacementText = replacementText
        self.location = location
        self.length = length
    }
}

public struct SpokenSnippetExpansionResult: Sendable, Equatable {
    public var text: String
    public var matches: [SpokenSnippetExpansionMatch]
    public var elapsedMs: Int

    public init(
        text: String,
        matches: [SpokenSnippetExpansionMatch],
        elapsedMs: Int
    ) {
        self.text = text
        self.matches = matches
        self.elapsedMs = elapsedMs
    }

    public var didExpand: Bool {
        !matches.isEmpty
    }

    public var matchedTriggerPhrases: [String] {
        matches.map(\.triggerPhrase)
    }
}
