import Foundation

public enum QuickEntryPanelState: Sendable, Equatable {
    case hidden
    case ready
    case dictating
    case reviewing
    case inserting
    case success
    case error
}

public enum QuickEntryActionState: Sendable, Equatable {
    case idle
    case active
    case success
    case failed
}

