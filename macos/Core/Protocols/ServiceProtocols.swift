import Foundation

public enum PermissionKind: String, CaseIterable, Sendable {
    case microphone
    case speechRecognition
    case accessibility
    case inputMonitoring
}

public enum DiagnosticsEvent: Sendable, Equatable {
    case info(String)
    case error(String)
}

public protocol SpeechService: AnyObject {
    func startDictation() throws
    func stopDictation()
}

public protocol OnDeviceRecognitionConfigurableSpeechService: AnyObject {
    var supportsOnDeviceRecognition: Bool { get }
    var prefersOnDeviceRecognition: Bool { get }
    func setPrefersOnDeviceRecognition(_ isPreferred: Bool)
}

public protocol LanguageConfigurableSpeechService: AnyObject {
    var languageCode: String { get }
    func setLanguageCode(_ languageCode: String)
}

public protocol PartialTranscriptionStreamingService: AnyObject {
    var partialTranscriptHandler: ((String, Double) -> Void)? { get set }
}

public protocol ConfidenceMetadataStreamingService: AnyObject {
    var transcriptConfidenceHandler: ((String, Double, [TranscriptConfidenceSpan]) -> Void)? { get set }
}

public protocol AudioLevelStreamingSpeechService: AnyObject {
    var inputAudioLevelHandler: ((Double) -> Void)? { get set }
}

public protocol DictationStopTailCaptureConfigurableSpeechService: AnyObject {
    var stopTailCaptureDelayMs: Int { get }
}

public protocol RawAudioStoragePolicyReportingSpeechService: AnyObject {
    var storesRawAudioByDefault: Bool { get }
}

public protocol InsertionService: AnyObject {
    func insert(text: String) throws
}

public protocol TextExpansionInsertionService: AnyObject {
    func replaceRecentlyTypedText(
        triggerLength: Int,
        boundaryText: String?,
        replacementText: String,
        targetAppBundleId: String?,
        allowFallback: Bool
    ) throws
}

public protocol UndoableInsertionService: AnyObject {
    func undoLastInsertion(targetAppBundleId: String?) throws
}

public protocol TargetedInsertionService: AnyObject {
    func insert(text: String, targetAppBundleId: String?) throws
}

public protocol FallbackInsertionService: AnyObject {
    func insertUsingFallback(text: String, targetAppBundleId: String?) throws
    func copyToClipboard(text: String) throws
}

public protocol PermissionService: AnyObject {
    func status(for kind: PermissionKind) -> PermissionAuthorizationStatus
    @discardableResult
    func requestPermission(_ kind: PermissionKind) -> PermissionAuthorizationStatus
    func missingPermissions() -> [PermissionKind]
    func openSystemSettings(for kind: PermissionKind) -> Bool
}

public protocol DiagnosticsService: AnyObject {
    func log(_ event: DiagnosticsEvent)
    func recentRecords(limit: Int) -> [DiagnosticsRecord]
    func logFileURL() -> URL?
    @discardableResult
    func exportRecords() throws -> URL
    func clearRecords() throws
    @discardableResult
    func pruneExpiredRecords() throws -> Int
}

public protocol DiagnosticsRuntimeConfigurableService: AnyObject {
    var isLoggingEnabled: Bool { get }
    func setLoggingEnabled(_ isEnabled: Bool)
}

public protocol PerformanceSamplingService: AnyObject {
    func captureSample(timestampMs: Int64) -> RuntimeResourceSample
}

public protocol TextInputMonitorService: AnyObject {
    var textInputEventHandler: ((TextInputEvent) -> Void)? { get set }
    var isMonitoring: Bool { get }
    func startMonitoring() throws
    func stopMonitoring()
}

public protocol ConfigStore: AnyObject {
    var config: AppConfig { get set }
    func save() throws
}

public protocol TextExpanderStore: AnyObject {
    var snippets: [TextExpanderSnippet] { get set }
    func save() throws
}

public protocol SpokenSnippetStore: AnyObject {
    var snippets: [SpokenSnippet] { get set }
    func save() throws
}
