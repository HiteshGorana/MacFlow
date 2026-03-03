import Foundation

public enum InsertionExecutionState: Sendable, Equatable {
    case idle
    case inserting
    case success
    case failed
}

public enum FallbackInsertionState: Sendable, Equatable {
    case idle
    case available
    case copying
    case copied
    case inserting
    case inserted
    case failed
}
