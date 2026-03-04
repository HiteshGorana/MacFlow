import Foundation

public enum PermissionAuthorizationStatus: String, Codable, Sendable, Equatable {
    case notDetermined
    case authorized
    case denied
    case restricted
}

public enum PermissionOnboardingState: Sendable, Equatable {
    case onboarding
    case ready
    case recoveryRequired(kind: PermissionKind)
}

extension PermissionKind {
    public var displayName: String {
        switch self {
        case .microphone:
            return "Microphone"
        case .speechRecognition:
            return "Speech Recognition"
        case .accessibility:
            return "Accessibility"
        case .inputMonitoring:
            return "Input Monitoring"
        }
    }
}
