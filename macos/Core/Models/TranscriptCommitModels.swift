import Foundation

public enum FinalTranscriptCommitState: Sendable, Equatable {
    case idle
    case pending
    case committed
    case failed
}

public struct TranscriptSnippet: Identifiable, Sendable, Equatable {
    public var id: UUID {
        sessionId
    }

    public var sessionId: UUID
    public var text: String
    public var timestampMs: Int64

    public init(sessionId: UUID, text: String, timestampMs: Int64) {
        self.sessionId = sessionId
        self.text = text
        self.timestampMs = timestampMs
    }
}
