import Foundation

public enum PostInsertUndoState: Sendable, Equatable {
    case idle
    case available
    case inProgress
    case success
    case expired
    case failed
}

