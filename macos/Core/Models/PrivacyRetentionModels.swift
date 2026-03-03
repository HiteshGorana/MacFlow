import Foundation

public enum PrivacyRetentionState: Sendable, Equatable {
    case idle
    case active
    case success
    case failed
}

public enum RawAudioStorageStatus: Sendable, Equatable {
    case compliant
    case unsupported
    case nonCompliant
}
