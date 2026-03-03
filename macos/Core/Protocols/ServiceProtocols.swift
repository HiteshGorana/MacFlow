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

public protocol SpeechService {
    func startDictation() throws
    func stopDictation()
}

public protocol InsertionService {
    func insert(text: String) throws
}

public protocol PermissionService {
    func missingPermissions() -> [PermissionKind]
}

public protocol DiagnosticsService {
    func log(_ event: DiagnosticsEvent)
}

public protocol ConfigStore {
    var config: AppConfig { get set }
    func save() throws
}
