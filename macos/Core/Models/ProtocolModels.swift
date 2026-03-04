import Foundation

public enum ProtocolVersion {
    public static let current = "1.0"
}

public enum DictationTriggerSource: String, Codable, Sendable {
    case hotkey
    case ui
}

public enum DictationStopReason: String, Codable, Sendable {
    case userRelease
    case userCancel
    case interruption
    case error
}

public enum InsertionMethod: String, Codable, Sendable {
    case accessibility
    case fallback
}

public enum ConfigUpdateSource: String, Codable, Sendable, Equatable {
    case settings
    case startup
    case migration
}

public struct ConfigPatch: Sendable, Equatable {
    public var appearanceMode: AppearanceMode?
    public var launchAtLoginEnabled: Bool?
    public var developerModeEnabled: Bool?
    public var languageCode: String?
    public var preferOnDeviceRecognition: Bool?
    public var performanceProfile: PerformanceProfile?
    public var holdToTalkEnabled: Bool?
    public var handsFreeModeEnabled: Bool?
    public var partialTranscriptionEnabled: Bool?
    public var adaptiveTriggerCoachingEnabled: Bool?
    public var confidenceHighlightingEnabled: Bool?
    public var finalTranscriptCommitEnabled: Bool?
    public var postInsertUndoEnabled: Bool?
    public var accessibilityInsertionEnabled: Bool?
    public var fallbackInsertionEnabled: Bool?
    public var quickEntryPanelEnabled: Bool?
    public var textExpanderEnabled: Bool?
    public var spokenSnippetsEnabled: Bool?
    public var enforceSingleSession: Bool?
    public var didCompletePermissionOnboarding: Bool?

    public init(
        appearanceMode: AppearanceMode? = nil,
        launchAtLoginEnabled: Bool? = nil,
        developerModeEnabled: Bool? = nil,
        languageCode: String? = nil,
        preferOnDeviceRecognition: Bool? = nil,
        performanceProfile: PerformanceProfile? = nil,
        holdToTalkEnabled: Bool? = nil,
        handsFreeModeEnabled: Bool? = nil,
        partialTranscriptionEnabled: Bool? = nil,
        adaptiveTriggerCoachingEnabled: Bool? = nil,
        confidenceHighlightingEnabled: Bool? = nil,
        finalTranscriptCommitEnabled: Bool? = nil,
        postInsertUndoEnabled: Bool? = nil,
        accessibilityInsertionEnabled: Bool? = nil,
        fallbackInsertionEnabled: Bool? = nil,
        quickEntryPanelEnabled: Bool? = nil,
        textExpanderEnabled: Bool? = nil,
        spokenSnippetsEnabled: Bool? = nil,
        enforceSingleSession: Bool? = nil,
        didCompletePermissionOnboarding: Bool? = nil
    ) {
        self.appearanceMode = appearanceMode
        self.launchAtLoginEnabled = launchAtLoginEnabled
        self.developerModeEnabled = developerModeEnabled
        self.languageCode = languageCode
        self.preferOnDeviceRecognition = preferOnDeviceRecognition
        self.performanceProfile = performanceProfile
        self.holdToTalkEnabled = holdToTalkEnabled
        self.handsFreeModeEnabled = handsFreeModeEnabled
        self.partialTranscriptionEnabled = partialTranscriptionEnabled
        self.adaptiveTriggerCoachingEnabled = adaptiveTriggerCoachingEnabled
        self.confidenceHighlightingEnabled = confidenceHighlightingEnabled
        self.finalTranscriptCommitEnabled = finalTranscriptCommitEnabled
        self.postInsertUndoEnabled = postInsertUndoEnabled
        self.accessibilityInsertionEnabled = accessibilityInsertionEnabled
        self.fallbackInsertionEnabled = fallbackInsertionEnabled
        self.quickEntryPanelEnabled = quickEntryPanelEnabled
        self.textExpanderEnabled = textExpanderEnabled
        self.spokenSnippetsEnabled = spokenSnippetsEnabled
        self.enforceSingleSession = enforceSingleSession
        self.didCompletePermissionOnboarding = didCompletePermissionOnboarding
    }
}

public struct ConfigUpdateCommand: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var patch: ConfigPatch
    public var source: ConfigUpdateSource

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        patch: ConfigPatch,
        source: ConfigUpdateSource
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.patch = patch
        self.source = source
    }
}

public struct DictationStartCommand: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var triggerSource: DictationTriggerSource
    public var targetAppBundleId: String?

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        triggerSource: DictationTriggerSource,
        targetAppBundleId: String? = nil
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.triggerSource = triggerSource
        self.targetAppBundleId = targetAppBundleId
    }
}

public struct DictationStopCommand: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var reason: DictationStopReason

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        reason: DictationStopReason
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.reason = reason
    }
}

public struct ProtocolConfidenceSpan: Sendable, Equatable, Codable {
    public var location: Int
    public var length: Int
    public var confidence: Double

    public init(location: Int, length: Int, confidence: Double) {
        self.location = location
        self.length = length
        self.confidence = confidence
    }
}

public struct TranscriptFinalEvent: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var text: String
    public var confidence: Double?
    public var lowConfidenceSpans: [ProtocolConfidenceSpan]?
    public var durationMs: Int

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        text: String,
        confidence: Double? = nil,
        lowConfidenceSpans: [ProtocolConfidenceSpan]? = nil,
        durationMs: Int = 0
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.text = text
        self.confidence = confidence
        self.lowConfidenceSpans = lowConfidenceSpans
        self.durationMs = durationMs
    }
}

public struct TranscriptPartialEvent: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var text: String
    public var stability: Double
    public var lowConfidenceSpans: [ProtocolConfidenceSpan]?

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        text: String,
        stability: Double,
        lowConfidenceSpans: [ProtocolConfidenceSpan]? = nil
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.text = text
        self.stability = stability
        self.lowConfidenceSpans = lowConfidenceSpans
    }
}

public struct InsertionResultEvent: Sendable, Equatable {
    public var sessionId: UUID
    public var timestampMs: Int64
    public var version: String
    public var success: Bool
    public var method: InsertionMethod
    public var targetAppBundleId: String?
    public var errorCode: String?

    public init(
        sessionId: UUID,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        success: Bool,
        method: InsertionMethod = .accessibility,
        targetAppBundleId: String? = nil,
        errorCode: String? = nil
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.success = success
        self.method = method
        self.targetAppBundleId = targetAppBundleId
        self.errorCode = errorCode
    }
}

public struct ErrorEvent: Sendable, Equatable {
    public var sessionId: UUID?
    public var timestampMs: Int64
    public var version: String
    public var code: String
    public var message: String
    public var recoverable: Bool
    public var recommendedAction: String?

    public init(
        sessionId: UUID?,
        timestampMs: Int64,
        version: String = ProtocolVersion.current,
        code: String,
        message: String,
        recoverable: Bool,
        recommendedAction: String? = nil
    ) {
        self.sessionId = sessionId
        self.timestampMs = timestampMs
        self.version = version
        self.code = code
        self.message = message
        self.recoverable = recoverable
        self.recommendedAction = recommendedAction
    }
}

public enum FlowCommand: Sendable, Equatable {
    case dictationStart(DictationStartCommand)
    case dictationStop(DictationStopCommand)
    case configUpdate(ConfigUpdateCommand)
}

public enum FlowEvent: Sendable, Equatable {
    case transcriptPartial(TranscriptPartialEvent)
    case transcriptFinal(TranscriptFinalEvent)
    case insertionResult(InsertionResultEvent)
    case error(ErrorEvent)
}

public enum SessionLifecycleState: Sendable, Equatable {
    case idle
    case listening(sessionId: UUID)
    case completed(sessionId: UUID)
    case failed(sessionId: UUID?)
}
