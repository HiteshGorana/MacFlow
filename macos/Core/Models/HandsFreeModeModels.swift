import Foundation

public enum HandsFreeModeState: Sendable, Equatable {
    case disabled
    case ready
    case listening
    case success
    case failed
}
