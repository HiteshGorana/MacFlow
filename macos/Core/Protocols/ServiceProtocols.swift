import Foundation

public enum PermissionKind: String, CaseIterable, Sendable {
    case microphone
    case speechRecognition
    case accessibility
}

public enum DiagnosticsEvent: Sendable, Equatable {
    case info(String)
    case error(String)
}

public protocol SpeechService: AnyObject {
    func startDictation() throws
    func stopDictation()
}

public protocol InsertionService: AnyObject {
    func insert(text: String) throws
}

public protocol PermissionService: AnyObject {
    func missingPermissions() -> [PermissionKind]
}

public protocol DiagnosticsService: AnyObject {
    func log(_ event: DiagnosticsEvent)
}

public protocol ConfigStore: AnyObject {
    var config: AppConfig { get set }
    func save() throws
}
