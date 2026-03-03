import Foundation

public struct AppConfig: Codable, Equatable, Sendable {
    public var languageCode: String
    public var preferOnDeviceRecognition: Bool
    public var holdToTalkEnabled: Bool
    public var partialTranscriptionEnabled: Bool
    public var finalTranscriptCommitEnabled: Bool
    public var accessibilityInsertionEnabled: Bool
    public var fallbackInsertionEnabled: Bool
    public var enforceSingleSession: Bool
    public var didCompletePermissionOnboarding: Bool

    public init(
        languageCode: String = "en-US",
        preferOnDeviceRecognition: Bool = true,
        holdToTalkEnabled: Bool = true,
        partialTranscriptionEnabled: Bool = true,
        finalTranscriptCommitEnabled: Bool = true,
        accessibilityInsertionEnabled: Bool = true,
        fallbackInsertionEnabled: Bool = true,
        enforceSingleSession: Bool = true,
        didCompletePermissionOnboarding: Bool = false
    ) {
        self.languageCode = languageCode
        self.preferOnDeviceRecognition = preferOnDeviceRecognition
        self.holdToTalkEnabled = holdToTalkEnabled
        self.partialTranscriptionEnabled = partialTranscriptionEnabled
        self.finalTranscriptCommitEnabled = finalTranscriptCommitEnabled
        self.accessibilityInsertionEnabled = accessibilityInsertionEnabled
        self.fallbackInsertionEnabled = fallbackInsertionEnabled
        self.enforceSingleSession = enforceSingleSession
        self.didCompletePermissionOnboarding = didCompletePermissionOnboarding
    }
}
