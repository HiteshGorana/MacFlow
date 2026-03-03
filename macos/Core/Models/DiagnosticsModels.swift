import Foundation

public enum DiagnosticsRecordLevel: String, Codable, Sendable, Equatable {
    case info
    case error
}

public struct DiagnosticsRecord: Identifiable, Codable, Sendable, Equatable {
    public var id: UUID
    public var timestampMs: Int64
    public var level: DiagnosticsRecordLevel
    public var message: String

    public init(
        id: UUID = UUID(),
        timestampMs: Int64,
        level: DiagnosticsRecordLevel,
        message: String
    ) {
        self.id = id
        self.timestampMs = timestampMs
        self.level = level
        self.message = message
    }
}

public enum DiagnosticsOperationState: Sendable, Equatable {
    case idle
    case active
    case success
    case failed
}
