import Foundation

public enum FlowBootstrapError: Error, Equatable {
    case alreadyListening
    case notListening
    case insertionUnavailable
    case fallbackInsertionUnavailable
    case clipboardUnavailable
    case startUnavailable
}

extension FlowBootstrapError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .alreadyListening:
            return "Dictation session is already active."
        case .notListening:
            return "No active dictation session."
        case .insertionUnavailable:
            return "Insertion is currently unavailable."
        case .fallbackInsertionUnavailable:
            return "Fallback insertion is currently unavailable."
        case .clipboardUnavailable:
            return "Clipboard fallback is currently unavailable."
        case .startUnavailable:
            return "Speech service is unavailable."
        }
    }
}

public final class StubSpeechService:
    SpeechService,
    OnDeviceRecognitionConfigurableSpeechService,
    LanguageConfigurableSpeechService,
    PartialTranscriptionStreamingService
{
    private var isActive = false
    private let startShouldFail: Bool
    public let supportsOnDeviceRecognition: Bool
    public private(set) var prefersOnDeviceRecognition: Bool
    public private(set) var startCount = 0
    public private(set) var stopCount = 0
    public private(set) var preferenceUpdateCount = 0
    public private(set) var languageCode: String
    public private(set) var languageUpdateCount = 0
    public var partialTranscriptHandler: ((String, Double) -> Void)?

    public init(
        startShouldFail: Bool = false,
        supportsOnDeviceRecognition: Bool = true,
        prefersOnDeviceRecognition: Bool = true,
        languageCode: String = "en-US"
    ) {
        self.startShouldFail = startShouldFail
        self.supportsOnDeviceRecognition = supportsOnDeviceRecognition
        self.prefersOnDeviceRecognition = prefersOnDeviceRecognition
        self.languageCode = languageCode
    }

    public func startDictation() throws {
        guard !isActive else { throw FlowBootstrapError.alreadyListening }
        guard !startShouldFail else { throw FlowBootstrapError.startUnavailable }
        isActive = true
        startCount += 1
    }

    public func stopDictation() {
        guard isActive else { return }
        isActive = false
        stopCount += 1
    }

    public func setPrefersOnDeviceRecognition(_ isPreferred: Bool) {
        prefersOnDeviceRecognition = isPreferred
        preferenceUpdateCount += 1
    }

    public func setLanguageCode(_ languageCode: String) {
        self.languageCode = languageCode
        languageUpdateCount += 1
    }

    public func simulatePartialTranscript(text: String, stability: Double) {
        guard isActive else { return }
        partialTranscriptHandler?(text, stability)
    }
}

public final class StubInsertionService: InsertionService {
    public private(set) var insertedValues: [String] = []
    private let shouldFail: Bool

    public init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }

    public func insert(text: String) throws {
        guard !shouldFail else { throw FlowBootstrapError.insertionUnavailable }
        insertedValues.append(text)
    }
}

public final class StubFallbackInsertionService: FallbackInsertionService {
    public private(set) var fallbackInsertedValues: [String] = []
    public private(set) var copiedValues: [String] = []
    private let fallbackInsertShouldFail: Bool
    private let copyShouldFail: Bool

    public init(fallbackInsertShouldFail: Bool = false, copyShouldFail: Bool = false) {
        self.fallbackInsertShouldFail = fallbackInsertShouldFail
        self.copyShouldFail = copyShouldFail
    }

    public func insertUsingFallback(text: String, targetAppBundleId: String?) throws {
        guard !fallbackInsertShouldFail else { throw FlowBootstrapError.fallbackInsertionUnavailable }
        fallbackInsertedValues.append(text)
    }

    public func copyToClipboard(text: String) throws {
        guard !copyShouldFail else { throw FlowBootstrapError.clipboardUnavailable }
        copiedValues.append(text)
    }
}

public final class StubPermissionService: PermissionService {
    private var statuses: [PermissionKind: PermissionAuthorizationStatus]
    private let requestResponses: [PermissionKind: PermissionAuthorizationStatus]
    private let openSettingsShouldSucceed: Bool
    public private(set) var requestedKinds: [PermissionKind] = []
    public private(set) var openedSettingsKinds: [PermissionKind] = []

    public init(missing: [PermissionKind] = []) {
        var statuses = Dictionary(
            uniqueKeysWithValues: PermissionKind.allCases.map { ($0, PermissionAuthorizationStatus.authorized) }
        )
        for kind in missing {
            statuses[kind] = .denied
        }
        self.statuses = statuses
        self.requestResponses = [:]
        self.openSettingsShouldSucceed = true
    }

    public init(
        statuses: [PermissionKind: PermissionAuthorizationStatus],
        requestResponses: [PermissionKind: PermissionAuthorizationStatus] = [:],
        openSettingsShouldSucceed: Bool = true
    ) {
        var resolvedStatuses = Dictionary(
            uniqueKeysWithValues: PermissionKind.allCases.map { ($0, PermissionAuthorizationStatus.notDetermined) }
        )
        for (kind, status) in statuses {
            resolvedStatuses[kind] = status
        }
        self.statuses = resolvedStatuses
        self.requestResponses = requestResponses
        self.openSettingsShouldSucceed = openSettingsShouldSucceed
    }

    public func status(for kind: PermissionKind) -> PermissionAuthorizationStatus {
        statuses[kind] ?? .notDetermined
    }

    @discardableResult
    public func requestPermission(_ kind: PermissionKind) -> PermissionAuthorizationStatus {
        requestedKinds.append(kind)
        let next = requestResponses[kind] ?? .authorized
        statuses[kind] = next
        return next
    }

    public func missingPermissions() -> [PermissionKind] {
        PermissionKind.allCases.filter { status(for: $0) != .authorized }
    }

    public func openSystemSettings(for kind: PermissionKind) -> Bool {
        openedSettingsKinds.append(kind)
        return openSettingsShouldSucceed
    }

    public func setStatus(_ status: PermissionAuthorizationStatus, for kind: PermissionKind) {
        statuses[kind] = status
    }
}

public final class LocalDiagnosticsService: DiagnosticsService {
    public private(set) var events: [DiagnosticsEvent] = []

    public init() {}

    public func log(_ event: DiagnosticsEvent) {
        events.append(event)
    }
}

public final class InMemoryConfigStore: ConfigStore {
    public var config: AppConfig

    public init(config: AppConfig = .init()) {
        self.config = config
    }

    public func save() throws {
        // In-memory bootstrap store intentionally performs no IO.
    }
}
