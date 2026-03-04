import Foundation

public enum TextExpanderAppFilterMode: String, Codable, CaseIterable, Sendable {
    case allowAll
    case allowList
    case denyList
}

public struct TextExpanderAppFilter: Codable, Equatable, Sendable {
    public var mode: TextExpanderAppFilterMode
    public var bundleIDs: [String]

    public init(mode: TextExpanderAppFilterMode = .allowAll, bundleIDs: [String] = []) {
        self.mode = mode
        self.bundleIDs = Self.normalizeBundleIDs(bundleIDs)
    }

    public static var allowAll: TextExpanderAppFilter {
        TextExpanderAppFilter(mode: .allowAll, bundleIDs: [])
    }

    private enum CodingKeys: String, CodingKey {
        case mode
        case bundleIDs
    }

    public func allows(bundleID: String?) -> Bool {
        let normalized = bundleID?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch mode {
        case .allowAll:
            return true
        case .allowList:
            guard let normalized, !normalized.isEmpty else { return false }
            return Set(bundleIDs).contains(normalized)
        case .denyList:
            guard let normalized, !normalized.isEmpty else { return true }
            return !Set(bundleIDs).contains(normalized)
        }
    }

    public var summary: String {
        switch mode {
        case .allowAll:
            return "All Apps"
        case .allowList:
            guard !bundleIDs.isEmpty else { return "No Allowed Apps" }
            return "Only \(bundleIDs.count) app(s)"
        case .denyList:
            guard !bundleIDs.isEmpty else { return "No Blocked Apps" }
            return "Except \(bundleIDs.count) app(s)"
        }
    }

    private static func normalizeBundleIDs(_ bundleIDs: [String]) -> [String] {
        var seen = Set<String>()
        var ordered: [String] = []
        for raw in bundleIDs {
            let normalized = raw.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
            guard !normalized.isEmpty else { continue }
            if seen.insert(normalized).inserted {
                ordered.append(normalized)
            }
        }
        return ordered
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let mode = try container.decodeIfPresent(TextExpanderAppFilterMode.self, forKey: .mode) ?? .allowAll
        let bundleIDs = try container.decodeIfPresent([String].self, forKey: .bundleIDs) ?? []
        self.init(mode: mode, bundleIDs: bundleIDs)
    }
}

public struct TextExpanderSnippet: Identifiable, Codable, Equatable, Sendable {
    public var id: UUID
    public var trigger: String
    public var replacement: String
    public var isEnabled: Bool
    public var appFilter: TextExpanderAppFilter
    public var createdAtMs: Int64
    public var updatedAtMs: Int64

    public init(
        id: UUID = UUID(),
        trigger: String,
        replacement: String,
        isEnabled: Bool = true,
        appFilter: TextExpanderAppFilter = .allowAll,
        createdAtMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000),
        updatedAtMs: Int64 = Int64(Date().timeIntervalSince1970 * 1000)
    ) {
        self.id = id
        self.trigger = trigger
        self.replacement = replacement
        self.isEnabled = isEnabled
        self.appFilter = appFilter
        self.createdAtMs = createdAtMs
        self.updatedAtMs = updatedAtMs
    }

    public var normalizedTrigger: String {
        trigger.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private enum CodingKeys: String, CodingKey {
        case id
        case trigger
        case replacement
        case isEnabled
        case appFilter
        case createdAtMs
        case updatedAtMs
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        let nowMs = Int64(Date().timeIntervalSince1970 * 1000)
        let id = try container.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        let trigger = try container.decodeIfPresent(String.self, forKey: .trigger) ?? ""
        let replacement = try container.decodeIfPresent(String.self, forKey: .replacement) ?? ""
        let isEnabled = try container.decodeIfPresent(Bool.self, forKey: .isEnabled) ?? true
        let appFilter = try container.decodeIfPresent(TextExpanderAppFilter.self, forKey: .appFilter) ?? .allowAll
        let createdAtMs = try container.decodeIfPresent(Int64.self, forKey: .createdAtMs) ?? nowMs
        let updatedAtMs = try container.decodeIfPresent(Int64.self, forKey: .updatedAtMs) ?? createdAtMs

        self.init(
            id: id,
            trigger: trigger.trimmingCharacters(in: .whitespacesAndNewlines),
            replacement: replacement,
            isEnabled: isEnabled,
            appFilter: appFilter,
            createdAtMs: createdAtMs,
            updatedAtMs: updatedAtMs
        )
    }
}

public enum TextExpansionSkipReason: String, Sendable, Equatable {
    case emptyBuffer
    case noEnabledSnippets
    case noTriggerMatch
    case appFiltered
    case boundaryMismatch
}

public enum TextExpansionResolution: Sendable, Equatable {
    case match(TextExpansionMatch)
    case noMatch(TextExpansionSkipReason)
}

public enum TextExpanderRuntimeState: Sendable, Equatable {
    case disabled
    case monitoring
    case paused
    case permissionRequired
    case failed
}

public struct TextExpansionMatch: Sendable, Equatable {
    public var snippetId: UUID
    public var trigger: String
    public var replacement: String
    public var triggerLength: Int
    public var arguments: String?
    public var argumentValues: [String]

    public init(
        snippetId: UUID,
        trigger: String,
        replacement: String,
        triggerLength: Int,
        arguments: String? = nil,
        argumentValues: [String] = []
    ) {
        self.snippetId = snippetId
        self.trigger = trigger
        self.replacement = replacement
        self.triggerLength = triggerLength
        self.arguments = arguments
        self.argumentValues = argumentValues
    }
}

public struct TextInputEvent: Sendable, Equatable {
    public var characters: String
    public var keyCode: UInt16
    public var targetAppBundleId: String?
    public var timestampMs: Int64

    public init(
        characters: String,
        keyCode: UInt16,
        targetAppBundleId: String?,
        timestampMs: Int64
    ) {
        self.characters = characters
        self.keyCode = keyCode
        self.targetAppBundleId = targetAppBundleId
        self.timestampMs = timestampMs
    }

    public var lastCharacter: Character? {
        characters.last
    }

    public var isBackspace: Bool {
        keyCode == 51 || keyCode == 117
    }
}
