import Foundation

public struct AppConfig: Codable, Equatable, Sendable {
    public var appearanceMode: AppearanceMode
    public var launchAtLoginEnabled: Bool
    public var developerModeEnabled: Bool
    public var languageCode: String
    public var preferOnDeviceRecognition: Bool
    public var performanceProfile: PerformanceProfile
    public var holdToTalkEnabled: Bool
    public var handsFreeModeEnabled: Bool
    public var partialTranscriptionEnabled: Bool
    public var adaptiveTriggerCoachingEnabled: Bool
    public var confidenceHighlightingEnabled: Bool
    public var finalTranscriptCommitEnabled: Bool
    public var postInsertUndoEnabled: Bool
    public var accessibilityInsertionEnabled: Bool
    public var fallbackInsertionEnabled: Bool
    public var quickEntryPanelEnabled: Bool
    public var textExpanderEnabled: Bool
    public var spokenSnippetsEnabled: Bool
    public var enforceSingleSession: Bool
    public var didCompletePermissionOnboarding: Bool

    public init(
        appearanceMode: AppearanceMode = .system,
        launchAtLoginEnabled: Bool = false,
        developerModeEnabled: Bool = false,
        languageCode: String = "en-US",
        preferOnDeviceRecognition: Bool = true,
        performanceProfile: PerformanceProfile = .balanced,
        holdToTalkEnabled: Bool = true,
        handsFreeModeEnabled: Bool = false,
        partialTranscriptionEnabled: Bool = true,
        adaptiveTriggerCoachingEnabled: Bool = true,
        confidenceHighlightingEnabled: Bool = true,
        finalTranscriptCommitEnabled: Bool = true,
        postInsertUndoEnabled: Bool = true,
        accessibilityInsertionEnabled: Bool = true,
        fallbackInsertionEnabled: Bool = true,
        quickEntryPanelEnabled: Bool = true,
        textExpanderEnabled: Bool = false,
        spokenSnippetsEnabled: Bool = true,
        enforceSingleSession: Bool = true,
        didCompletePermissionOnboarding: Bool = false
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

    private enum CodingKeys: String, CodingKey {
        case appearanceMode
        case launchAtLoginEnabled
        case developerModeEnabled
        case languageCode
        case preferOnDeviceRecognition
        case performanceProfile
        case holdToTalkEnabled
        case handsFreeModeEnabled
        case partialTranscriptionEnabled
        case adaptiveTriggerCoachingEnabled
        case confidenceHighlightingEnabled
        case finalTranscriptCommitEnabled
        case postInsertUndoEnabled
        case accessibilityInsertionEnabled
        case fallbackInsertionEnabled
        case quickEntryPanelEnabled
        case textExpanderEnabled
        case spokenSnippetsEnabled
        case enforceSingleSession
        case didCompletePermissionOnboarding
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        self.appearanceMode = try container.decodeIfPresent(AppearanceMode.self, forKey: .appearanceMode) ?? .system
        self.launchAtLoginEnabled = try container.decodeIfPresent(Bool.self, forKey: .launchAtLoginEnabled) ?? false
        self.developerModeEnabled = try container.decodeIfPresent(Bool.self, forKey: .developerModeEnabled) ?? false
        self.languageCode = try container.decodeIfPresent(String.self, forKey: .languageCode) ?? "en-US"
        self.preferOnDeviceRecognition =
            try container.decodeIfPresent(Bool.self, forKey: .preferOnDeviceRecognition) ?? true
        self.performanceProfile =
            try container.decodeIfPresent(PerformanceProfile.self, forKey: .performanceProfile) ?? .balanced
        self.holdToTalkEnabled = try container.decodeIfPresent(Bool.self, forKey: .holdToTalkEnabled) ?? true
        self.handsFreeModeEnabled = try container.decodeIfPresent(Bool.self, forKey: .handsFreeModeEnabled) ?? false
        self.partialTranscriptionEnabled =
            try container.decodeIfPresent(Bool.self, forKey: .partialTranscriptionEnabled) ?? true
        self.adaptiveTriggerCoachingEnabled =
            try container.decodeIfPresent(Bool.self, forKey: .adaptiveTriggerCoachingEnabled) ?? true
        self.confidenceHighlightingEnabled =
            try container.decodeIfPresent(Bool.self, forKey: .confidenceHighlightingEnabled) ?? true
        self.finalTranscriptCommitEnabled =
            try container.decodeIfPresent(Bool.self, forKey: .finalTranscriptCommitEnabled) ?? true
        self.postInsertUndoEnabled = try container.decodeIfPresent(Bool.self, forKey: .postInsertUndoEnabled) ?? true
        self.accessibilityInsertionEnabled =
            try container.decodeIfPresent(Bool.self, forKey: .accessibilityInsertionEnabled) ?? true
        self.fallbackInsertionEnabled = try container.decodeIfPresent(Bool.self, forKey: .fallbackInsertionEnabled) ?? true
        self.quickEntryPanelEnabled = try container.decodeIfPresent(Bool.self, forKey: .quickEntryPanelEnabled) ?? true
        self.textExpanderEnabled = try container.decodeIfPresent(Bool.self, forKey: .textExpanderEnabled) ?? false
        self.spokenSnippetsEnabled = try container.decodeIfPresent(Bool.self, forKey: .spokenSnippetsEnabled) ?? true
        self.enforceSingleSession = try container.decodeIfPresent(Bool.self, forKey: .enforceSingleSession) ?? true
        self.didCompletePermissionOnboarding =
            try container.decodeIfPresent(Bool.self, forKey: .didCompletePermissionOnboarding) ?? false
    }
}
