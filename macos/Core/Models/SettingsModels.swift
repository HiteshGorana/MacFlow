import Foundation

public enum SettingsPersistenceState: Sendable, Equatable {
    case idle
    case saving
    case saved
    case failed
}
