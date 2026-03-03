import Foundation

public enum InsertionExecutionState: Sendable, Equatable {
    case idle
    case inserting
    case success
    case failed
}
