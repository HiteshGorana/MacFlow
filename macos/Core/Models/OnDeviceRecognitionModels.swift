import Foundation

public enum OnDeviceRecognitionStatus: Sendable, Equatable {
    case preferredAndAvailable
    case preferredFallback
    case disabled
}
