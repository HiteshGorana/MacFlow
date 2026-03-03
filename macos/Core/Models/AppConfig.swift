import Foundation

public struct AppConfig: Codable, Equatable, Sendable {
    public var languageCode: String
    public var preferOnDeviceRecognition: Bool
    public var holdToTalkEnabled: Bool

    public init(
        languageCode: String = "en-US",
        preferOnDeviceRecognition: Bool = true,
        holdToTalkEnabled: Bool = true
    ) {
        self.languageCode = languageCode
        self.preferOnDeviceRecognition = preferOnDeviceRecognition
        self.holdToTalkEnabled = holdToTalkEnabled
    }
}
