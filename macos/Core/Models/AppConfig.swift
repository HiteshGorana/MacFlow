import Foundation

public struct AppConfig: Codable, Equatable, Sendable {
    public var languageCode: String
    public var preferOnDeviceRecognition: Bool
    public var holdToTalkEnabled: Bool
    public var enforceSingleSession: Bool

    public init(
        languageCode: String = "en-US",
        preferOnDeviceRecognition: Bool = true,
        holdToTalkEnabled: Bool = true,
        enforceSingleSession: Bool = true
    ) {
        self.languageCode = languageCode
        self.preferOnDeviceRecognition = preferOnDeviceRecognition
        self.holdToTalkEnabled = holdToTalkEnabled
        self.enforceSingleSession = enforceSingleSession
    }
}
