import Combine
import Foundation

public final class AppContainer: ObservableObject {
    @Published public private(set) var isListening = false
    @Published public private(set) var lastTranscript = ""
    @Published public private(set) var lastError: String?
    @Published public private(set) var appearanceMode: AppearanceMode
    @Published public private(set) var launchAtLoginEnabled: Bool
    @Published public private(set) var developerModeEnabled: Bool
    @Published public private(set) var languageCode: String
    @Published public private(set) var settingsPersistenceState: SettingsPersistenceState = .idle
    @Published public private(set) var settingsPersistenceMessage: String?
    @Published public private(set) var settingsUpdateCount = 0
    @Published public private(set) var preferOnDeviceRecognition: Bool
    @Published public private(set) var performanceProfile: PerformanceProfile
    @Published public private(set) var performanceBaselineState: PerformanceBaselineState = .idle
    @Published public private(set) var performanceStatusMessage: String?
    @Published public private(set) var performanceLastCPUPercent: Double?
    @Published public private(set) var performanceLastMemoryMB: Double?
    @Published public private(set) var performanceFirstPartialP50Ms: Int?
    @Published public private(set) var performanceFirstPartialP95Ms: Int?
    @Published public private(set) var performanceOverBudgetReasons: [String] = []
    @Published public private(set) var performanceRefreshCount = 0
    @Published public private(set) var onDeviceRecognitionStatus: OnDeviceRecognitionStatus = .preferredAndAvailable
    @Published public private(set) var onDeviceRecognitionMessage: String?
    @Published public private(set) var holdToTalkEnabled: Bool
    @Published public private(set) var handsFreeModeEnabled: Bool
    @Published public private(set) var handsFreeModeState: HandsFreeModeState = .disabled
    @Published public private(set) var handsFreeModeMessage: String?
    @Published public private(set) var handsFreeModeToggleCount = 0
    @Published public private(set) var partialTranscriptionEnabled: Bool
    @Published public private(set) var adaptiveTriggerCoachingEnabled: Bool
    @Published public private(set) var adaptiveTriggerCoachingState: AdaptiveTriggerCoachingState = .monitoring
    @Published public private(set) var adaptiveTriggerCoachingMessage: String?
    @Published public private(set) var adaptiveTriggerCoachingTip: AdaptiveTriggerCoachingTip?
    @Published public private(set) var adaptiveTriggerShortFailureStreak = 0
    @Published public private(set) var adaptiveTriggerTipDisplayCount = 0
    @Published public private(set) var confidenceHighlightingEnabled: Bool
    @Published public private(set) var confidenceHighlightingState: ConfidenceHighlightingState = .idle
    @Published public private(set) var confidenceHighlightingMessage: String?
    @Published public private(set) var partialTranscriptConfidenceSpans: [TranscriptConfidenceSpan] = []
    @Published public private(set) var lastTranscriptConfidenceSpans: [TranscriptConfidenceSpan] = []
    @Published public private(set) var finalTranscriptCommitEnabled: Bool
    @Published public private(set) var postInsertUndoEnabled: Bool
    @Published public private(set) var postInsertUndoState: PostInsertUndoState = .idle
    @Published public private(set) var postInsertUndoMessage: String?
    @Published public private(set) var postInsertUndoRemainingMs: Int?
    @Published public private(set) var postInsertUndoCount = 0
    @Published public private(set) var postInsertUndoLastText = ""
    @Published public private(set) var quickEntryPanelEnabled: Bool
    @Published public private(set) var quickEntryPanelState: QuickEntryPanelState = .hidden
    @Published public private(set) var quickEntryActionState: QuickEntryActionState = .idle
    @Published public private(set) var quickEntryStatusMessage: String?
    @Published public private(set) var quickEntryDraftText = ""
    @Published public private(set) var quickEntryLastCommittedText = ""
    @Published public private(set) var quickEntryOpenCount = 0
    @Published public private(set) var quickEntryInsertCount = 0
    @Published public private(set) var textExpanderEnabled: Bool
    @Published public private(set) var textExpanderRuntimeState: TextExpanderRuntimeState = .disabled
    @Published public private(set) var textExpanderStatusMessage: String?
    @Published public private(set) var textExpanderSnippets: [TextExpanderSnippet] = []
    @Published public private(set) var textExpanderMonitorEventCount = 0
    @Published public private(set) var textExpanderMatchCount = 0
    @Published public private(set) var textExpanderSkipCount = 0
    @Published public private(set) var textExpanderExpansionCount = 0
    @Published public private(set) var textExpanderLastExpansionLatencyMs: Int?
    @Published public private(set) var textExpanderLastExpandedTrigger: String?
    @Published public private(set) var spokenSnippetsEnabled: Bool
    @Published public private(set) var spokenSnippets: [SpokenSnippet] = []
    @Published public private(set) var spokenSnippetStatusMessage: String?
    @Published public private(set) var spokenSnippetExpansionCount = 0
    @Published public private(set) var spokenSnippetLastExpansionLatencyMs: Int?
    @Published public private(set) var spokenSnippetLastMatchedTriggers: [String] = []
    @Published public private(set) var accessibilityInsertionEnabled: Bool
    @Published public private(set) var fallbackInsertionEnabled: Bool
    @Published public private(set) var insertionState: InsertionExecutionState = .idle
    @Published public private(set) var insertionStatusMessage: String?
    @Published public private(set) var insertionAttemptCount = 0
    @Published public private(set) var lastInsertionMethod: InsertionMethod?
    @Published public private(set) var lastInsertionTargetAppBundleId: String?
    @Published public private(set) var lastInsertedText = ""
    @Published public private(set) var fallbackInsertionState: FallbackInsertionState = .idle
    @Published public private(set) var fallbackStatusMessage: String?
    @Published public private(set) var fallbackBufferText: String?
    @Published public private(set) var fallbackInsertCount = 0
    @Published public private(set) var fallbackCopyCount = 0
    @Published public private(set) var isHoldToTalkActive = false
    @Published public private(set) var isHoldToTalkFinalizingWaveformVisible = false
    @Published public private(set) var lastHoldToTalkDurationMs: Int?
    @Published public private(set) var inputAudioLevel = 0.0
    @Published public private(set) var waveformSamples: [Double] = Array(repeating: 0.1, count: 11)
    @Published public private(set) var partialTranscript = ""
    @Published public private(set) var partialTranscriptStability: Double?
    @Published public private(set) var partialUpdateCount = 0
    @Published public private(set) var firstPartialLatencyMs: Int?
    @Published public private(set) var finalTranscriptCommitState: FinalTranscriptCommitState = .idle
    @Published public private(set) var finalTranscriptCommitMessage: String?
    @Published public private(set) var recentTranscriptSnippets: [TranscriptSnippet] = []
    @Published public private(set) var recentSnippetActionState: MenuBarSnippetActionState = .idle
    @Published public private(set) var recentSnippetActionMessage: String?
    @Published public private(set) var recentSnippetCopyCount = 0
    @Published public private(set) var lastCopiedSnippetId: UUID?
    @Published public private(set) var sessionState: SessionLifecycleState = .idle
    @Published public private(set) var activeSessionId: UUID?
    @Published public private(set) var lastCompletedSessionId: UUID?
    @Published public private(set) var recentCommands: [FlowCommand] = []
    @Published public private(set) var recentEvents: [FlowEvent] = []
    @Published public private(set) var currentErrorEvent: ErrorEvent?
    @Published public private(set) var errorHistory: [ErrorEvent] = []
    @Published public private(set) var permissionStatuses: [PermissionKind: PermissionAuthorizationStatus] = [:]
    @Published public private(set) var missingPermissions: [PermissionKind] = []
    @Published public private(set) var permissionOnboardingState: PermissionOnboardingState = .onboarding
    @Published public private(set) var permissionRecoveryMessage: String?
    @Published public private(set) var diagnosticsOperationState: DiagnosticsOperationState = .idle
    @Published public private(set) var diagnosticsStatusMessage: String?
    @Published public private(set) var diagnosticsRecords: [DiagnosticsRecord] = []
    @Published public private(set) var diagnosticsLogFilePath: String?
    @Published public private(set) var diagnosticsLastExportPath: String?
    @Published public private(set) var privacyRetentionState: PrivacyRetentionState = .idle
    @Published public private(set) var privacyRetentionMessage: String?
    @Published public private(set) var rawAudioStorageStatus: RawAudioStorageStatus = .unsupported
    @Published public private(set) var rawAudioStorageMessage: String?
    @Published public private(set) var lastSnippetPruneCount = 0
    @Published public private(set) var lastDiagnosticsPruneCount = 0

    public let speechService: SpeechService
    public let insertionService: InsertionService
    public let fallbackInsertionService: FallbackInsertionService
    public let permissionService: PermissionService
    public let diagnosticsService: DiagnosticsService
    public let performanceSamplingService: PerformanceSamplingService
    public let configStore: ConfigStore
    public let textInputMonitorService: TextInputMonitorService
    public let textExpanderStore: TextExpanderStore
    public let textExpansionEngine: TextExpansionEngine
    public let spokenSnippetStore: SpokenSnippetStore
    public let spokenSnippetExpansionEngine: SpokenSnippetExpansionEngine
    private let maxProtocolHistory = 50
    private let maxErrorHistory = 50
    private let maxRecentSnippetHistory = 3
    private let maxLatencyHistory = 60
    private let maxTextExpanderInputBufferLength = 128
    private let snippetRetentionWindowMs: Int64 = 86_400_000
    private let postInsertUndoWindowMs: Int64 = 5_000
    private let textExpanderRecursionSuppressWindowMs: Int64 = 220
    private static let starterTextExpanderSnippets: [(trigger: String, replacement: String)] = [
        (":date", "{{date}}"),
        (":time", "{{time}}"),
        (":datetime", "{{datetime}}"),
        (":hello", "hello {{args}}"),
    ]
    private static let textExpanderDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }()
    private static let textExpanderTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "HH:mm"
        return formatter
    }()
    private static let textExpanderDateTimeFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd HH:mm"
        return formatter
    }()
    private static let textExpanderPositionalArgumentRegex: NSRegularExpression = {
        try! NSRegularExpression(pattern: #"\{\{arg(\d+)\}\}"#)
    }()
    private let adaptiveTriggerRules = AdaptiveTriggerCoachingRuleSet.v1
    private let confidenceSpanMinStability = 0.9
    private let performanceBudget = PerformanceBudget.v1
    private let waveformSampleCount = 11
    private let waveformIdleLevel = 0.1
    private let waveformPublishMinIntervalMs: Int64 = 56
    private let waveformLevelPublishMinDelta = 0.02
    private let waveformSamplePublishMinDelta = 0.03
    private let minimumUserReleaseTailCaptureDelayMs = 260
    private let maximumUserReleaseTailCaptureDelayMs = 420
    private let highInputTailCaptureThreshold = 0.12
    private let highInputTailCaptureBonusMs = 120
    private let trailingWordTailCaptureBonusMs = 40
    private let holdToTalkFinalizingMinimumVisibleMs: Int64 = 320
    private let dictationRequiredPermissions: Set<PermissionKind> = [
        .microphone,
        .speechRecognition,
        .accessibility,
    ]
    private var holdToTalkStartedAtMs: Int64?
    private var holdToTalkFinalizingStartedAtMs: Int64?
    private var dictationStartedAtMs: Int64?
    private var activeTargetAppBundleId: String?
    private var pendingHoldToTalkStopWorkItem: DispatchWorkItem?
    private var pendingHoldToTalkFinalizingHideWorkItem: DispatchWorkItem?
    private var fallbackTargetAppBundleId: String?
    private var textExpanderInputBuffer = ""
    private var textExpanderBufferedBoundaryContext: String?
    private var textExpanderTriggerStartCharacters = Set<Character>()
    private var textExpanderSuppressedUntilMs: Int64 = 0
    private var textExpanderLastObservedAppBundleId: String?
    private var lastWaveformPublishAtMs: Int64 = 0
    private var postInsertUndoExpiresAtMs: Int64?
    private var postInsertUndoTargetAppBundleId: String?
    private var lastTranscriptConfidenceValue: Double?
    private var firstPartialLatencyHistoryMs: [Int] = []
    private var finalizedSessionIds = Set<UUID>()
    private var finalizedSessionOrder: [UUID] = []
    private var throttledDiagnosticsLogTimestampMsByKey: [String: Int64] = [:]
    private let autoFallbackOnInsertionFailure: Bool
    private let timestampProvider: () -> Int64

    public init(
        speechService: SpeechService = StubSpeechService(),
        insertionService: InsertionService = StubInsertionService(),
        fallbackInsertionService: FallbackInsertionService = StubFallbackInsertionService(),
        permissionService: PermissionService = StubPermissionService(),
        diagnosticsService: DiagnosticsService = LocalDiagnosticsService(),
        performanceSamplingService: PerformanceSamplingService = NativePerformanceSamplingService(),
        configStore: ConfigStore = InMemoryConfigStore(),
        textInputMonitorService: TextInputMonitorService = StubTextInputMonitorService(),
        textExpanderStore: TextExpanderStore = InMemoryTextExpanderStore(),
        textExpansionEngine: TextExpansionEngine = TextExpansionEngine(),
        spokenSnippetStore: SpokenSnippetStore = InMemorySpokenSnippetStore(),
        spokenSnippetExpansionEngine: SpokenSnippetExpansionEngine = SpokenSnippetExpansionEngine(),
        autoFallbackOnInsertionFailure: Bool = false,
        timestampProvider: @escaping () -> Int64 = {
            Int64(Date().timeIntervalSince1970 * 1000)
        }
    ) {
        self.speechService = speechService
        self.insertionService = insertionService
        self.fallbackInsertionService = fallbackInsertionService
        self.permissionService = permissionService
        self.diagnosticsService = diagnosticsService
        self.performanceSamplingService = performanceSamplingService
        self.configStore = configStore
        self.textInputMonitorService = textInputMonitorService
        self.textExpanderStore = textExpanderStore
        self.textExpansionEngine = textExpansionEngine
        self.spokenSnippetStore = spokenSnippetStore
        self.spokenSnippetExpansionEngine = spokenSnippetExpansionEngine
        self.autoFallbackOnInsertionFailure = autoFallbackOnInsertionFailure
        self.timestampProvider = timestampProvider
        self.appearanceMode = Self.normalizedAppearanceMode(configStore.config.appearanceMode)
        self.launchAtLoginEnabled = configStore.config.launchAtLoginEnabled
        self.developerModeEnabled = configStore.config.developerModeEnabled
        self.languageCode = configStore.config.languageCode
        self.preferOnDeviceRecognition = configStore.config.preferOnDeviceRecognition
        self.performanceProfile = configStore.config.performanceProfile
        self.holdToTalkEnabled = configStore.config.holdToTalkEnabled
        self.handsFreeModeEnabled = configStore.config.handsFreeModeEnabled
        self.partialTranscriptionEnabled = configStore.config.partialTranscriptionEnabled
        self.adaptiveTriggerCoachingEnabled = configStore.config.adaptiveTriggerCoachingEnabled
        self.confidenceHighlightingEnabled = configStore.config.confidenceHighlightingEnabled
        self.finalTranscriptCommitEnabled = configStore.config.finalTranscriptCommitEnabled
        self.postInsertUndoEnabled = configStore.config.postInsertUndoEnabled
        self.quickEntryPanelEnabled = configStore.config.quickEntryPanelEnabled
        self.textExpanderEnabled = configStore.config.textExpanderEnabled
        self.textExpanderSnippets = textExpanderStore.snippets.sorted(by: Self.snippetSortOrder)
        self.spokenSnippetsEnabled = configStore.config.spokenSnippetsEnabled
        self.spokenSnippets = spokenSnippetStore.snippets.sorted(by: Self.spokenSnippetSortOrder)
        self.accessibilityInsertionEnabled = configStore.config.accessibilityInsertionEnabled
        self.fallbackInsertionEnabled = configStore.config.fallbackInsertionEnabled

        if configStore.config.appearanceMode == .system {
            var migratedConfig = configStore.config
            migratedConfig.appearanceMode = .dark
            configStore.config = migratedConfig
            try? configStore.save()
        }

        if let confidenceStreaming = speechService as? ConfidenceMetadataStreamingService {
            confidenceStreaming.transcriptConfidenceHandler = { [weak self] text, stability, spans in
                self?.handlePartialTranscript(text, stability: stability, confidenceSpans: spans)
            }
        } else if let streamingService = speechService as? PartialTranscriptionStreamingService {
            streamingService.partialTranscriptHandler = { [weak self] text, stability in
                self?.handlePartialTranscript(text, stability: stability, confidenceSpans: nil)
            }
        }
        if let audioLevelStreaming = speechService as? AudioLevelStreamingSpeechService {
            audioLevelStreaming.inputAudioLevelHandler = { [weak self] level in
                self?.handleInputAudioLevel(level)
            }
        }
        self.textInputMonitorService.textInputEventHandler = { [weak self] event in
            self?.handleTextInputEvent(event)
        }
        seedStarterTextExpanderSnippetsIfNeeded()

        if handsFreeModeEnabled {
            handsFreeModeState = .ready
            handsFreeModeMessage = "Hands-free mode is ready. Press the trigger once to start."
        } else {
            handsFreeModeState = .disabled
            handsFreeModeMessage = "Hands-free mode is disabled."
        }

        if adaptiveTriggerCoachingEnabled {
            adaptiveTriggerCoachingState = .monitoring
            adaptiveTriggerCoachingMessage = "Monitoring short trigger sessions."
        } else {
            adaptiveTriggerCoachingState = .disabled
            adaptiveTriggerCoachingMessage = "Adaptive trigger coaching is disabled."
        }

        confidenceHighlightingState = confidenceHighlightingEnabled ? .idle : .disabled
        if !confidenceHighlightingEnabled {
            confidenceHighlightingMessage = "Confidence-based highlighting is disabled."
        }

        configureDiagnosticsMode(refreshSnapshotOnEnable: false)
        refreshPermissionState()
        applySpeechLanguagePreference()
        applyOnDeviceRecognitionPreference()
        pruneExpiredTranscriptSnippets()
        if diagnosticsCollectionEnabled {
            refreshDiagnosticsSnapshotInternal(reportFailure: false, successMessage: nil)
        }
        runPrivacyRetentionMaintenanceInternal(reportFailure: false, successMessageOverride: nil)
        refreshPerformanceBaselineInternal(silentSuccess: true)
        refreshPostInsertUndoState()
        resetWaveformState()
        refreshTextExpanderRuntimeState()
        refreshSpokenSnippetStatusMessage()
    }

    deinit {
        pendingHoldToTalkFinalizingHideWorkItem?.cancel()
        textInputMonitorService.stopMonitoring()
    }

    public func startDictation(
        triggerSource: DictationTriggerSource = .ui,
        targetAppBundleId: String? = nil
    ) {
        refreshPermissionState()
        let missing = missingPermissions
        guard missing.isEmpty else {
            let missingSummary = missing.map(\.rawValue).joined(separator: ", ")
            setError(
                "Missing permissions: \(missingSummary)",
                sessionId: activeSessionId,
                code: "permissions_missing",
                recoverable: true,
                recommendedAction: "Grant the missing permissions in System Settings."
            )
            if let blocked = firstBlockedPermission(in: missing) {
                permissionOnboardingState = .recoveryRequired(kind: blocked)
                permissionRecoveryMessage = recoveryMessage(for: blocked)
            } else {
                permissionOnboardingState = .onboarding
                permissionRecoveryMessage = nil
            }
            return
        }

        applySpeechLanguagePreference()
        applyOnDeviceRecognitionPreference()

        if configStore.config.enforceSingleSession, let currentSessionId = activeSessionId {
            setError(
                "Dictation is already active. Stop the current session before starting another.",
                sessionId: currentSessionId,
                code: "session_already_active",
                recoverable: true,
                recommendedAction: "Stop dictation, then start a new session."
            )
            return
        }

        let sessionId = UUID()
        let startCommand = DictationStartCommand(
            sessionId: sessionId,
            timestampMs: currentTimestampMs(),
            triggerSource: triggerSource,
            targetAppBundleId: targetAppBundleId
        )
        appendCommand(.dictationStart(startCommand))
        activeTargetAppBundleId = nil
        hideHoldToTalkFinalizingWaveform(immediately: true)
        resetWaveformState()

        do {
            try speechService.startDictation()
            activeSessionId = sessionId
            activeTargetAppBundleId = targetAppBundleId
            isListening = true
            sessionState = .listening(sessionId: sessionId)
            dictationStartedAtMs = currentTimestampMs()
            refreshTextExpanderRuntimeState()
            clearPartialTranscriptState(resetLatency: true)
            if adaptiveTriggerCoachingEnabled, adaptiveTriggerCoachingState != .tipAvailable {
                adaptiveTriggerCoachingState = .monitoring
                adaptiveTriggerCoachingMessage = "Monitoring short trigger sessions."
            } else if !adaptiveTriggerCoachingEnabled {
                adaptiveTriggerCoachingState = .disabled
                adaptiveTriggerCoachingMessage = "Adaptive trigger coaching is disabled."
            }
            if confidenceHighlightingEnabled {
                confidenceHighlightingState = .active
                confidenceHighlightingMessage = "Listening for low-confidence words..."
            } else {
                confidenceHighlightingState = .disabled
                confidenceHighlightingMessage = "Confidence-based highlighting is disabled."
            }
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = nil
            insertionState = .idle
            insertionStatusMessage = nil
            clearFallbackBuffer(reason: "dictation started")
            pruneExpiredTranscriptSnippets()
            lastError = nil
            currentErrorEvent = nil
            diagnosticsService.log(.info("dictation.start:\(sessionId.uuidString)"))
            refreshPerformanceBaselineInternal(silentSuccess: true)
        } catch {
            resetWaveformState()
            setError(
                "Unable to start dictation: \(error.localizedDescription)",
                sessionId: sessionId,
                code: "dictation_start_failed",
                recoverable: true,
                recommendedAction: "Try again after confirming microphone and speech services."
            )
            if handsFreeModeEnabled && !isHoldToTalkActive {
                handsFreeModeState = .failed
                handsFreeModeMessage = "Unable to start hands-free dictation."
            }
            refreshTextExpanderRuntimeState()
        }
    }

    public func beginHoldToTalk(
        triggerSource: DictationTriggerSource = .ui,
        targetAppBundleId: String? = nil
    ) {
        guard holdToTalkEnabled else {
            setError(
                "Hold-to-talk is disabled. Enable it in Dictation settings.",
                sessionId: nil,
                code: FlowErrorCode.holdToTalkDisabled.rawValue,
                recoverable: true,
                recommendedAction: "Enable hold-to-talk in settings."
            )
            return
        }

        guard !isHoldToTalkActive else { return }
        guard !isListening else { return }

        isHoldToTalkActive = true
        hideHoldToTalkFinalizingWaveform(immediately: true)
        pendingHoldToTalkStopWorkItem?.cancel()
        pendingHoldToTalkStopWorkItem = nil
        holdToTalkStartedAtMs = currentTimestampMs()
        lastHoldToTalkDurationMs = nil

        startDictation(triggerSource: triggerSource, targetAppBundleId: targetAppBundleId)
        if !isListening {
            isHoldToTalkActive = false
            holdToTalkStartedAtMs = nil
            hideHoldToTalkFinalizingWaveform(immediately: true)
        }
    }

    public func endHoldToTalk(reason: DictationStopReason = .userRelease) {
        guard isHoldToTalkActive else { return }

        isHoldToTalkActive = false
        if let startedAt = holdToTalkStartedAtMs {
            lastHoldToTalkDurationMs = Int(max(0, currentTimestampMs() - startedAt))
        }
        holdToTalkStartedAtMs = nil

        guard isListening else { return }
        if reason == .userRelease {
            showHoldToTalkFinalizingWaveform()
        } else {
            hideHoldToTalkFinalizingWaveform(immediately: true)
        }
        if reason == .userRelease,
            let captureConfig = speechService as? DictationStopTailCaptureConfigurableSpeechService,
            captureConfig.stopTailCaptureDelayMs > 0
        {
            let holdStopDelayMs = userReleaseTailCaptureDelayMs(baseDelayMs: captureConfig.stopTailCaptureDelayMs)
            pendingHoldToTalkStopWorkItem?.cancel()
            let workItem = DispatchWorkItem { [weak self] in
                guard let self else { return }
                self.pendingHoldToTalkStopWorkItem = nil
                guard self.isListening else { return }
                self.stopDictation(reason: reason)
            }
            pendingHoldToTalkStopWorkItem = workItem
            DispatchQueue.main.asyncAfter(
                deadline: .now() + .milliseconds(holdStopDelayMs),
                execute: workItem
            )
            diagnosticsService.log(.info("dictation.stop.tail_capture_delay_ms=\(holdStopDelayMs)"))
            return
        }
        stopDictation(reason: reason)
    }

    public func toggleHandsFreeDictation(
        triggerSource: DictationTriggerSource = .ui,
        targetAppBundleId: String? = nil
    ) {
        guard handsFreeModeEnabled else {
            handsFreeModeState = .failed
            handsFreeModeMessage = "Hands-free mode is disabled. Enable it in Dictation settings."
            setError(
                "Hands-free mode is disabled. Enable it in Dictation settings.",
                sessionId: activeSessionId,
                code: FlowErrorCode.handsFreeModeDisabled.rawValue,
                recoverable: true,
                recommendedAction: "Enable hands-free mode in settings."
            )
            return
        }

        handsFreeModeToggleCount += 1
        if isListening {
            stopHandsFreeDictation(reason: .userRelease)
        } else {
            startHandsFreeDictation(
                triggerSource: triggerSource,
                targetAppBundleId: targetAppBundleId
            )
        }
    }

    public func startHandsFreeDictation(
        triggerSource: DictationTriggerSource = .ui,
        targetAppBundleId: String? = nil
    ) {
        guard handsFreeModeEnabled else {
            handsFreeModeState = .failed
            handsFreeModeMessage = "Hands-free mode is disabled. Enable it in Dictation settings."
            setError(
                "Hands-free mode is disabled. Enable it in Dictation settings.",
                sessionId: activeSessionId,
                code: FlowErrorCode.handsFreeModeDisabled.rawValue,
                recoverable: true,
                recommendedAction: "Enable hands-free mode in settings."
            )
            return
        }

        guard !isListening else {
            handsFreeModeState = .listening
            handsFreeModeMessage = "Hands-free dictation is active. Press the trigger again to stop."
            return
        }

        startDictation(
            triggerSource: triggerSource,
            targetAppBundleId: targetAppBundleId
        )
        if isListening {
            handsFreeModeState = .listening
            handsFreeModeMessage = "Hands-free dictation is active. Press the trigger again to stop."
        } else {
            handsFreeModeState = .failed
            handsFreeModeMessage = lastError ?? "Unable to start hands-free dictation."
        }
    }

    public func stopHandsFreeDictation(reason: DictationStopReason = .userRelease) {
        guard handsFreeModeEnabled else {
            handsFreeModeState = .disabled
            handsFreeModeMessage = "Hands-free mode is disabled."
            return
        }

        guard isListening else {
            handsFreeModeState = .failed
            handsFreeModeMessage = "No active hands-free session to stop."
            setError(
                "No active hands-free session to stop.",
                sessionId: activeSessionId,
                code: FlowErrorCode.sessionNotActive.rawValue,
                recoverable: true,
                recommendedAction: "Start hands-free dictation before stopping."
            )
            return
        }

        stopDictation(reason: reason)
        if currentErrorEvent != nil || insertionState == .failed || finalTranscriptCommitState == .failed {
            handsFreeModeState = .failed
            handsFreeModeMessage = lastError ?? "Hands-free session ended with an issue."
        } else {
            handsFreeModeState = .success
            handsFreeModeMessage = "Hands-free session completed."
        }
    }

    public func stopDictation(reason: DictationStopReason = .userRelease) {
        guard let sessionId = activeSessionId, isListening else {
            setError(
                "No active dictation session to stop.",
                sessionId: nil,
                code: "session_not_active",
                recoverable: true,
                recommendedAction: "Start dictation before stopping."
            )
            return
        }

        pendingHoldToTalkStopWorkItem?.cancel()
        pendingHoldToTalkStopWorkItem = nil

        if isHoldToTalkActive {
            isHoldToTalkActive = false
            if let startedAt = holdToTalkStartedAtMs {
                lastHoldToTalkDurationMs = Int(max(0, currentTimestampMs() - startedAt))
            }
            holdToTalkStartedAtMs = nil
        }

        let sessionDurationMs = currentSessionDurationMs()
        let insertionTargetAppBundleId = activeTargetAppBundleId
        let shouldInsertCommittedTranscript = reason == .userRelease

        appendCommand(
            .dictationStop(
                DictationStopCommand(
                    sessionId: sessionId,
                    timestampMs: currentTimestampMs(),
                    reason: reason
                )
            )
        )

        speechService.stopDictation()

        let finalPartialSnapshot = partialTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalPartialStability = partialTranscriptStability
        let shouldCommitFinalTranscript =
            !finalPartialSnapshot.isEmpty && (finalTranscriptCommitEnabled || reason != .userRelease)
        if shouldCommitFinalTranscript {
            finalTranscriptCommitState = .pending
            finalTranscriptCommitMessage = "Finalizing transcript..."
        } else {
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = nil
        }
        if reason == .userRelease, shouldCommitFinalTranscript {
            showHoldToTalkFinalizingWaveform()
        } else {
            hideHoldToTalkFinalizingWaveform(immediately: true)
        }

        isListening = false
        activeSessionId = nil
        lastCompletedSessionId = sessionId
        sessionState = .completed(sessionId: sessionId)
        resetWaveformState()
        refreshTextExpanderRuntimeState()

        updateAdaptiveTriggerCoaching(
            stopReason: reason,
            sessionDurationMs: sessionDurationMs,
            didCaptureTranscript: !finalPartialSnapshot.isEmpty
        )

        if shouldCommitFinalTranscript {
            handleFinalTranscript(
                finalPartialSnapshot,
                confidence: finalPartialStability,
                durationMs: sessionDurationMs,
                sessionIdOverride: sessionId,
                targetAppBundleIdOverride: insertionTargetAppBundleId,
                shouldInsert: shouldInsertCommittedTranscript,
                isAutoCommit: true
            )
        } else {
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("dictation.stop.no_final:\(reason.rawValue):\(sessionId.uuidString)"))
        }

        dictationStartedAtMs = nil
        activeTargetAppBundleId = nil
        diagnosticsService.log(.info("dictation.stop:\(reason.rawValue):\(sessionId.uuidString)"))
        refreshPerformanceBaselineInternal(silentSuccess: true)
    }

    public func openQuickEntryPanel() {
        guard quickEntryPanelEnabled else {
            quickEntryPanelState = .error
            quickEntryActionState = .failed
            quickEntryStatusMessage = "Quick Entry Panel is disabled in settings."
            return
        }

        quickEntryOpenCount += 1
        quickEntryPanelState = .ready
        quickEntryActionState = .idle
        if quickEntryDraftText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            quickEntryDraftText = lastTranscript
        }
        quickEntryStatusMessage = "Quick Entry is ready. Start dictation or edit text."
    }

    public func closeQuickEntryPanel() {
        if quickEntryPanelState == .dictating, isListening {
            stopQuickEntryDictation()
        }
        quickEntryPanelState = .hidden
        quickEntryActionState = .idle
        quickEntryStatusMessage = nil
    }

    public func setQuickEntryPanelEnabled(_ isEnabled: Bool) {
        quickEntryPanelEnabled = isEnabled
        if !isEnabled {
            closeQuickEntryPanel()
        }

        var config = configStore.config
        config.quickEntryPanelEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(quickEntryPanelEnabled: isEnabled),
            savingMessage: "Saving Quick Entry settings...",
            successMessage: "Quick Entry settings saved.",
            failureMessage: "Unable to save Quick Entry settings.",
            diagnosticsKey: "config.update.quickEntryPanelEnabled:\(isEnabled)"
        )
    }

    public func setTextExpanderEnabled(_ isEnabled: Bool) {
        guard textExpanderEnabled != isEnabled else { return }
        textExpanderEnabled = isEnabled
        if !isEnabled {
            clearTextExpanderTrackingState(keepingCapacity: false)
            textExpanderLastObservedAppBundleId = nil
        }

        var config = configStore.config
        config.textExpanderEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(textExpanderEnabled: isEnabled),
            savingMessage: "Saving Text Expander settings...",
            successMessage: "Text Expander settings saved.",
            failureMessage: "Unable to save Text Expander settings.",
            diagnosticsKey: "config.update.textExpanderEnabled:\(isEnabled)"
        )
        refreshTextExpanderRuntimeState()
    }

    public func createTextExpanderSnippet(
        trigger: String,
        replacement: String,
        isEnabled: Bool = true,
        appFilter: TextExpanderAppFilter = .allowAll
    ) -> Bool {
        let normalizedTrigger = normalizedTextExpanderTrigger(trigger)
        let normalizedReplacement = normalizedTextExpanderReplacement(replacement)
        guard isValidTextExpanderTrigger(normalizedTrigger) else {
            textExpanderStatusMessage = "Snippet trigger cannot be empty."
            return false
        }
        guard !normalizedReplacement.isEmpty else {
            textExpanderStatusMessage = "Snippet replacement cannot be empty."
            return false
        }
        guard !textExpanderTriggerExists(normalizedTrigger, excluding: nil) else {
            textExpanderStatusMessage = "Trigger already exists."
            return false
        }

        let timestampMs = currentTimestampMs()
        let snippet = TextExpanderSnippet(
            trigger: normalizedTrigger,
            replacement: normalizedReplacement,
            isEnabled: isEnabled,
            appFilter: appFilter,
            createdAtMs: timestampMs,
            updatedAtMs: timestampMs
        )
        textExpanderSnippets.append(snippet)
        textExpanderSnippets.sort(by: Self.snippetSortOrder)

        let saved = persistTextExpanderSnippets(
            savingMessage: "Saving snippet...",
            successMessage: "Snippet added.",
            failureMessage: "Unable to save snippet."
        )
        refreshTextExpanderRuntimeState()
        return saved
    }

    public func updateTextExpanderSnippet(_ snippet: TextExpanderSnippet) -> Bool {
        let normalizedTrigger = normalizedTextExpanderTrigger(snippet.trigger)
        let normalizedReplacement = normalizedTextExpanderReplacement(snippet.replacement)
        guard isValidTextExpanderTrigger(normalizedTrigger) else {
            textExpanderStatusMessage = "Snippet trigger cannot be empty."
            return false
        }
        guard !normalizedReplacement.isEmpty else {
            textExpanderStatusMessage = "Snippet replacement cannot be empty."
            return false
        }
        guard !textExpanderTriggerExists(normalizedTrigger, excluding: snippet.id) else {
            textExpanderStatusMessage = "Trigger already exists."
            return false
        }
        guard let index = textExpanderSnippets.firstIndex(where: { $0.id == snippet.id }) else {
            textExpanderStatusMessage = "Snippet no longer exists."
            return false
        }

        var updated = snippet
        updated.trigger = normalizedTrigger
        updated.replacement = normalizedReplacement
        updated.updatedAtMs = currentTimestampMs()
        textExpanderSnippets[index] = updated
        textExpanderSnippets.sort(by: Self.snippetSortOrder)

        let saved = persistTextExpanderSnippets(
            savingMessage: "Saving snippet updates...",
            successMessage: "Snippet updated.",
            failureMessage: "Unable to update snippet."
        )
        refreshTextExpanderRuntimeState()
        return saved
    }

    public func deleteTextExpanderSnippet(id: UUID) -> Bool {
        let beforeCount = textExpanderSnippets.count
        textExpanderSnippets.removeAll { $0.id == id }
        guard textExpanderSnippets.count != beforeCount else {
            textExpanderStatusMessage = "Snippet no longer exists."
            return false
        }

        let saved = persistTextExpanderSnippets(
            savingMessage: "Removing snippet...",
            successMessage: "Snippet removed.",
            failureMessage: "Unable to remove snippet."
        )
        refreshTextExpanderRuntimeState()
        return saved
    }

    public func setTextExpanderSnippetEnabled(id: UUID, isEnabled: Bool) -> Bool {
        guard let index = textExpanderSnippets.firstIndex(where: { $0.id == id }) else {
            textExpanderStatusMessage = "Snippet no longer exists."
            return false
        }
        guard textExpanderSnippets[index].isEnabled != isEnabled else { return true }
        textExpanderSnippets[index].isEnabled = isEnabled
        textExpanderSnippets[index].updatedAtMs = currentTimestampMs()

        let saved = persistTextExpanderSnippets(
            savingMessage: "Saving snippet status...",
            successMessage: "Snippet status updated.",
            failureMessage: "Unable to update snippet status."
        )
        refreshTextExpanderRuntimeState()
        return saved
    }

    public func textExpanderTriggerExists(_ trigger: String, excluding snippetId: UUID?) -> Bool {
        let normalizedTrigger = normalizedTextExpanderTrigger(trigger).lowercased()
        guard !normalizedTrigger.isEmpty else { return false }
        return textExpanderSnippets.contains { snippet in
            if let snippetId, snippet.id == snippetId {
                return false
            }
            return snippet.normalizedTrigger.lowercased() == normalizedTrigger
        }
    }

    public func setSpokenSnippetsEnabled(_ isEnabled: Bool) {
        guard spokenSnippetsEnabled != isEnabled else { return }
        spokenSnippetsEnabled = isEnabled
        refreshSpokenSnippetStatusMessage()

        var config = configStore.config
        config.spokenSnippetsEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(spokenSnippetsEnabled: isEnabled),
            savingMessage: "Saving Spoken Snippets settings...",
            successMessage: "Spoken Snippets settings saved.",
            failureMessage: "Unable to save Spoken Snippets settings.",
            diagnosticsKey: "config.update.spokenSnippetsEnabled:\(isEnabled)"
        )
    }

    public func createSpokenSnippet(
        triggerPhrase: String,
        expandedText: String,
        isEnabled: Bool = true
    ) -> Bool {
        let normalizedTriggerPhrase = normalizedSpokenSnippetTriggerPhrase(triggerPhrase)
        let normalizedExpandedText = normalizedSpokenSnippetExpandedText(expandedText)
        guard isValidSpokenSnippetTriggerPhrase(normalizedTriggerPhrase) else {
            spokenSnippetStatusMessage = "Spoken trigger phrase cannot be empty."
            return false
        }
        guard !normalizedExpandedText.isEmpty else {
            spokenSnippetStatusMessage = "Expanded text cannot be empty."
            return false
        }
        guard !spokenSnippetTriggerExists(normalizedTriggerPhrase, excluding: nil) else {
            spokenSnippetStatusMessage = "Spoken trigger phrase already exists."
            return false
        }

        let timestampMs = currentTimestampMs()
        let snippet = SpokenSnippet(
            triggerPhrase: normalizedTriggerPhrase,
            expandedText: normalizedExpandedText,
            isEnabled: isEnabled,
            createdAtMs: timestampMs,
            updatedAtMs: timestampMs
        )
        spokenSnippets.append(snippet)
        spokenSnippets.sort(by: Self.spokenSnippetSortOrder)

        let saved = persistSpokenSnippets(
            savingMessage: "Saving spoken snippet...",
            successMessage: "Spoken snippet added.",
            failureMessage: "Unable to save spoken snippet."
        )
        refreshSpokenSnippetStatusMessage()
        return saved
    }

    public func updateSpokenSnippet(_ snippet: SpokenSnippet) -> Bool {
        let normalizedTriggerPhrase = normalizedSpokenSnippetTriggerPhrase(snippet.triggerPhrase)
        let normalizedExpandedText = normalizedSpokenSnippetExpandedText(snippet.expandedText)
        guard isValidSpokenSnippetTriggerPhrase(normalizedTriggerPhrase) else {
            spokenSnippetStatusMessage = "Spoken trigger phrase cannot be empty."
            return false
        }
        guard !normalizedExpandedText.isEmpty else {
            spokenSnippetStatusMessage = "Expanded text cannot be empty."
            return false
        }
        guard !spokenSnippetTriggerExists(normalizedTriggerPhrase, excluding: snippet.id) else {
            spokenSnippetStatusMessage = "Spoken trigger phrase already exists."
            return false
        }
        guard let index = spokenSnippets.firstIndex(where: { $0.id == snippet.id }) else {
            spokenSnippetStatusMessage = "Spoken snippet no longer exists."
            return false
        }

        var updated = snippet
        updated.triggerPhrase = normalizedTriggerPhrase
        updated.expandedText = normalizedExpandedText
        updated.updatedAtMs = currentTimestampMs()
        spokenSnippets[index] = updated
        spokenSnippets.sort(by: Self.spokenSnippetSortOrder)

        let saved = persistSpokenSnippets(
            savingMessage: "Saving spoken snippet updates...",
            successMessage: "Spoken snippet updated.",
            failureMessage: "Unable to update spoken snippet."
        )
        refreshSpokenSnippetStatusMessage()
        return saved
    }

    public func deleteSpokenSnippet(id: UUID) -> Bool {
        let beforeCount = spokenSnippets.count
        spokenSnippets.removeAll { $0.id == id }
        guard spokenSnippets.count != beforeCount else {
            spokenSnippetStatusMessage = "Spoken snippet no longer exists."
            return false
        }

        let saved = persistSpokenSnippets(
            savingMessage: "Removing spoken snippet...",
            successMessage: "Spoken snippet removed.",
            failureMessage: "Unable to remove spoken snippet."
        )
        refreshSpokenSnippetStatusMessage()
        return saved
    }

    public func setSpokenSnippetEnabled(id: UUID, isEnabled: Bool) -> Bool {
        guard let index = spokenSnippets.firstIndex(where: { $0.id == id }) else {
            spokenSnippetStatusMessage = "Spoken snippet no longer exists."
            return false
        }
        guard spokenSnippets[index].isEnabled != isEnabled else { return true }
        spokenSnippets[index].isEnabled = isEnabled
        spokenSnippets[index].updatedAtMs = currentTimestampMs()

        let saved = persistSpokenSnippets(
            savingMessage: "Saving spoken snippet status...",
            successMessage: "Spoken snippet status updated.",
            failureMessage: "Unable to update spoken snippet status."
        )
        refreshSpokenSnippetStatusMessage()
        return saved
    }

    public func spokenSnippetTriggerExists(_ triggerPhrase: String, excluding snippetId: UUID?) -> Bool {
        let normalized = normalizedSpokenSnippetTriggerPhrase(triggerPhrase).lowercased()
        guard !normalized.isEmpty else { return false }
        return spokenSnippets.contains { snippet in
            if let snippetId, snippet.id == snippetId {
                return false
            }
            return snippet.normalizedTriggerPhrase == normalized
        }
    }

    public func previewSpokenSnippetExpansion(_ inputText: String) -> SpokenSnippetExpansionResult {
        let candidateSnippets = spokenSnippets.filter(\.isEnabled)
        return spokenSnippetExpansionEngine.expand(
            in: inputText,
            snippets: candidateSnippets
        )
    }

    public func setQuickEntryDraftText(_ text: String) {
        quickEntryDraftText = text
        if quickEntryPanelState == .success {
            quickEntryPanelState = .reviewing
        }
    }

    public func clearQuickEntryDraft() {
        quickEntryDraftText = ""
        if quickEntryPanelState != .hidden {
            quickEntryPanelState = .ready
            quickEntryStatusMessage = "Draft cleared."
        }
    }

    public func startQuickEntryDictation(targetAppBundleId: String? = nil) {
        guard quickEntryPanelEnabled else {
            quickEntryPanelState = .error
            quickEntryActionState = .failed
            quickEntryStatusMessage = "Quick Entry Panel is disabled in settings."
            return
        }

        if quickEntryPanelState == .hidden {
            openQuickEntryPanel()
        }

        quickEntryPanelState = .dictating
        quickEntryActionState = .active
        quickEntryStatusMessage = "Listening..."
        startDictation(triggerSource: .ui, targetAppBundleId: targetAppBundleId)

        if !isListening {
            quickEntryPanelState = .error
            quickEntryActionState = .failed
            quickEntryStatusMessage = lastError ?? "Unable to start dictation for Quick Entry."
        }
    }

    public func stopQuickEntryDictation() {
        guard quickEntryPanelState == .dictating else { return }
        guard isListening else {
            quickEntryPanelState = .reviewing
            quickEntryActionState = .idle
            quickEntryStatusMessage = "Dictation stopped. Review draft text."
            return
        }

        stopDictation(reason: .userCancel)
        quickEntryDraftText = lastTranscript
        quickEntryPanelState = .reviewing
        quickEntryActionState = .idle
        quickEntryStatusMessage = "Review transcript and insert when ready."
    }

    @discardableResult
    public func insertQuickEntryDraft(targetAppBundleId: String? = nil) -> Bool {
        let normalizedText = quickEntryDraftText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else {
            quickEntryPanelState = .error
            quickEntryActionState = .failed
            quickEntryStatusMessage = "No draft text to insert."
            return false
        }

        quickEntryPanelState = .inserting
        quickEntryActionState = .active
        quickEntryStatusMessage = "Inserting from Quick Entry..."

        let sessionId = UUID()
        performAccessibilityInsertion(
            text: normalizedText,
            sessionId: sessionId,
            targetAppBundleId: targetAppBundleId,
            isAutoCommit: false,
            updatesFinalCommitState: false
        )

        if insertionState == .success {
            quickEntryInsertCount += 1
            quickEntryLastCommittedText = normalizedText
            quickEntryPanelState = .success
            quickEntryActionState = .success
            quickEntryStatusMessage = "Inserted successfully."
            closeQuickEntryPanel()
            return true
        }

        quickEntryPanelState = .error
        quickEntryActionState = .failed
        quickEntryStatusMessage = insertionStatusMessage ?? "Quick Entry insertion failed."
        return false
    }

    public func handleInputAudioLevel(_ level: Double) {
        guard isListening else { return }
        let clamped = min(max(level, 0), 1)
        let nowMs = currentTimestampMs()
        let normalizedSample = normalizedWaveformLevel(from: clamped)
        let levelDelta = abs(clamped - inputAudioLevel)
        let sampleDelta = abs(normalizedSample - (waveformSamples.last ?? waveformIdleLevel))
        let isPublishIntervalReached = (nowMs - lastWaveformPublishAtMs) >= waveformPublishMinIntervalMs

        guard
            isPublishIntervalReached
                || levelDelta >= waveformLevelPublishMinDelta
                || sampleDelta >= waveformSamplePublishMinDelta
        else {
            return
        }

        if levelDelta >= 0.001 || isPublishIntervalReached {
            inputAudioLevel = clamped
        }
        if sampleDelta >= 0.001 || isPublishIntervalReached {
            waveformSamples = appendWaveformSample(normalizedSample)
        }
        lastWaveformPublishAtMs = nowMs
    }

    public func handleTextInputEvent(_ event: TextInputEvent) {
        let trackDetailedMetrics = developerModeEnabled
        if trackDetailedMetrics {
            textExpanderMonitorEventCount += 1
        }

        guard textExpanderEnabled else {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            logThrottledDiagnostic(
                .info("text_expander.skip.disabled"),
                key: "text_expander.skip.disabled",
                minimumIntervalMs: 10_000,
                developerModeOnly: true
            )
            return
        }
        guard textExpanderRuntimeState == .monitoring else {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            return
        }
        guard !isListening else {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            return
        }

        let nowMs = currentTimestampMs()
        if nowMs < textExpanderSuppressedUntilMs {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            return
        }

        if textExpanderLastObservedAppBundleId != event.targetAppBundleId {
            textExpanderLastObservedAppBundleId = event.targetAppBundleId
            clearTextExpanderTrackingState(keepingCapacity: true)
        }

        if event.isBackspace {
            if !textExpanderInputBuffer.isEmpty {
                textExpanderInputBuffer.removeLast()
            }
            if textExpanderInputBuffer.isEmpty {
                textExpanderBufferedBoundaryContext = nil
            }
            return
        }

        guard let character = event.lastCharacter else {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            return
        }

        if let boundaryText = textExpanderBoundaryText(for: character, keyCode: event.keyCode) {
            guard !textExpanderInputBuffer.isEmpty else {
                if trackDetailedMetrics {
                    textExpanderSkipCount += 1
                }
                textExpanderBufferedBoundaryContext = textExpanderShouldCaptureBoundaryText(boundaryText)
                    ? boundaryText
                    : nil
                return
            }

            let didExpand = attemptTextExpansion(
                boundaryText: boundaryText,
                targetAppBundleId: event.targetAppBundleId
            )
            if didExpand {
                clearTextExpanderTrackingState(keepingCapacity: true)
            } else if textExpanderShouldCaptureBoundaryText(boundaryText) {
                textExpanderInputBuffer.append(contentsOf: boundaryText)
                if textExpanderInputBuffer.count > maxTextExpanderInputBufferLength {
                    textExpanderInputBuffer.removeFirst(
                        textExpanderInputBuffer.count - maxTextExpanderInputBufferLength
                    )
                }
            } else {
                clearTextExpanderTrackingState(keepingCapacity: true)
            }
            return
        }

        guard textExpanderShouldCapture(character: character) else {
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            return
        }

        if textExpanderInputBuffer.isEmpty {
            guard textExpanderShouldStartTracking(with: character) else {
                if trackDetailedMetrics {
                    textExpanderSkipCount += 1
                }
                return
            }
            if let boundaryContext = textExpanderBufferedBoundaryContext {
                textExpanderInputBuffer.append(contentsOf: boundaryContext)
            }
        }

        textExpanderBufferedBoundaryContext = nil
        textExpanderInputBuffer.append(character)
        if textExpanderInputBuffer.count > maxTextExpanderInputBufferLength {
            textExpanderInputBuffer.removeFirst(
                textExpanderInputBuffer.count - maxTextExpanderInputBufferLength
            )
        }
    }

    public func handlePartialTranscript(
        _ text: String,
        stability: Double,
        confidenceSpans: [TranscriptConfidenceSpan]? = nil
    ) {
        guard partialTranscriptionEnabled else { return }
        guard isListening, let sessionId = activeSessionId else { return }

        let clampedStability = max(0.0, min(1.0, stability))
        let shouldUseConfidenceSpans = clampedStability >= confidenceSpanMinStability
        let spanResolution = resolveConfidenceSpans(
            for: text,
            candidateSpans: shouldUseConfidenceSpans ? confidenceSpans : nil,
            fallbackConfidence: clampedStability
        )
        partialTranscript = text
        partialTranscriptStability = clampedStability
        partialTranscriptConfidenceSpans = spanResolution.lowConfidenceSpans
        partialUpdateCount += 1
        updateConfidenceHighlightingStatus(
            resolution: spanResolution,
            fallbackConfidence: clampedStability,
            isFinal: false
        )
        if quickEntryPanelState == .dictating {
            quickEntryDraftText = text
        }

        if firstPartialLatencyMs == nil, let startedAt = dictationStartedAtMs {
            let latencyMs = Int(max(0, currentTimestampMs() - startedAt))
            firstPartialLatencyMs = latencyMs
            recordFirstPartialLatency(latencyMs)
            refreshPerformanceBaselineInternal(silentSuccess: true)
        }

        if shouldEmitPartialProtocolEvent(stability: clampedStability) {
            appendEvent(
                .transcriptPartial(
                    TranscriptPartialEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        text: text,
                        stability: clampedStability,
                        lowConfidenceSpans: protocolConfidenceSpans(from: spanResolution.lowConfidenceSpans)
                    )
                )
            )
        }
        if shouldLogPartialDiagnostic(stability: clampedStability) {
            diagnosticsService.log(
                .info("transcript.partial.stability=\(String(format: "%.2f", clampedStability))")
            )
        }
    }

    public func handleFinalTranscript(
        _ text: String,
        confidence: Double? = nil,
        confidenceSpans: [TranscriptConfidenceSpan]? = nil,
        durationMs: Int = 0,
        sessionIdOverride: UUID? = nil,
        targetAppBundleIdOverride: String? = nil,
        shouldInsert: Bool = true,
        isAutoCommit: Bool = false
    ) {
        let normalizedInputText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedInputText.isEmpty else {
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = "No final transcript captured."
            hideHoldToTalkFinalizingWaveform()
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("transcript.final.skipped_empty"))
            return
        }
        let expandedTranscript = applySpokenSnippetExpansionIfNeeded(to: normalizedInputText)
        let normalizedText = expandedTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else {
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = "No final transcript captured."
            hideHoldToTalkFinalizingWaveform()
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("transcript.final.skipped_empty_after_spoken_snippet_expansion"))
            return
        }

        let sessionId = sessionIdOverride ?? resolvedSessionIdForEvent()
        guard !finalizedSessionIds.contains(sessionId) else {
            hideHoldToTalkFinalizingWaveform()
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("transcript.final.duplicate_ignored:\(sessionId.uuidString)"))
            return
        }
        let targetAppBundleId = targetAppBundleIdOverride ?? activeTargetAppBundleId

        let timestampMs = currentTimestampMs()
        let normalizedConfidenceSpans = normalizedText == text ? confidenceSpans : nil
        let spanResolution = resolveConfidenceSpans(
            for: normalizedText,
            candidateSpans: normalizedConfidenceSpans,
            fallbackConfidence: confidence
        )
        lastTranscript = normalizedText
        lastTranscriptConfidenceValue = confidence
        lastTranscriptConfidenceSpans = spanResolution.lowConfidenceSpans
        clearPartialTranscriptState(resetLatency: false)
        updateConfidenceHighlightingStatus(
            resolution: spanResolution,
            fallbackConfidence: confidence,
            isFinal: true
        )
        appendTranscriptSnippet(text: normalizedText, sessionId: sessionId, timestampMs: timestampMs)
        markSessionFinalized(sessionId)

        appendEvent(
            .transcriptFinal(
                TranscriptFinalEvent(
                    sessionId: sessionId,
                    timestampMs: timestampMs,
                    text: normalizedText,
                    confidence: confidence,
                    lowConfidenceSpans: protocolConfidenceSpans(from: spanResolution.lowConfidenceSpans),
                    durationMs: durationMs
                )
            )
        )

        if !shouldInsert {
            lastError = nil
            currentErrorEvent = nil
            lastCompletedSessionId = sessionId
            finalTranscriptCommitState = .committed
            finalTranscriptCommitMessage = "Final transcript committed to history."
            hideHoldToTalkFinalizingWaveform()
            if quickEntryPanelState == .dictating {
                quickEntryDraftText = normalizedText
                quickEntryPanelState = .reviewing
                quickEntryActionState = .idle
                quickEntryStatusMessage = "Review transcript and insert when ready."
            }
            if !isListening {
                sessionState = .completed(sessionId: sessionId)
            }
            insertionState = .idle
            insertionStatusMessage = "Transcript committed without insertion."
            clearFallbackBuffer(reason: "insertion not requested")
            diagnosticsService.log(.info("transcript.final.committed_no_insert"))
            return
        }

        performAccessibilityInsertion(
            text: normalizedText,
            sessionId: sessionId,
            targetAppBundleId: targetAppBundleId,
            isAutoCommit: isAutoCommit,
            updatesFinalCommitState: true
        )
        hideHoldToTalkFinalizingWaveform()
    }

    @discardableResult
    public func retryAccessibilityInsertion() -> Bool {
        let normalizedText = lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else {
            insertionStatusMessage = "No transcript available for insertion retry."
            return false
        }

        let sessionId = lastCompletedSessionId ?? resolvedSessionIdForEvent()
        performAccessibilityInsertion(
            text: normalizedText,
            sessionId: sessionId,
            targetAppBundleId: lastInsertionTargetAppBundleId,
            isAutoCommit: false,
            updatesFinalCommitState: false
        )
        return true
    }

    public func handleInterruption(
        message: String = "Dictation was interrupted. Your transcript has been preserved."
    ) {
        hideHoldToTalkFinalizingWaveform(immediately: true)
        let interruptedSessionId = activeSessionId
        if interruptedSessionId != nil, isListening {
            stopDictation(reason: .interruption)
        } else {
            isListening = false
            activeSessionId = nil
            activeTargetAppBundleId = nil
            isHoldToTalkActive = false
            holdToTalkStartedAtMs = nil
            clearPartialTranscriptState(resetLatency: false)
            dictationStartedAtMs = nil
            resetWaveformState()
        }

        setError(
            message,
            sessionId: interruptedSessionId,
            code: "session_interruption",
            recoverable: true,
            recommendedAction: "Retry dictation."
        )
        if handsFreeModeEnabled && !isHoldToTalkActive {
            handsFreeModeState = .failed
            handsFreeModeMessage = "Hands-free session was interrupted. Retry when ready."
        }
        if quickEntryPanelState == .dictating {
            quickEntryPanelState = .error
            quickEntryActionState = .failed
            quickEntryStatusMessage = message
        }
        refreshTextExpanderRuntimeState()
    }

    public func startPermissionOnboarding() {
        refreshPermissionState()
        clearError()
        if missingPermissions.isEmpty {
            permissionOnboardingState = .ready
            permissionRecoveryMessage = nil
            setPermissionOnboardingCompleted(true, source: .startup)
            return
        }

        if let blocked = firstBlockedPermission(in: missingPermissions) {
            permissionOnboardingState = .recoveryRequired(kind: blocked)
            permissionRecoveryMessage = recoveryMessage(for: blocked)
        } else {
            permissionOnboardingState = .onboarding
            permissionRecoveryMessage = nil
        }
    }

    public func refreshPermissionState() {
        permissionStatuses = Dictionary(
            uniqueKeysWithValues: PermissionKind.allCases.map { kind in
                (kind, permissionService.status(for: kind))
            }
        )
        let allMissingPermissions = permissionService.missingPermissions()
        missingPermissions = allMissingPermissions.filter { dictationRequiredPermissions.contains($0) }

        if missingPermissions.isEmpty {
            permissionOnboardingState = .ready
            permissionRecoveryMessage = nil
        } else if let blocked = firstBlockedPermission(in: missingPermissions) {
            permissionOnboardingState = .recoveryRequired(kind: blocked)
            permissionRecoveryMessage = recoveryMessage(for: blocked)
        } else {
            permissionOnboardingState = .onboarding
            permissionRecoveryMessage = nil
        }
        refreshTextExpanderRuntimeState()
    }

    public func requestPermission(_ kind: PermissionKind) {
        let result = permissionService.requestPermission(kind)
        diagnosticsService.log(.info("permission.request.\(kind.rawValue):\(result.rawValue)"))
        refreshPermissionState()

        if result == .authorized, missingPermissions.isEmpty {
            clearError()
            setPermissionOnboardingCompleted(true, source: .settings)
            return
        }

        if result == .denied || result == .restricted {
            let message = recoveryMessage(for: kind)
            permissionOnboardingState = .recoveryRequired(kind: kind)
            permissionRecoveryMessage = message
            setError(
                message,
                sessionId: nil,
                code: "permission_recovery_required",
                recoverable: true,
                recommendedAction: "Open System Settings to grant access, then refresh permissions."
            )
        }
    }

    public func requestMissingPermissions() {
        refreshPermissionState()
        let targets = missingPermissions
        guard !targets.isEmpty else {
            permissionOnboardingState = .ready
            setPermissionOnboardingCompleted(true, source: .settings)
            return
        }

        for kind in targets {
            _ = permissionService.requestPermission(kind)
        }

        refreshPermissionState()
        if missingPermissions.isEmpty {
            clearError()
            setPermissionOnboardingCompleted(true, source: .settings)
            diagnosticsService.log(.info("permission.requestAll.success"))
            return
        }

        if let blocked = firstBlockedPermission(in: missingPermissions) {
            let message = recoveryMessage(for: blocked)
            permissionOnboardingState = .recoveryRequired(kind: blocked)
            permissionRecoveryMessage = message
            setError(
                message,
                sessionId: nil,
                code: "permission_recovery_required",
                recoverable: true,
                recommendedAction: "Open System Settings to grant access, then refresh permissions."
            )
        }
    }

    public func openPermissionSettings(for kind: PermissionKind) {
        let didOpen = permissionService.openSystemSettings(for: kind)
        if didOpen {
            permissionOnboardingState = .recoveryRequired(kind: kind)
            permissionRecoveryMessage = "System Settings opened. Grant \(kind.displayName) access, then click Refresh."
            diagnosticsService.log(.info("permission.openSettings.\(kind.rawValue)"))
            return
        }

        setError(
            "Unable to open System Settings for \(kind.displayName).",
            sessionId: nil,
            code: "permission_open_settings_failed",
            recoverable: true,
            recommendedAction: "Open System Settings manually and grant access."
        )
    }

    public func setAppearanceMode(_ mode: AppearanceMode) {
        let normalizedMode = Self.normalizedAppearanceMode(mode)
        guard appearanceMode != normalizedMode else { return }
        appearanceMode = normalizedMode

        var config = configStore.config
        config.appearanceMode = normalizedMode
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(appearanceMode: normalizedMode),
            savingMessage: "Saving appearance preference...",
            successMessage: "Appearance preference saved.",
            failureMessage: "Unable to save appearance preference.",
            diagnosticsKey: "config.update.appearanceMode:\(normalizedMode.rawValue)"
        )
    }

    public func setLaunchAtLoginEnabled(_ isEnabled: Bool) {
        guard launchAtLoginEnabled != isEnabled else { return }
        launchAtLoginEnabled = isEnabled

        var config = configStore.config
        config.launchAtLoginEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(launchAtLoginEnabled: isEnabled),
            savingMessage: "Saving launch-at-login setting...",
            successMessage: "Launch-at-login setting saved.",
            failureMessage: "Unable to save launch-at-login setting.",
            diagnosticsKey: "config.update.launchAtLoginEnabled:\(isEnabled)"
        )
    }

    public func setDeveloperModeEnabled(_ isEnabled: Bool) {
        guard developerModeEnabled != isEnabled else { return }
        developerModeEnabled = isEnabled

        var config = configStore.config
        config.developerModeEnabled = isEnabled
        configStore.config = config
        configureDiagnosticsMode(refreshSnapshotOnEnable: isEnabled)

        persistSettingsUpdate(
            patch: ConfigPatch(developerModeEnabled: isEnabled),
            savingMessage: "Saving developer mode...",
            successMessage: "Developer mode setting saved.",
            failureMessage: "Unable to save developer mode setting.",
            diagnosticsKey: "config.update.developerModeEnabled:\(isEnabled)"
        )
    }

    public func setLanguageCode(_ languageCode: String) {
        let normalized = languageCode.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalized.isEmpty else { return }
        guard normalized != self.languageCode else { return }

        self.languageCode = normalized

        var config = configStore.config
        config.languageCode = normalized
        configStore.config = config

        applySpeechLanguagePreference()
        persistSettingsUpdate(
            patch: ConfigPatch(languageCode: normalized),
            savingMessage: "Saving language preference...",
            successMessage: "Language preference saved.",
            failureMessage: "Unable to save language preference.",
            diagnosticsKey: "config.update.languageCode:\(normalized)"
        )
    }

    public func setSingleSessionEnforcement(_ isEnabled: Bool) {
        var config = configStore.config
        config.enforceSingleSession = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(enforceSingleSession: isEnabled),
            savingMessage: "Saving session guardrail settings...",
            successMessage: "Session guardrail settings saved.",
            failureMessage: "Unable to save session guardrail settings.",
            diagnosticsKey: "config.update.enforceSingleSession:\(isEnabled)"
        )
    }

    public func setHoldToTalkEnabled(_ isEnabled: Bool) {
        holdToTalkEnabled = isEnabled

        var config = configStore.config
        config.holdToTalkEnabled = isEnabled
        configStore.config = config

        if !isEnabled, isHoldToTalkActive {
            endHoldToTalk(reason: .userCancel)
        }

        persistSettingsUpdate(
            patch: ConfigPatch(holdToTalkEnabled: isEnabled),
            savingMessage: "Saving hold-to-talk settings...",
            successMessage: "Hold-to-talk settings saved.",
            failureMessage: "Unable to save hold-to-talk settings.",
            diagnosticsKey: "config.update.holdToTalkEnabled:\(isEnabled)"
        )
    }

    public func setHandsFreeModeEnabled(_ isEnabled: Bool) {
        let wasEnabled = handsFreeModeEnabled
        handsFreeModeEnabled = isEnabled

        if !isEnabled {
            if wasEnabled && isListening && !isHoldToTalkActive {
                stopDictation(reason: .userCancel)
            }
            handsFreeModeState = .disabled
            handsFreeModeMessage = "Hands-free mode is disabled."
        } else if isListening {
            handsFreeModeState = .listening
            handsFreeModeMessage = "Hands-free dictation is active. Press the trigger again to stop."
        } else {
            handsFreeModeState = .ready
            handsFreeModeMessage = "Hands-free mode is ready. Press the trigger once to start."
        }

        var config = configStore.config
        config.handsFreeModeEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(handsFreeModeEnabled: isEnabled),
            savingMessage: "Saving hands-free mode settings...",
            successMessage: "Hands-free mode settings saved.",
            failureMessage: "Unable to save hands-free mode settings.",
            diagnosticsKey: "config.update.handsFreeModeEnabled:\(isEnabled)"
        )
    }

    public func setPartialTranscriptionEnabled(_ isEnabled: Bool) {
        partialTranscriptionEnabled = isEnabled
        if !isEnabled {
            clearPartialTranscriptState(resetLatency: false)
        }

        var config = configStore.config
        config.partialTranscriptionEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(partialTranscriptionEnabled: isEnabled),
            savingMessage: "Saving partial transcription settings...",
            successMessage: "Partial transcription settings saved.",
            failureMessage: "Unable to save partial transcription settings.",
            diagnosticsKey: "config.update.partialTranscriptionEnabled:\(isEnabled)"
        )
    }

    public func setAdaptiveTriggerCoachingEnabled(_ isEnabled: Bool) {
        adaptiveTriggerCoachingEnabled = isEnabled
        if !isEnabled {
            adaptiveTriggerCoachingState = .disabled
            adaptiveTriggerCoachingMessage = "Adaptive trigger coaching is disabled."
            adaptiveTriggerCoachingTip = nil
            adaptiveTriggerShortFailureStreak = 0
        } else {
            adaptiveTriggerCoachingState = .monitoring
            adaptiveTriggerCoachingMessage = "Monitoring short trigger sessions."
            adaptiveTriggerCoachingTip = nil
            adaptiveTriggerShortFailureStreak = 0
        }

        var config = configStore.config
        config.adaptiveTriggerCoachingEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(adaptiveTriggerCoachingEnabled: isEnabled),
            savingMessage: "Saving adaptive trigger coaching settings...",
            successMessage: "Adaptive trigger coaching settings saved.",
            failureMessage: "Unable to save adaptive trigger coaching settings.",
            diagnosticsKey: "config.update.adaptiveTriggerCoachingEnabled:\(isEnabled)"
        )
    }

    public func dismissAdaptiveTriggerCoachingTip() {
        guard adaptiveTriggerCoachingEnabled else { return }
        guard adaptiveTriggerCoachingTip != nil || adaptiveTriggerCoachingState == .tipAvailable else { return }

        adaptiveTriggerCoachingTip = nil
        adaptiveTriggerCoachingState = .resolved
        adaptiveTriggerCoachingMessage = "Coaching tip dismissed. Monitoring will continue."
        adaptiveTriggerShortFailureStreak = 0
        diagnosticsService.log(.info("adaptive_trigger.tip.dismissed"))
    }

    public func setConfidenceHighlightingEnabled(_ isEnabled: Bool) {
        confidenceHighlightingEnabled = isEnabled
        if !isEnabled {
            partialTranscriptConfidenceSpans = []
            lastTranscriptConfidenceSpans = []
            confidenceHighlightingState = .disabled
            confidenceHighlightingMessage = "Confidence-based highlighting is disabled."
        } else if isListening {
            let spanResolution = resolveConfidenceSpans(
                for: partialTranscript,
                candidateSpans: partialTranscriptConfidenceSpans,
                fallbackConfidence: partialTranscriptStability
            )
            partialTranscriptConfidenceSpans = spanResolution.lowConfidenceSpans
            updateConfidenceHighlightingStatus(
                resolution: spanResolution,
                fallbackConfidence: partialTranscriptStability,
                isFinal: false
            )
        } else if !lastTranscript.isEmpty {
            let spanResolution = resolveConfidenceSpans(
                for: lastTranscript,
                candidateSpans: lastTranscriptConfidenceSpans,
                fallbackConfidence: lastTranscriptConfidenceValue
            )
            lastTranscriptConfidenceSpans = spanResolution.lowConfidenceSpans
            updateConfidenceHighlightingStatus(
                resolution: spanResolution,
                fallbackConfidence: lastTranscriptConfidenceValue,
                isFinal: true
            )
        } else {
            confidenceHighlightingState = .idle
            confidenceHighlightingMessage = "Confidence-based highlighting is enabled."
        }

        var config = configStore.config
        config.confidenceHighlightingEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(confidenceHighlightingEnabled: isEnabled),
            savingMessage: "Saving confidence highlighting settings...",
            successMessage: "Confidence highlighting settings saved.",
            failureMessage: "Unable to save confidence highlighting settings.",
            diagnosticsKey: "config.update.confidenceHighlightingEnabled:\(isEnabled)"
        )
    }

    public func setAccessibilityInsertionEnabled(_ isEnabled: Bool) {
        accessibilityInsertionEnabled = isEnabled

        var config = configStore.config
        config.accessibilityInsertionEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(accessibilityInsertionEnabled: isEnabled),
            savingMessage: "Saving accessibility insertion preference...",
            successMessage: "Accessibility insertion preference saved.",
            failureMessage: "Unable to save accessibility insertion preference.",
            diagnosticsKey: "config.update.accessibilityInsertionEnabled:\(isEnabled)"
        )
    }

    public func setFallbackInsertionEnabled(_ isEnabled: Bool) {
        fallbackInsertionEnabled = isEnabled
        if !isEnabled {
            clearFallbackBuffer(reason: "fallback disabled")
        }

        var config = configStore.config
        config.fallbackInsertionEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(fallbackInsertionEnabled: isEnabled),
            savingMessage: "Saving fallback insertion preference...",
            successMessage: "Fallback insertion preference saved.",
            failureMessage: "Unable to save fallback insertion preference.",
            diagnosticsKey: "config.update.fallbackInsertionEnabled:\(isEnabled)"
        )
    }

    @discardableResult
    public func performFallbackInsert() -> Bool {
        guard fallbackInsertionEnabled else {
            fallbackInsertionState = .failed
            fallbackStatusMessage = "Fallback insertion is disabled."
            return false
        }
        guard let text = fallbackBufferText, !text.isEmpty else {
            fallbackStatusMessage = "No transcript available for fallback insertion."
            return false
        }
        let sessionId = lastCompletedSessionId ?? resolvedSessionIdForEvent()
        return executeFallbackInsert(
            text: text,
            sessionId: sessionId,
            targetAppBundleId: fallbackTargetAppBundleId
        )
    }

    @discardableResult
    public func performFallbackCopy() -> Bool {
        guard fallbackInsertionEnabled else {
            fallbackInsertionState = .failed
            fallbackStatusMessage = "Fallback insertion is disabled."
            return false
        }
        guard let text = fallbackBufferText, !text.isEmpty else {
            fallbackStatusMessage = "No transcript available to copy."
            return false
        }
        let sessionId = lastCompletedSessionId ?? resolvedSessionIdForEvent()
        return executeFallbackCopy(
            text: text,
            sessionId: sessionId,
            targetAppBundleId: fallbackTargetAppBundleId
        )
    }

    @discardableResult
    public func copyRecoveryTranscriptToClipboard() -> Bool {
        if fallbackBufferText?.isEmpty == false {
            return performFallbackCopy()
        }

        let text = lastTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            fallbackStatusMessage = "No transcript available to copy."
            return false
        }

        do {
            try fallbackInsertionService.copyToClipboard(text: text)
            fallbackCopyCount += 1
            fallbackInsertionState = .copied
            fallbackStatusMessage = "Copied transcript for manual paste."
            insertionStatusMessage = "Transcript copied for manual paste."
            diagnosticsService.log(.info("recovery.shortcut.copy.success"))
            if currentErrorEvent?.recoverable == true {
                clearError()
            }
            return true
        } catch {
            fallbackInsertionState = .failed
            fallbackStatusMessage = "Unable to copy transcript."
            setError(
                "Unable to copy transcript for recovery.",
                sessionId: lastCompletedSessionId,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry copy or paste manually."
            )
            diagnosticsService.log(.error("recovery.shortcut.copy.failure"))
            return false
        }
    }

    @discardableResult
    public func openRecoverySettings() -> Bool {
        refreshPermissionState()
        if let missingKind = missingPermissions.first {
            openPermissionSettings(for: missingKind)
            return true
        }
        return false
    }

    public func setPerformanceProfile(_ profile: PerformanceProfile) {
        guard performanceProfile != profile else { return }
        performanceProfile = profile

        var config = configStore.config
        config.performanceProfile = profile
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(performanceProfile: profile),
            savingMessage: "Saving performance profile...",
            successMessage: "Performance profile saved.",
            failureMessage: "Unable to save performance profile.",
            diagnosticsKey: "config.update.performanceProfile:\(profile.rawValue)"
        )
        refreshPerformanceBaselineInternal(silentSuccess: false)
    }

    public func setPreferOnDeviceRecognition(_ isEnabled: Bool) {
        preferOnDeviceRecognition = isEnabled

        var config = configStore.config
        config.preferOnDeviceRecognition = isEnabled
        configStore.config = config

        applyOnDeviceRecognitionPreference()
        persistSettingsUpdate(
            patch: ConfigPatch(preferOnDeviceRecognition: isEnabled),
            savingMessage: "Saving recognition preference...",
            successMessage: "Recognition preference saved.",
            failureMessage: "Unable to save on-device recognition preference.",
            diagnosticsKey: "config.update.preferOnDeviceRecognition:\(isEnabled)"
        )
    }

    public func refreshOnDeviceRecognitionStatus() {
        applyOnDeviceRecognitionPreference()
    }

    public func refreshPerformanceBaseline() {
        refreshPerformanceBaselineInternal(silentSuccess: false)
    }

    public func refreshDiagnosticsSnapshot() {
        guard diagnosticsCollectionEnabled else {
            diagnosticsOperationState = .idle
            diagnosticsStatusMessage = "Enable Developer Mode to collect diagnostics."
            diagnosticsRecords = []
            diagnosticsLogFilePath = nil
            return
        }
        refreshDiagnosticsSnapshotInternal(
            reportFailure: true,
            successMessage: "Diagnostics refreshed."
        )
    }

    public func runPrivacyRetentionMaintenance() {
        runPrivacyRetentionMaintenanceInternal(
            reportFailure: true,
            successMessageOverride: nil
        )
    }

    public func clearRecentTranscriptSnippets() {
        let removedCount = recentTranscriptSnippets.count
        recentTranscriptSnippets.removeAll()
        lastCopiedSnippetId = nil
        recentSnippetActionState = .idle
        recentSnippetActionMessage = nil
        lastSnippetPruneCount = removedCount
        privacyRetentionState = .success
        privacyRetentionMessage = "Cleared \(removedCount) recent transcript snippet(s)."
        diagnosticsService.log(.info("privacy.snippets.cleared:\(removedCount)"))
    }

    @discardableResult
    public func copyRecentSnippetToClipboard(snippetId: UUID) -> Bool {
        guard let snippet = recentTranscriptSnippets.first(where: { $0.id == snippetId }) else {
            recentSnippetActionState = .failed
            recentSnippetActionMessage = "Snippet is no longer available."
            return false
        }

        recentSnippetActionState = .active
        recentSnippetActionMessage = "Copying snippet..."

        do {
            try fallbackInsertionService.copyToClipboard(text: snippet.text)
            recentSnippetActionState = .success
            recentSnippetActionMessage = "Snippet copied to clipboard."
            lastCopiedSnippetId = snippet.id
            recentSnippetCopyCount += 1
            if currentErrorEvent?.code == FlowErrorCode.snippetReuseFailed.rawValue {
                clearError()
            }
            diagnosticsService.log(.info("snippet.copy.success:\(snippet.id.uuidString)"))
            return true
        } catch {
            recentSnippetActionState = .failed
            recentSnippetActionMessage = "Unable to copy snippet."
            setError(
                "Unable to copy recent snippet.",
                sessionId: snippet.sessionId,
                code: FlowErrorCode.snippetReuseFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry snippet copy or copy text manually."
            )
            diagnosticsService.log(.error("snippet.copy.failed:\(snippet.id.uuidString)"))
            return false
        }
    }

    public func exportDiagnostics() {
        guard diagnosticsCollectionEnabled else {
            diagnosticsOperationState = .idle
            diagnosticsStatusMessage = "Enable Developer Mode to export diagnostics."
            return
        }
        diagnosticsOperationState = .active
        diagnosticsStatusMessage = "Exporting diagnostics..."

        do {
            let exportURL = try diagnosticsService.exportRecords()
            diagnosticsLastExportPath = exportURL.path
            refreshDiagnosticsSnapshotInternal(
                reportFailure: false,
                successMessage: "Diagnostics exported to \(exportURL.path)."
            )
            if currentErrorEvent?.code == FlowErrorCode.diagnosticsOperationFailed.rawValue {
                clearError()
            }
        } catch {
            diagnosticsOperationState = .failed
            diagnosticsStatusMessage = "Unable to export diagnostics."
            setError(
                "Unable to export diagnostics.",
                sessionId: nil,
                code: FlowErrorCode.diagnosticsOperationFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry export from Diagnostics settings."
            )
        }
    }

    public func clearDiagnostics() {
        guard diagnosticsCollectionEnabled else {
            diagnosticsOperationState = .idle
            diagnosticsStatusMessage = "Enable Developer Mode to clear diagnostics."
            return
        }
        diagnosticsOperationState = .active
        diagnosticsStatusMessage = "Clearing diagnostics..."

        do {
            try diagnosticsService.clearRecords()
            diagnosticsRecords = []
            diagnosticsLogFilePath = diagnosticsService.logFileURL()?.path
            diagnosticsOperationState = .success
            diagnosticsStatusMessage = "Local diagnostics cleared."
            if currentErrorEvent?.code == FlowErrorCode.diagnosticsOperationFailed.rawValue {
                clearError()
            }
        } catch {
            diagnosticsOperationState = .failed
            diagnosticsStatusMessage = "Unable to clear diagnostics."
            setError(
                "Unable to clear diagnostics.",
                sessionId: nil,
                code: FlowErrorCode.diagnosticsOperationFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry clear from Diagnostics settings."
            )
        }
    }

    public func setFinalTranscriptCommitEnabled(_ isEnabled: Bool) {
        finalTranscriptCommitEnabled = isEnabled

        var config = configStore.config
        config.finalTranscriptCommitEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(finalTranscriptCommitEnabled: isEnabled),
            savingMessage: "Saving final transcript behavior...",
            successMessage: "Final transcript behavior saved.",
            failureMessage: "Unable to save final transcript commit settings.",
            diagnosticsKey: "config.update.finalTranscriptCommitEnabled:\(isEnabled)"
        )
    }

    public func setPostInsertUndoEnabled(_ isEnabled: Bool) {
        postInsertUndoEnabled = isEnabled
        if !isEnabled {
            clearPostInsertUndoWindow(reason: "post-insert undo disabled")
        }

        var config = configStore.config
        config.postInsertUndoEnabled = isEnabled
        configStore.config = config

        persistSettingsUpdate(
            patch: ConfigPatch(postInsertUndoEnabled: isEnabled),
            savingMessage: "Saving post-insert undo settings...",
            successMessage: "Post-insert undo settings saved.",
            failureMessage: "Unable to save post-insert undo settings.",
            diagnosticsKey: "config.update.postInsertUndoEnabled:\(isEnabled)"
        )
    }

    public func refreshPostInsertUndoState() {
        if !postInsertUndoEnabled {
            postInsertUndoState = .idle
            postInsertUndoRemainingMs = nil
            postInsertUndoMessage = "Post-insert undo is disabled."
            return
        }

        guard let expiresAtMs = postInsertUndoExpiresAtMs else {
            if postInsertUndoState != .success && postInsertUndoState != .failed {
                postInsertUndoState = .idle
                postInsertUndoMessage = nil
            }
            postInsertUndoRemainingMs = nil
            return
        }

        let remaining = Int(max(0, expiresAtMs - currentTimestampMs()))
        postInsertUndoRemainingMs = remaining
        if remaining > 0 {
            if postInsertUndoState != .inProgress {
                postInsertUndoState = .available
            }
            postInsertUndoMessage = "Undo available for \(remaining) ms."
            return
        }

        postInsertUndoState = .expired
        postInsertUndoMessage = "Undo window expired."
        clearPostInsertUndoWindow(reason: "undo window expired", keepMessage: true)
    }

    @discardableResult
    public func performPostInsertUndo() -> Bool {
        refreshPostInsertUndoState()

        guard postInsertUndoEnabled else {
            postInsertUndoState = .failed
            postInsertUndoMessage = "Post-insert undo is disabled."
            return false
        }
        guard postInsertUndoState == .available else {
            if postInsertUndoState == .expired {
                postInsertUndoMessage = "Undo window expired."
                return false
            }
            postInsertUndoState = .failed
            postInsertUndoMessage = "No active insertion to undo."
            return false
        }
        guard let undoService = insertionService as? UndoableInsertionService else {
            postInsertUndoState = .failed
            postInsertUndoMessage = "Undo is unavailable for the active insertion service."
            return false
        }

        postInsertUndoState = .inProgress
        postInsertUndoMessage = "Undoing last insertion..."

        do {
            try undoService.undoLastInsertion(targetAppBundleId: postInsertUndoTargetAppBundleId)
            postInsertUndoCount += 1
            postInsertUndoState = .success
            postInsertUndoMessage = "Undid the most recent insertion."
            insertionStatusMessage = "Insertion undone."
            clearPostInsertUndoWindow(reason: "undo succeeded", keepMessage: true)
            diagnosticsService.log(.info("post_insert_undo.success"))
            if currentErrorEvent?.code == FlowErrorCode.postInsertUndoFailed.rawValue {
                clearError()
            }
            return true
        } catch {
            postInsertUndoState = .failed
            postInsertUndoMessage = "Unable to undo the last insertion."
            setError(
                "Unable to undo the most recent insertion.",
                sessionId: lastCompletedSessionId,
                code: FlowErrorCode.postInsertUndoFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry undo before the undo window expires."
            )
            diagnosticsService.log(.error("post_insert_undo.failure"))
            return false
        }
    }

    @discardableResult
    public func retryLastRecoverableError() -> Bool {
        let targetError = currentErrorEvent ?? errorHistory.last
        guard let targetError, targetError.recoverable else { return false }

        switch FlowErrorCode(rawValue: targetError.code) {
        case .permissionsMissing, .permissionRecoveryRequired:
            requestMissingPermissions()
            return true
        case .holdToTalkDisabled:
            setHoldToTalkEnabled(true)
            return true
        case .handsFreeModeDisabled:
            setHandsFreeModeEnabled(true)
            return true
        case .permissionOpenSettingsFailed:
            if let kind = missingPermissions.first {
                openPermissionSettings(for: kind)
                return true
            }
            refreshPermissionState()
            return true
        case .dictationStartFailed, .sessionInterruption, .sessionNotActive:
            startDictation(triggerSource: .ui)
            return true
        case .sessionAlreadyActive:
            if isListening {
                stopDictation(reason: .userCancel)
                return true
            }
            return false
        case .insertionFailed:
            if performFallbackInsert() {
                return true
            }
            dismissCurrentError()
            return true
        case .postInsertUndoFailed:
            return performPostInsertUndo()
        case .snippetReuseFailed:
            if let snippetId = lastCopiedSnippetId {
                return copyRecentSnippetToClipboard(snippetId: snippetId)
            }
            if let fallbackSnippetId = recentTranscriptSnippets.first?.id {
                return copyRecentSnippetToClipboard(snippetId: fallbackSnippetId)
            }
            dismissCurrentError()
            return false
        case .configSaveFailed:
            refreshPermissionState()
            dismissCurrentError()
            return true
        case .diagnosticsOperationFailed:
            refreshDiagnosticsSnapshot()
            return true
        case .privacyRetentionCheckFailed:
            runPrivacyRetentionMaintenance()
            return true
        case .performanceBaselineExceeded:
            setPerformanceProfile(.efficiency)
            refreshPerformanceBaseline()
            return true
        case .none:
            dismissCurrentError()
            return false
        }
    }

    public func dismissCurrentError() {
        clearError()
    }

    public func clearError() {
        lastError = nil
        currentErrorEvent = nil
        if handsFreeModeEnabled && handsFreeModeState == .failed {
            if isListening {
                handsFreeModeState = .listening
                handsFreeModeMessage = "Hands-free dictation is active. Press the trigger again to stop."
            } else {
                handsFreeModeState = .ready
                handsFreeModeMessage = "Hands-free mode is ready. Press the trigger once to start."
            }
        }
        switch sessionState {
        case .failed:
            if let sessionId = activeSessionId, isListening {
                sessionState = .listening(sessionId: sessionId)
            } else if let sessionId = lastCompletedSessionId {
                sessionState = .completed(sessionId: sessionId)
            } else {
                sessionState = .idle
            }
        default:
            break
        }
    }

    private func persistTextExpanderSnippets(
        savingMessage: String,
        successMessage: String,
        failureMessage: String
    ) -> Bool {
        markSettingsSaving(savingMessage)
        do {
            textExpanderStore.snippets = textExpanderSnippets
            try textExpanderStore.save()
            markSettingsSaved(successMessage)
            diagnosticsService.log(.info("text_expander.snippets.saved:\(textExpanderSnippets.count)"))
            return true
        } catch {
            markSettingsFailed(failureMessage)
            setError(
                failureMessage,
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
            diagnosticsService.log(.error("text_expander.snippets.save_failed"))
            return false
        }
    }

    private func persistSpokenSnippets(
        savingMessage: String,
        successMessage: String,
        failureMessage: String
    ) -> Bool {
        markSettingsSaving(savingMessage)
        do {
            spokenSnippetStore.snippets = spokenSnippets
            try spokenSnippetStore.save()
            markSettingsSaved(successMessage)
            diagnosticsService.log(.info("spoken_snippets.saved:\(spokenSnippets.count)"))
            return true
        } catch {
            markSettingsFailed(failureMessage)
            setError(
                failureMessage,
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
            diagnosticsService.log(.error("spoken_snippets.save_failed"))
            return false
        }
    }

    private func normalizedSpokenSnippetTriggerPhrase(_ triggerPhrase: String) -> String {
        SpokenSnippet.normalizeTriggerPhrase(triggerPhrase)
    }

    private func normalizedSpokenSnippetExpandedText(_ expandedText: String) -> String {
        expandedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func isValidSpokenSnippetTriggerPhrase(_ triggerPhrase: String) -> Bool {
        !triggerPhrase.isEmpty && triggerPhrase.count <= 128
    }

    private func refreshSpokenSnippetStatusMessage() {
        if !spokenSnippetsEnabled {
            spokenSnippetStatusMessage = "Spoken Snippets are disabled."
            return
        }

        if spokenSnippets.isEmpty {
            spokenSnippetStatusMessage = "Create a spoken snippet to enable trigger expansion."
            return
        }

        let enabledCount = spokenSnippets.filter(\.isEnabled).count
        if enabledCount == 0 {
            spokenSnippetStatusMessage = "Enable at least one spoken snippet."
            return
        }

        spokenSnippetStatusMessage = "Ready with \(enabledCount) spoken snippet\(enabledCount == 1 ? "" : "s")."
    }

    private static func spokenSnippetSortOrder(lhs: SpokenSnippet, rhs: SpokenSnippet) -> Bool {
        if lhs.isEnabled != rhs.isEnabled {
            return lhs.isEnabled && !rhs.isEnabled
        }
        if lhs.normalizedTriggerPhrase != rhs.normalizedTriggerPhrase {
            return lhs.normalizedTriggerPhrase < rhs.normalizedTriggerPhrase
        }
        return lhs.createdAtMs < rhs.createdAtMs
    }

    private func applySpokenSnippetExpansionIfNeeded(to transcript: String) -> String {
        guard spokenSnippetsEnabled else {
            spokenSnippetLastMatchedTriggers = []
            spokenSnippetLastExpansionLatencyMs = nil
            refreshSpokenSnippetStatusMessage()
            return transcript
        }

        let activeSnippets = spokenSnippets.filter(\.isEnabled)
        guard !activeSnippets.isEmpty else {
            spokenSnippetLastMatchedTriggers = []
            spokenSnippetLastExpansionLatencyMs = nil
            refreshSpokenSnippetStatusMessage()
            return transcript
        }

        let result = spokenSnippetExpansionEngine.expand(in: transcript, snippets: activeSnippets)
        spokenSnippetLastExpansionLatencyMs = result.elapsedMs

        if result.didExpand {
            spokenSnippetExpansionCount += result.matches.count
            spokenSnippetLastMatchedTriggers = result.matchedTriggerPhrases
            spokenSnippetStatusMessage =
                "Expanded \(result.matches.count) spoken snippet\(result.matches.count == 1 ? "" : "s")."
            let matchedIds = result.matches.map { $0.snippetId.uuidString }.joined(separator: ",")
            diagnosticsService.log(
                .info(
                    "spoken_snippets.expand.applied:count=\(result.matches.count):elapsed_ms=\(result.elapsedMs):ids=\(matchedIds)"
                )
            )
        } else {
            spokenSnippetLastMatchedTriggers = []
            spokenSnippetStatusMessage = "No spoken snippet match in final transcript."
            diagnosticsService.log(
                .info("spoken_snippets.expand.skipped:elapsed_ms=\(result.elapsedMs)")
            )
        }

        return result.text
    }

    private func normalizedTextExpanderTrigger(_ trigger: String) -> String {
        trigger.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private func normalizedTextExpanderReplacement(_ replacement: String) -> String {
        replacement
    }

    private func isValidTextExpanderTrigger(_ trigger: String) -> Bool {
        !trigger.isEmpty && trigger.count <= 64
    }

    private func refreshTextExpanderRuntimeState() {
        refreshTextExpanderTriggerStartCharacters()

        if !textExpanderEnabled {
            textInputMonitorService.stopMonitoring()
            clearTextExpanderTrackingState(keepingCapacity: false)
            textExpanderRuntimeState = .disabled
            textExpanderStatusMessage = "Text Expander is disabled."
            return
        }

        if isListening {
            textInputMonitorService.stopMonitoring()
            clearTextExpanderTrackingState(keepingCapacity: true)
            textExpanderRuntimeState = .paused
            textExpanderStatusMessage = "Text Expander is paused while dictation is active."
            return
        }

        if textExpanderSnippets.isEmpty {
            textInputMonitorService.stopMonitoring()
            clearTextExpanderTrackingState(keepingCapacity: false)
            textExpanderRuntimeState = .paused
            textExpanderStatusMessage = "Add a snippet to start Text Expander."
            return
        }

        let inputMonitoringStatus = permissionStatuses[.inputMonitoring] ?? permissionService.status(for: .inputMonitoring)
        guard inputMonitoringStatus == .authorized else {
            textInputMonitorService.stopMonitoring()
            clearTextExpanderTrackingState(keepingCapacity: true)
            textExpanderRuntimeState = .permissionRequired
            textExpanderStatusMessage = "Input Monitoring permission is required for Text Expander."
            return
        }

        do {
            try textInputMonitorService.startMonitoring()
            textExpanderRuntimeState = .monitoring
            if textExpanderStatusMessage == nil || textExpanderStatusMessage?.isEmpty == true {
                textExpanderStatusMessage = "Monitoring text input for snippet triggers."
            }
        } catch {
            textInputMonitorService.stopMonitoring()
            clearTextExpanderTrackingState(keepingCapacity: true)
            textExpanderRuntimeState = .failed
            textExpanderStatusMessage = "Unable to start Text Expander monitoring."
            diagnosticsService.log(.error("text_expander.monitor.start_failed"))
        }
    }

    private func attemptTextExpansion(boundaryText: String?, targetAppBundleId: String?) -> Bool {
        let trackDetailedMetrics = developerModeEnabled
        let resolution = textExpansionEngine.resolve(
            in: textExpanderInputBuffer,
            snippets: textExpanderSnippets,
            targetAppBundleId: targetAppBundleId
        )

        switch resolution {
        case .match(let match):
            if trackDetailedMetrics {
                textExpanderMatchCount += 1
            }
            executeTextExpansion(match: match, boundaryText: boundaryText, targetAppBundleId: targetAppBundleId)
            return true
        case .noMatch(let reason):
            if trackDetailedMetrics {
                textExpanderSkipCount += 1
            }
            switch reason {
            case .emptyBuffer, .noEnabledSnippets, .noTriggerMatch:
                break
            case .appFiltered:
                logThrottledDiagnostic(
                    .info("text_expander.skip.app_filtered"),
                    key: "text_expander.skip.app_filtered",
                    minimumIntervalMs: 10_000,
                    developerModeOnly: true
                )
            case .boundaryMismatch:
                logThrottledDiagnostic(
                    .info("text_expander.skip.boundary_mismatch"),
                    key: "text_expander.skip.boundary_mismatch",
                    minimumIntervalMs: 10_000,
                    developerModeOnly: true
                )
            }
            return false
        }
    }

    private func executeTextExpansion(
        match: TextExpansionMatch,
        boundaryText: String?,
        targetAppBundleId: String?
    ) {
        guard let replacementService = insertionService as? TextExpansionInsertionService else {
            textExpanderSkipCount += 1
            textExpanderStatusMessage = "Text expansion service unavailable."
            diagnosticsService.log(.error("text_expander.replace.service_unavailable"))
            return
        }

        let startMs = currentTimestampMs()
        let resolvedReplacement = resolvedTextExpanderReplacement(
            from: match.replacement,
            arguments: match.arguments,
            argumentValues: match.argumentValues,
            timestampMs: startMs
        )
        textExpanderSuppressedUntilMs = startMs + textExpanderRecursionSuppressWindowMs

        do {
            try replacementService.replaceRecentlyTypedText(
                triggerLength: match.triggerLength,
                boundaryText: boundaryText,
                replacementText: resolvedReplacement,
                targetAppBundleId: targetAppBundleId,
                allowFallback: fallbackInsertionEnabled
            )
            textExpanderExpansionCount += 1
            textExpanderLastExpandedTrigger = match.trigger
            textExpanderLastExpansionLatencyMs = Int(max(0, currentTimestampMs() - startMs))
            textExpanderStatusMessage = "Expanded \(match.trigger)"
            insertionState = .success
            insertionStatusMessage = "Text expansion inserted."
            armPostInsertUndoWindow(
                text: resolvedReplacement + (boundaryText ?? ""),
                targetAppBundleId: targetAppBundleId
            )
            diagnosticsService.log(.info("text_expander.expand.success:\(match.trigger)"))
        } catch {
            textExpanderSkipCount += 1
            insertionState = .failed
            insertionStatusMessage = "Text expansion insertion failed."
            textExpanderStatusMessage = "Expansion failed for \(match.trigger)"
            setError(
                "Text expansion failed for trigger \(match.trigger).",
                sessionId: nil,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry insertion or disable Text Expander for this app."
            )
            diagnosticsService.log(.error("text_expander.expand.failed:\(match.trigger)"))
        }
    }

    private func textExpanderShouldCapture(character: Character) -> Bool {
        guard
            character.unicodeScalars.allSatisfy({ !CharacterSet.controlCharacters.contains($0) })
        else {
            return false
        }
        return textExpanderBoundaryText(for: character, keyCode: nil) == nil
    }

    private func textExpanderBoundaryText(for character: Character, keyCode: UInt16?) -> String? {
        if let keyCode {
            switch keyCode {
            case 49:
                return " "
            case 48:
                return "\t"
            case 36, 76:
                return "\n"
            default:
                break
            }
        }

        switch character {
        case " ":
            return " "
        case "\t":
            return "\t"
        case "\n", "\r":
            return "\n"
        case ".", ",", "!", "?":
            return String(character)
        default:
            return nil
        }
    }

    private func textExpanderShouldCaptureBoundaryText(_ boundaryText: String) -> Bool {
        boundaryText == " " || boundaryText == "\t"
    }

    private func refreshTextExpanderTriggerStartCharacters() {
        textExpanderTriggerStartCharacters = Set(
            textExpanderSnippets
                .filter { $0.isEnabled }
                .compactMap { $0.normalizedTrigger.first }
        )
    }

    private func textExpanderShouldStartTracking(with character: Character) -> Bool {
        textExpanderTriggerStartCharacters.contains(character)
    }

    private func clearTextExpanderTrackingState(keepingCapacity: Bool) {
        textExpanderInputBuffer.removeAll(keepingCapacity: keepingCapacity)
        textExpanderBufferedBoundaryContext = nil
    }

    private static func normalizedAppearanceMode(_ mode: AppearanceMode) -> AppearanceMode {
        mode == .system ? .dark : mode
    }

    private static func snippetSortOrder(lhs: TextExpanderSnippet, rhs: TextExpanderSnippet) -> Bool {
        if lhs.isEnabled != rhs.isEnabled {
            return lhs.isEnabled && !rhs.isEnabled
        }
        if lhs.trigger.lowercased() != rhs.trigger.lowercased() {
            return lhs.trigger.lowercased() < rhs.trigger.lowercased()
        }
        return lhs.createdAtMs < rhs.createdAtMs
    }

    private func resolvedTextExpanderReplacement(
        from template: String,
        arguments: String?,
        argumentValues: [String],
        timestampMs: Int64
    ) -> String {
        let date = Date(timeIntervalSince1970: Double(timestampMs) / 1000)
        let tokenValues: [(token: String, value: String)] = [
            ("{{date}}", Self.textExpanderDateFormatter.string(from: date)),
            ("{{time}}", Self.textExpanderTimeFormatter.string(from: date)),
            ("{{datetime}}", Self.textExpanderDateTimeFormatter.string(from: date)),
            ("{{args}}", arguments?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""),
        ]

        var resolved = template
        for token in tokenValues {
            resolved = resolved.replacingOccurrences(of: token.token, with: token.value)
        }
        let mutable = NSMutableString(string: resolved)
        let fullRange = NSRange(location: 0, length: mutable.length)
        let matches = Self.textExpanderPositionalArgumentRegex.matches(
            in: resolved,
            options: [],
            range: fullRange
        )
        for match in matches.reversed() {
            guard match.numberOfRanges >= 2 else { continue }
            let rawIndex = (resolved as NSString).substring(with: match.range(at: 1))
            guard let index = Int(rawIndex), index > 0 else {
                mutable.replaceCharacters(in: match.range, with: "")
                continue
            }
            let replacement = index <= argumentValues.count ? argumentValues[index - 1] : ""
            mutable.replaceCharacters(in: match.range, with: replacement)
        }
        return String(mutable)
    }

    private func seedStarterTextExpanderSnippetsIfNeeded() {
        guard textExpanderStore is FileTextExpanderStore else { return }

        let existingTriggers = Set(textExpanderSnippets.map { $0.normalizedTrigger.lowercased() })
        let missingTemplates = Self.starterTextExpanderSnippets.filter { template in
            !existingTriggers.contains(template.trigger.lowercased())
        }
        guard !missingTemplates.isEmpty else { return }

        let baseTimestampMs = currentTimestampMs()
        for (index, template) in missingTemplates.enumerated() {
            let timestampMs = baseTimestampMs + Int64(index)
            textExpanderSnippets.append(
                TextExpanderSnippet(
                    trigger: template.trigger,
                    replacement: template.replacement,
                    isEnabled: true,
                    appFilter: .allowAll,
                    createdAtMs: timestampMs,
                    updatedAtMs: timestampMs
                )
            )
        }
        textExpanderSnippets.sort(by: Self.snippetSortOrder)

        do {
            textExpanderStore.snippets = textExpanderSnippets
            try textExpanderStore.save()
            diagnosticsService.log(.info("text_expander.snippets.seeded:\(missingTemplates.count)"))
        } catch {
            diagnosticsService.log(.error("text_expander.snippets.seed_failed"))
        }
    }

    private func setError(
        _ message: String,
        sessionId: UUID?,
        code: String,
        recoverable: Bool,
        recommendedAction: String?
    ) {
        let errorEvent = ErrorEvent(
            sessionId: sessionId,
            timestampMs: currentTimestampMs(),
            code: code,
            message: message,
            recoverable: recoverable,
            recommendedAction: recommendedAction
        )

        lastError = message
        currentErrorEvent = errorEvent
        sessionState = .failed(sessionId: sessionId)
        appendEvent(.error(errorEvent))
        appendError(errorEvent)
        let recommendation = recommendedAction ?? "none"
        diagnosticsService.log(
            .error("[\(code)] recoverable=\(recoverable) action=\(recommendation) message=\(message)")
        )
    }

    private func setPermissionOnboardingCompleted(_ isCompleted: Bool, source: ConfigUpdateSource) {
        var config = configStore.config
        guard config.didCompletePermissionOnboarding != isCompleted else { return }

        config.didCompletePermissionOnboarding = isCompleted
        configStore.config = config
        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(didCompletePermissionOnboarding: isCompleted),
                source: source
            )
            diagnosticsService.log(.info("config.update.didCompletePermissionOnboarding:\(isCompleted)"))
        } catch {
            setError(
                "Unable to save permission onboarding state.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    private func persistSettingsUpdate(
        patch: ConfigPatch,
        savingMessage: String,
        successMessage: String,
        failureMessage: String,
        diagnosticsKey: String
    ) {
        markSettingsSaving(savingMessage)
        do {
            try configStore.save()
            appendConfigUpdateCommand(patch: patch, source: .settings)
            markSettingsSaved(successMessage)
            if currentErrorEvent?.code == FlowErrorCode.configSaveFailed.rawValue {
                clearError()
            }
            diagnosticsService.log(.info(diagnosticsKey))
        } catch {
            markSettingsFailed(failureMessage)
            setError(
                failureMessage,
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    private func markSettingsSaving(_ message: String) {
        settingsPersistenceState = .saving
        settingsPersistenceMessage = message
    }

    private func markSettingsSaved(_ message: String) {
        settingsPersistenceState = .saved
        settingsPersistenceMessage = message
        settingsUpdateCount += 1
    }

    private func markSettingsFailed(_ message: String) {
        settingsPersistenceState = .failed
        settingsPersistenceMessage = message
    }

    private func appendConfigUpdateCommand(patch: ConfigPatch, source: ConfigUpdateSource) {
        appendCommand(
            .configUpdate(
                ConfigUpdateCommand(
                    sessionId: UUID(),
                    timestampMs: currentTimestampMs(),
                    patch: patch,
                    source: source
                )
            )
        )
    }

    private func firstBlockedPermission(in missing: [PermissionKind]) -> PermissionKind? {
        missing.first { kind in
            let status = permissionStatuses[kind] ?? .notDetermined
            return status == .denied || status == .restricted
        }
    }

    private func recoveryMessage(for kind: PermissionKind) -> String {
        "\(kind.displayName) access is blocked. Open System Settings and grant access to continue dictation."
    }

    private func refreshDiagnosticsSnapshotInternal(reportFailure: Bool, successMessage: String?) {
        diagnosticsOperationState = .active
        diagnosticsStatusMessage = "Refreshing diagnostics..."

        do {
            _ = try diagnosticsService.pruneExpiredRecords()
            diagnosticsRecords = diagnosticsService.recentRecords(limit: 25)
            diagnosticsLogFilePath = diagnosticsService.logFileURL()?.path
            diagnosticsOperationState = successMessage == nil ? .idle : .success
            diagnosticsStatusMessage = successMessage
            if currentErrorEvent?.code == FlowErrorCode.diagnosticsOperationFailed.rawValue {
                clearError()
            }
        } catch {
            diagnosticsOperationState = .failed
            diagnosticsStatusMessage = "Unable to refresh diagnostics."
            guard reportFailure else { return }
            setError(
                "Unable to refresh diagnostics.",
                sessionId: nil,
                code: FlowErrorCode.diagnosticsOperationFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry refresh from Diagnostics settings."
            )
        }
    }

    private var diagnosticsCollectionEnabled: Bool {
        guard let configurable = diagnosticsService as? DiagnosticsRuntimeConfigurableService else {
            return true
        }
        return configurable.isLoggingEnabled
    }

    private func configureDiagnosticsMode(refreshSnapshotOnEnable: Bool) {
        guard let configurable = diagnosticsService as? DiagnosticsRuntimeConfigurableService else {
            return
        }

        configurable.setLoggingEnabled(developerModeEnabled)

        guard developerModeEnabled else {
            diagnosticsRecords = []
            diagnosticsLogFilePath = nil
            diagnosticsLastExportPath = nil
            diagnosticsOperationState = .idle
            diagnosticsStatusMessage = "Diagnostics are paused while Developer Mode is off."
            return
        }

        guard refreshSnapshotOnEnable else { return }
        refreshDiagnosticsSnapshotInternal(
            reportFailure: false,
            successMessage: "Developer diagnostics enabled."
        )
    }

    private func runPrivacyRetentionMaintenanceInternal(
        reportFailure: Bool,
        successMessageOverride: String?
    ) {
        privacyRetentionState = .active
        privacyRetentionMessage = "Running privacy and retention checks..."

        do {
            let snippetPruned = pruneExpiredTranscriptSnippets()
            let diagnosticsPruned: Int
            if diagnosticsCollectionEnabled {
                diagnosticsPruned = try diagnosticsService.pruneExpiredRecords()
                diagnosticsRecords = diagnosticsService.recentRecords(limit: 25)
                diagnosticsLogFilePath = diagnosticsService.logFileURL()?.path
            } else {
                diagnosticsPruned = 0
                diagnosticsRecords = []
                diagnosticsLogFilePath = nil
            }
            lastSnippetPruneCount = snippetPruned
            lastDiagnosticsPruneCount = diagnosticsPruned

            let (rawStatus, rawMessage) = evaluateRawAudioStoragePolicy()
            rawAudioStorageStatus = rawStatus
            rawAudioStorageMessage = rawMessage

            guard rawStatus != .nonCompliant else {
                privacyRetentionState = .failed
                privacyRetentionMessage = "Raw audio storage policy check failed."
                if reportFailure {
                    setError(
                        "Raw audio storage is enabled by the active speech service.",
                        sessionId: nil,
                        code: FlowErrorCode.privacyRetentionCheckFailed.rawValue,
                        recoverable: true,
                        recommendedAction: "Use a speech service that keeps raw audio storage disabled."
                    )
                }
                diagnosticsService.log(.error("privacy.raw_audio.non_compliant"))
                return
            }

            privacyRetentionState = .success
            if let successMessageOverride {
                privacyRetentionMessage = successMessageOverride
            } else {
                privacyRetentionMessage =
                    "Privacy baseline verified. Pruned \(snippetPruned) snippets and \(diagnosticsPruned) diagnostics entries."
            }

            if currentErrorEvent?.code == FlowErrorCode.privacyRetentionCheckFailed.rawValue {
                clearError()
            }
            diagnosticsService.log(.info("privacy.retention.verified"))
        } catch {
            privacyRetentionState = .failed
            privacyRetentionMessage = "Unable to run privacy and retention checks."
            guard reportFailure else { return }
            setError(
                "Unable to run privacy and retention checks.",
                sessionId: nil,
                code: FlowErrorCode.privacyRetentionCheckFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry from Privacy settings."
            )
        }
    }

    private func evaluateRawAudioStoragePolicy() -> (RawAudioStorageStatus, String) {
        guard let policyService = speechService as? RawAudioStoragePolicyReportingSpeechService else {
            return (
                .unsupported,
                "Raw audio policy is unavailable for the active speech service. Flow defaults to no audio persistence."
            )
        }

        if policyService.storesRawAudioByDefault {
            return (.nonCompliant, "Raw audio storage is enabled by the active speech service.")
        }
        return (.compliant, "Raw audio storage is disabled by default.")
    }

    private func applySpeechLanguagePreference() {
        guard let configurable = speechService as? LanguageConfigurableSpeechService else {
            diagnosticsService.log(.error("speech.language.service_capability_unavailable"))
            return
        }

        guard configurable.languageCode != languageCode else { return }
        configurable.setLanguageCode(languageCode)
        diagnosticsService.log(.info("speech.language.applied:\(languageCode)"))
    }

    private func applyOnDeviceRecognitionPreference() {
        guard let configurable = speechService as? OnDeviceRecognitionConfigurableSpeechService else {
            if preferOnDeviceRecognition {
                onDeviceRecognitionStatus = .preferredFallback
                onDeviceRecognitionMessage =
                    "On-device recognition preference is enabled, but capability is unavailable in the current speech service."
                diagnosticsService.log(.error("on_device.preference.service_capability_unavailable"))
            } else {
                onDeviceRecognitionStatus = .disabled
                onDeviceRecognitionMessage = "On-device recognition preference is disabled."
                diagnosticsService.log(.info("on_device.preference.disabled"))
            }
            return
        }

        configurable.setPrefersOnDeviceRecognition(preferOnDeviceRecognition)
        guard preferOnDeviceRecognition else {
            onDeviceRecognitionStatus = .disabled
            onDeviceRecognitionMessage = "On-device recognition preference is disabled."
            diagnosticsService.log(.info("on_device.preference.disabled"))
            return
        }

        if configurable.supportsOnDeviceRecognition {
            onDeviceRecognitionStatus = .preferredAndAvailable
            onDeviceRecognitionMessage = "On-device recognition is active."
            diagnosticsService.log(.info("on_device.preference.available"))
        } else {
            onDeviceRecognitionStatus = .preferredFallback
            onDeviceRecognitionMessage =
                "On-device recognition is unavailable for this speech configuration. Using fallback recognition."
            diagnosticsService.log(.error("on_device.preference.unavailable_fallback"))
        }
    }

    private func refreshPerformanceBaselineInternal(silentSuccess: Bool) {
        performanceBaselineState = .evaluating
        let sample = performanceSamplingService.captureSample(timestampMs: currentTimestampMs())
        performanceLastCPUPercent = sample.cpuPercent
        performanceLastMemoryMB = sample.memoryMB

        performanceFirstPartialP50Ms = percentile(firstPartialLatencyHistoryMs, percentile: 50)
        performanceFirstPartialP95Ms = percentile(firstPartialLatencyHistoryMs, percentile: 95)

        let cpuBudget = isListening ? performanceBudget.activeCPUPercent : performanceBudget.idleCPUPercent
        var reasons: [String] = []
        var severeViolationCount = 0

        if let p50 = performanceFirstPartialP50Ms, p50 > performanceBudget.firstPartialP50Ms {
            reasons.append("Latency p50 \(p50)ms > \(performanceBudget.firstPartialP50Ms)ms")
            if p50 >= performanceBudget.firstPartialP50Ms + 120 {
                severeViolationCount += 1
            }
        }
        if let p95 = performanceFirstPartialP95Ms, p95 > performanceBudget.firstPartialP95Ms {
            reasons.append("Latency p95 \(p95)ms > \(performanceBudget.firstPartialP95Ms)ms")
            if p95 >= performanceBudget.firstPartialP95Ms + 200 {
                severeViolationCount += 1
            }
        }
        if let cpu = sample.cpuPercent, cpu > cpuBudget {
            reasons.append(
                String(format: "CPU %.1f%% > %.1f%% %@", cpu, cpuBudget, isListening ? "(active)" : "(idle)")
            )
            if cpu > cpuBudget * 1.5 {
                severeViolationCount += 1
            }
        }
        if let memory = sample.memoryMB, memory > performanceBudget.maxMemoryMB {
            reasons.append(
                String(format: "Memory %.0fMB > %.0fMB", memory, performanceBudget.maxMemoryMB)
            )
            if memory > performanceBudget.maxMemoryMB * 1.2 {
                severeViolationCount += 1
            }
        }

        performanceOverBudgetReasons = reasons
        performanceRefreshCount += 1

        if reasons.isEmpty {
            performanceBaselineState = firstPartialLatencyHistoryMs.isEmpty ? .idle : .healthy
            if firstPartialLatencyHistoryMs.isEmpty {
                performanceStatusMessage = "Run a dictation session to build latency baseline metrics."
            } else {
                performanceStatusMessage = "Performance baseline is within target budgets."
            }
            diagnosticsService.log(.info("performance.baseline.ok"))
            return
        }

        if severeViolationCount >= 2 || reasons.count >= 3 {
            performanceBaselineState = .critical
            performanceStatusMessage =
                "Performance budget exceeded. Switch to Efficiency profile and retry."
            diagnosticsService.log(.error("performance.baseline.critical:\(reasons.joined(separator: " | "))"))
            return
        }

        performanceBaselineState = .warning
        performanceStatusMessage = "Performance drift detected. Review settings or switch profile."
        diagnosticsService.log(.info("performance.baseline.warning:\(reasons.joined(separator: " | "))"))
    }

    private func recordFirstPartialLatency(_ latencyMs: Int) {
        firstPartialLatencyHistoryMs.append(latencyMs)
        if firstPartialLatencyHistoryMs.count > maxLatencyHistory {
            firstPartialLatencyHistoryMs.removeFirst(firstPartialLatencyHistoryMs.count - maxLatencyHistory)
        }
    }

    private func percentile(_ values: [Int], percentile: Double) -> Int? {
        guard !values.isEmpty else { return nil }
        let sorted = values.sorted()
        let normalized = max(0, min(percentile, 100)) / 100
        let index = Int(round((Double(sorted.count - 1)) * normalized))
        return sorted[index]
    }

    private func shouldEmitPartialProtocolEvent(stability: Double) -> Bool {
        switch performanceProfile {
        case .lowLatency, .balanced:
            return true
        case .efficiency:
            return partialUpdateCount % 2 == 0 || stability >= 0.9
        }
    }

    private func shouldLogPartialDiagnostic(stability: Double) -> Bool {
        guard developerModeEnabled else { return false }
        if performanceBaselineState == .critical {
            return partialUpdateCount % 8 == 0 || stability >= 0.95
        }
        switch performanceProfile {
        case .lowLatency:
            return true
        case .balanced:
            return partialUpdateCount % 2 == 0 || stability >= 0.9
        case .efficiency:
            return partialUpdateCount % 4 == 0 || stability >= 0.95
        }
    }

    private func logThrottledDiagnostic(
        _ event: DiagnosticsEvent,
        key: String,
        minimumIntervalMs: Int64,
        developerModeOnly: Bool
    ) {
        if developerModeOnly && !developerModeEnabled {
            return
        }

        let now = currentTimestampMs()
        if let lastTimestampMs = throttledDiagnosticsLogTimestampMsByKey[key],
            now - lastTimestampMs < minimumIntervalMs
        {
            return
        }
        throttledDiagnosticsLogTimestampMsByKey[key] = now
        diagnosticsService.log(event)
    }

    private func performAccessibilityInsertion(
        text: String,
        sessionId: UUID,
        targetAppBundleId: String?,
        isAutoCommit: Bool,
        updatesFinalCommitState: Bool
    ) {
        lastInsertionMethod = .accessibility
        lastInsertionTargetAppBundleId = targetAppBundleId
        lastInsertedText = text
        insertionAttemptCount += 1
        insertionState = .inserting
        insertionStatusMessage = "Inserting transcript via Accessibility..."
        fallbackStatusMessage = nil

        guard accessibilityInsertionEnabled else {
            insertionState = .failed
            insertionStatusMessage = "Accessibility insertion is disabled."
            if updatesFinalCommitState {
                finalTranscriptCommitState = .failed
                finalTranscriptCommitMessage = "Final transcript captured, insertion skipped."
            }
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: false,
                        method: .accessibility,
                        targetAppBundleId: targetAppBundleId,
                        errorCode: "accessibility_insertion_disabled"
                    )
                )
            )
            armFallbackBuffer(text: text, targetAppBundleId: targetAppBundleId)
            setError(
                "Accessibility insertion is disabled.",
                sessionId: sessionId,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Enable accessibility insertion in settings."
            )
            diagnosticsService.log(.error("insertion.accessibility.disabled"))
            return
        }

        do {
            if let targetedInsertion = insertionService as? TargetedInsertionService {
                try targetedInsertion.insert(text: text, targetAppBundleId: targetAppBundleId)
            } else {
                try insertionService.insert(text: text)
            }
            lastError = nil
            currentErrorEvent = nil
            lastCompletedSessionId = sessionId
            insertionState = .success
            insertionStatusMessage = "Inserted into the focused app via Accessibility."
            if updatesFinalCommitState {
                finalTranscriptCommitState = .committed
                finalTranscriptCommitMessage = "Final transcript inserted."
            }
            clearFallbackBuffer(reason: "accessibility insertion succeeded")
            armPostInsertUndoWindow(text: text, targetAppBundleId: targetAppBundleId)
            if !isListening {
                sessionState = .completed(sessionId: sessionId)
            }
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: true,
                        method: .accessibility,
                        targetAppBundleId: targetAppBundleId
                    )
                )
            )
            let source = isAutoCommit ? "stop_auto_commit" : "manual_or_service"
            diagnosticsService.log(.info("insertion.result.success:\(source)"))
        } catch {
            insertionState = .failed
            insertionStatusMessage = "Accessibility insertion failed."
            if updatesFinalCommitState {
                finalTranscriptCommitState = .failed
                finalTranscriptCommitMessage = "Final transcript captured, insertion failed."
            }
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: false,
                        method: .accessibility,
                        targetAppBundleId: targetAppBundleId,
                        errorCode: FlowErrorCode.insertionFailed.rawValue
                    )
                )
            )
            armFallbackBuffer(text: text, targetAppBundleId: targetAppBundleId)

            if autoFallbackOnInsertionFailure, fallbackInsertionEnabled {
                if executeFallbackInsert(
                    text: text,
                    sessionId: sessionId,
                    targetAppBundleId: targetAppBundleId
                ) {
                    if updatesFinalCommitState {
                        finalTranscriptCommitState = .committed
                        finalTranscriptCommitMessage = "Final transcript inserted via fallback."
                    }
                    return
                }

                if executeFallbackCopy(
                    text: text,
                    sessionId: sessionId,
                    targetAppBundleId: targetAppBundleId
                ) {
                    if updatesFinalCommitState {
                        finalTranscriptCommitState = .committed
                        finalTranscriptCommitMessage = "Final transcript copied for manual paste."
                    }
                    return
                }
            }

            setError(
                "Insertion failed: \(error.localizedDescription)",
                sessionId: sessionId,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Use fallback insertion or copy transcript."
            )
            diagnosticsService.log(.error("insertion.result.failure"))
        }
    }

    private func armFallbackBuffer(text: String, targetAppBundleId: String?) {
        guard fallbackInsertionEnabled else {
            fallbackInsertionState = .idle
            fallbackStatusMessage = "Fallback insertion is disabled."
            fallbackBufferText = text
            fallbackTargetAppBundleId = targetAppBundleId
            return
        }
        fallbackBufferText = text
        fallbackTargetAppBundleId = targetAppBundleId
        fallbackInsertionState = .available
        fallbackStatusMessage = "Fallback ready: insert again or copy transcript."
        diagnosticsService.log(.info("fallback.buffer.armed"))
    }

    private func clearFallbackBuffer(reason: String) {
        fallbackBufferText = nil
        fallbackTargetAppBundleId = nil
        fallbackInsertionState = .idle
        fallbackStatusMessage = "No fallback action needed."
        diagnosticsService.log(.info("fallback.buffer.cleared:\(reason)"))
    }

    @discardableResult
    private func executeFallbackInsert(
        text: String,
        sessionId: UUID,
        targetAppBundleId: String?
    ) -> Bool {
        fallbackInsertionState = .inserting
        fallbackStatusMessage = "Inserting using fallback path..."
        fallbackInsertCount += 1

        do {
            try fallbackInsertionService.insertUsingFallback(text: text, targetAppBundleId: targetAppBundleId)
            lastError = nil
            currentErrorEvent = nil
            insertionState = .success
            insertionStatusMessage = "Fallback insertion succeeded."
            lastInsertionMethod = .fallback
            lastInsertionTargetAppBundleId = targetAppBundleId
            lastInsertedText = text
            fallbackInsertionState = .inserted
            fallbackStatusMessage = "Fallback insertion completed."
            armPostInsertUndoWindow(text: text, targetAppBundleId: targetAppBundleId)
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: true,
                        method: .fallback,
                        targetAppBundleId: targetAppBundleId
                    )
                )
            )
            diagnosticsService.log(.info("insertion.fallback.insert.success"))
            return true
        } catch {
            insertionState = .failed
            insertionStatusMessage = "Fallback insertion failed."
            fallbackInsertionState = .failed
            fallbackStatusMessage = "Fallback insertion failed."
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: false,
                        method: .fallback,
                        targetAppBundleId: targetAppBundleId,
                        errorCode: "fallback_insert_failed"
                    )
                )
            )
            setError(
                "Fallback insertion failed: \(error.localizedDescription)",
                sessionId: sessionId,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Copy transcript and paste manually."
            )
            diagnosticsService.log(.error("insertion.fallback.insert.failure"))
            return false
        }
    }

    @discardableResult
    private func executeFallbackCopy(
        text: String,
        sessionId: UUID,
        targetAppBundleId: String?
    ) -> Bool {
        fallbackInsertionState = .copying
        fallbackStatusMessage = "Copying transcript to clipboard..."
        fallbackCopyCount += 1

        do {
            try fallbackInsertionService.copyToClipboard(text: text)
            lastError = nil
            currentErrorEvent = nil
            insertionState = .success
            insertionStatusMessage = "Transcript copied for manual paste."
            lastInsertionMethod = .fallback
            lastInsertionTargetAppBundleId = targetAppBundleId
            lastInsertedText = text
            fallbackInsertionState = .copied
            fallbackStatusMessage = "Copied transcript to clipboard."
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: true,
                        method: .fallback,
                        targetAppBundleId: targetAppBundleId
                    )
                )
            )
            diagnosticsService.log(.info("insertion.fallback.copy.success"))
            return true
        } catch {
            insertionState = .failed
            insertionStatusMessage = "Fallback copy failed."
            fallbackInsertionState = .failed
            fallbackStatusMessage = "Fallback copy failed."
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: false,
                        method: .fallback,
                        targetAppBundleId: targetAppBundleId,
                        errorCode: "fallback_copy_failed"
                    )
                )
            )
            setError(
                "Fallback copy failed: \(error.localizedDescription)",
                sessionId: sessionId,
                code: FlowErrorCode.insertionFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry fallback copy or manual retry."
            )
            diagnosticsService.log(.error("insertion.fallback.copy.failure"))
            return false
        }
    }

    private func armPostInsertUndoWindow(text: String, targetAppBundleId: String?) {
        guard postInsertUndoEnabled else {
            clearPostInsertUndoWindow(reason: "post-insert undo disabled")
            return
        }

        let normalizedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else { return }
        postInsertUndoLastText = normalizedText
        postInsertUndoTargetAppBundleId = targetAppBundleId
        postInsertUndoExpiresAtMs = currentTimestampMs() + postInsertUndoWindowMs
        postInsertUndoState = .available
        postInsertUndoRemainingMs = Int(postInsertUndoWindowMs)
        postInsertUndoMessage = "Undo available for \(postInsertUndoWindowMs) ms."
        diagnosticsService.log(.info("post_insert_undo.armed"))
    }

    private func clearPostInsertUndoWindow(reason: String, keepMessage: Bool = false) {
        postInsertUndoExpiresAtMs = nil
        postInsertUndoTargetAppBundleId = nil
        postInsertUndoRemainingMs = nil
        if !keepMessage {
            postInsertUndoState = .idle
            postInsertUndoMessage = nil
        }
        diagnosticsService.log(.info("post_insert_undo.cleared:\(reason)"))
    }

    private func currentSessionDurationMs() -> Int {
        guard let startedAt = dictationStartedAtMs else { return 0 }
        return Int(max(0, currentTimestampMs() - startedAt))
    }

    private func appendTranscriptSnippet(text: String, sessionId: UUID, timestampMs: Int64) {
        pruneExpiredTranscriptSnippets(referenceTimestampMs: timestampMs)
        recentTranscriptSnippets.insert(
            TranscriptSnippet(sessionId: sessionId, text: text, timestampMs: timestampMs),
            at: 0
        )
        if recentTranscriptSnippets.count > maxRecentSnippetHistory {
            recentTranscriptSnippets.removeLast(recentTranscriptSnippets.count - maxRecentSnippetHistory)
        }
        recentSnippetActionState = .idle
        recentSnippetActionMessage = nil
    }

    @discardableResult
    private func pruneExpiredTranscriptSnippets(referenceTimestampMs: Int64? = nil) -> Int {
        let timestampMs = referenceTimestampMs ?? currentTimestampMs()
        let expirationCutoff = timestampMs - snippetRetentionWindowMs
        let beforeCount = recentTranscriptSnippets.count
        recentTranscriptSnippets.removeAll { snippet in
            snippet.timestampMs < expirationCutoff
        }
        if let copiedSnippetId = lastCopiedSnippetId,
            recentTranscriptSnippets.contains(where: { $0.id == copiedSnippetId }) == false
        {
            lastCopiedSnippetId = nil
        }
        return beforeCount - recentTranscriptSnippets.count
    }

    private func markSessionFinalized(_ sessionId: UUID) {
        guard finalizedSessionIds.insert(sessionId).inserted else { return }
        finalizedSessionOrder.append(sessionId)
        if finalizedSessionOrder.count > maxProtocolHistory {
            let overflowCount = finalizedSessionOrder.count - maxProtocolHistory
            let overflow = finalizedSessionOrder.prefix(overflowCount)
            for staleSessionId in overflow {
                finalizedSessionIds.remove(staleSessionId)
            }
            finalizedSessionOrder.removeFirst(overflowCount)
        }
    }

    private func updateAdaptiveTriggerCoaching(
        stopReason: DictationStopReason,
        sessionDurationMs: Int,
        didCaptureTranscript: Bool
    ) {
        guard adaptiveTriggerCoachingEnabled else {
            adaptiveTriggerCoachingState = .disabled
            adaptiveTriggerCoachingMessage = "Adaptive trigger coaching is disabled."
            adaptiveTriggerCoachingTip = nil
            adaptiveTriggerShortFailureStreak = 0
            return
        }

        let isShortSession = sessionDurationMs <= adaptiveTriggerRules.shortSessionThresholdMs
        let isFailedSession = !didCaptureTranscript || stopReason != .userRelease

        if isShortSession && isFailedSession {
            adaptiveTriggerShortFailureStreak += 1

            guard adaptiveTriggerShortFailureStreak >= adaptiveTriggerRules.repeatedFailureThreshold else {
                let remaining = adaptiveTriggerRules.repeatedFailureThreshold - adaptiveTriggerShortFailureStreak
                adaptiveTriggerCoachingState = .monitoring
                adaptiveTriggerCoachingTip = nil
                adaptiveTriggerCoachingMessage =
                    "Monitoring trigger quality (\(remaining) more short failed session\(remaining == 1 ? "" : "s") before coaching)."
                diagnosticsService.log(
                    .info("adaptive_trigger.monitoring.streak=\(adaptiveTriggerShortFailureStreak)")
                )
                return
            }

            guard
                let tip = AdaptiveTriggerCoachingResolver.resolveTip(
                    stopReason: stopReason,
                    didCaptureTranscript: didCaptureTranscript,
                    shortFailureStreak: adaptiveTriggerShortFailureStreak,
                    timestampMs: currentTimestampMs()
                )
            else {
                adaptiveTriggerCoachingState = .failed
                adaptiveTriggerCoachingTip = nil
                adaptiveTriggerCoachingMessage =
                    "Unable to generate a coaching tip for this trigger pattern."
                diagnosticsService.log(.error("adaptive_trigger.tip.unresolved_pattern"))
                return
            }

            adaptiveTriggerCoachingState = .tipAvailable
            adaptiveTriggerCoachingTip = tip
            adaptiveTriggerCoachingMessage = tip.message
            adaptiveTriggerTipDisplayCount += 1
            diagnosticsService.log(
                .info("adaptive_trigger.tip.\(tip.kind.rawValue):streak=\(adaptiveTriggerShortFailureStreak)")
            )
            return
        }

        if adaptiveTriggerShortFailureStreak > 0
            || adaptiveTriggerCoachingTip != nil
            || adaptiveTriggerCoachingState == .failed
            || adaptiveTriggerCoachingState == .tipAvailable
        {
            adaptiveTriggerShortFailureStreak = 0
            adaptiveTriggerCoachingTip = nil
            adaptiveTriggerCoachingState = .resolved
            if stopReason == .userRelease && didCaptureTranscript {
                adaptiveTriggerCoachingMessage = "Great. Trigger timing looks stable again."
            } else {
                adaptiveTriggerCoachingMessage = "Trigger coaching reset after a stable session."
            }
            diagnosticsService.log(.info("adaptive_trigger.resolved"))
            return
        }

        adaptiveTriggerCoachingState = .monitoring
        adaptiveTriggerCoachingMessage = "Monitoring short trigger sessions."
    }

    private func resolveConfidenceSpans(
        for text: String,
        candidateSpans: [TranscriptConfidenceSpan]?,
        fallbackConfidence: Double?
    ) -> ConfidenceSpanResolution {
        guard confidenceHighlightingEnabled else {
            return ConfidenceSpanResolution(
                lowConfidenceSpans: [],
                inputSpanCount: candidateSpans?.count ?? 0,
                validSpanCount: 0,
                droppedSpanCount: 0,
                usedFallback: false
            )
        }
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return ConfidenceSpanResolution(
                lowConfidenceSpans: [],
                inputSpanCount: candidateSpans?.count ?? 0,
                validSpanCount: 0,
                droppedSpanCount: 0,
                usedFallback: false
            )
        }

        return ConfidenceHighlightingResolver.resolveLowConfidenceSpans(
            text: text,
            candidateSpans: candidateSpans,
            fallbackConfidence: fallbackConfidence
        )
    }

    private func updateConfidenceHighlightingStatus(
        resolution: ConfidenceSpanResolution,
        fallbackConfidence: Double?,
        isFinal: Bool
    ) {
        guard confidenceHighlightingEnabled else {
            confidenceHighlightingState = .disabled
            confidenceHighlightingMessage = "Confidence-based highlighting is disabled."
            return
        }

        if resolution.inputSpanCount > 0 &&
            resolution.validSpanCount == 0 &&
            resolution.droppedSpanCount == resolution.inputSpanCount
        {
            confidenceHighlightingState = .failed
            confidenceHighlightingMessage = "Confidence metadata was unavailable for this transcript."
            diagnosticsService.log(.error("confidence.highlighting.invalid_span_payload"))
            return
        }

        if resolution.lowConfidenceSpans.isEmpty {
            confidenceHighlightingState = isFinal ? .success : .active
            if let fallbackConfidence, fallbackConfidence < ConfidenceHighlightingResolver.defaultLowConfidenceThreshold {
                confidenceHighlightingMessage = "Low-confidence words were not isolated; review the transcript."
            } else {
                confidenceHighlightingMessage = isFinal
                    ? "No low-confidence words detected in final transcript."
                    : "No low-confidence words detected yet."
            }
            return
        }

        confidenceHighlightingState = isFinal ? .success : .active
        let count = resolution.lowConfidenceSpans.count
        let fallbackSuffix = resolution.usedFallback ? " (fallback confidence)" : ""
        confidenceHighlightingMessage =
            "\(count) low-confidence word\(count == 1 ? "" : "s") highlighted\(fallbackSuffix)."
    }

    private func protocolConfidenceSpans(
        from spans: [TranscriptConfidenceSpan]
    ) -> [ProtocolConfidenceSpan]? {
        guard confidenceHighlightingEnabled else { return nil }
        guard !spans.isEmpty else { return nil }
        return spans.map { span in
            ProtocolConfidenceSpan(
                location: span.location,
                length: span.length,
                confidence: span.confidence
            )
        }
    }

    private func appendWaveformSample(_ sample: Double) -> [Double] {
        var next = waveformSamples
        if next.count != waveformSampleCount {
            next = Array(repeating: waveformIdleLevel, count: waveformSampleCount)
        }
        if !next.isEmpty {
            next.removeFirst()
        }
        next.append(sample)
        return next
    }

    private func normalizedWaveformLevel(from inputLevel: Double) -> Double {
        let clamped = min(max(inputLevel, 0), 1)
        let curved = pow(clamped, 0.68)
        return max(waveformIdleLevel, min(1, curved))
    }

    private func userReleaseTailCaptureDelayMs(baseDelayMs: Int) -> Int {
        var delayMs = max(baseDelayMs, minimumUserReleaseTailCaptureDelayMs)

        let clampedInputLevel = min(max(inputAudioLevel, 0), 1)
        if clampedInputLevel > highInputTailCaptureThreshold {
            let range = max(0.0001, 1 - highInputTailCaptureThreshold)
            let normalizedLevel = (clampedInputLevel - highInputTailCaptureThreshold) / range
            delayMs += Int((Double(highInputTailCaptureBonusMs) * normalizedLevel).rounded())
        }

        let trailingTranscript = partialTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        if let lastCharacter = trailingTranscript.last,
            !".!?…".contains(lastCharacter)
        {
            delayMs += trailingWordTailCaptureBonusMs
        }

        return min(maximumUserReleaseTailCaptureDelayMs, delayMs)
    }

    private func showHoldToTalkFinalizingWaveform() {
        pendingHoldToTalkFinalizingHideWorkItem?.cancel()
        pendingHoldToTalkFinalizingHideWorkItem = nil
        holdToTalkFinalizingStartedAtMs = currentTimestampMs()
        isHoldToTalkFinalizingWaveformVisible = true
    }

    private func hideHoldToTalkFinalizingWaveform(immediately: Bool = false) {
        pendingHoldToTalkFinalizingHideWorkItem?.cancel()
        pendingHoldToTalkFinalizingHideWorkItem = nil

        guard !immediately else {
            isHoldToTalkFinalizingWaveformVisible = false
            holdToTalkFinalizingStartedAtMs = nil
            return
        }

        guard isHoldToTalkFinalizingWaveformVisible else {
            holdToTalkFinalizingStartedAtMs = nil
            return
        }

        guard let startedAtMs = holdToTalkFinalizingStartedAtMs else {
            isHoldToTalkFinalizingWaveformVisible = false
            return
        }

        let elapsedMs = max(0, currentTimestampMs() - startedAtMs)
        let remainingMs = holdToTalkFinalizingMinimumVisibleMs - elapsedMs
        guard remainingMs > 0 else {
            isHoldToTalkFinalizingWaveformVisible = false
            holdToTalkFinalizingStartedAtMs = nil
            return
        }

        let workItem = DispatchWorkItem { [weak self] in
            guard let self else { return }
            self.pendingHoldToTalkFinalizingHideWorkItem = nil
            self.isHoldToTalkFinalizingWaveformVisible = false
            self.holdToTalkFinalizingStartedAtMs = nil
        }
        pendingHoldToTalkFinalizingHideWorkItem = workItem
        DispatchQueue.main.asyncAfter(
            deadline: .now() + .milliseconds(Int(remainingMs)),
            execute: workItem
        )
    }

    private func resetWaveformState() {
        inputAudioLevel = 0
        waveformSamples = Array(repeating: waveformIdleLevel, count: waveformSampleCount)
        lastWaveformPublishAtMs = 0
    }

    private func clearPartialTranscriptState(resetLatency: Bool) {
        partialTranscript = ""
        partialTranscriptStability = nil
        partialTranscriptConfidenceSpans = []
        partialUpdateCount = 0
        if confidenceHighlightingEnabled {
            if lastTranscript.isEmpty {
                confidenceHighlightingState = .idle
                confidenceHighlightingMessage = "Confidence-based highlighting is enabled."
            } else {
                confidenceHighlightingState = .success
            }
        } else {
            confidenceHighlightingState = .disabled
            confidenceHighlightingMessage = "Confidence-based highlighting is disabled."
        }
        if resetLatency {
            firstPartialLatencyMs = nil
        }
    }

    private func appendCommand(_ command: FlowCommand) {
        recentCommands.append(command)
        if recentCommands.count > maxProtocolHistory {
            recentCommands.removeFirst(recentCommands.count - maxProtocolHistory)
        }
    }

    private func appendEvent(_ event: FlowEvent) {
        recentEvents.append(event)
        if recentEvents.count > maxProtocolHistory {
            recentEvents.removeFirst(recentEvents.count - maxProtocolHistory)
        }
    }

    private func appendError(_ event: ErrorEvent) {
        errorHistory.append(event)
        if errorHistory.count > maxErrorHistory {
            errorHistory.removeFirst(errorHistory.count - maxErrorHistory)
        }
    }

    private func resolvedSessionIdForEvent() -> UUID {
        if let sessionId = activeSessionId {
            return sessionId
        }
        if let sessionId = lastCompletedSessionId {
            return sessionId
        }
        let sessionId = UUID()
        lastCompletedSessionId = sessionId
        return sessionId
    }

    private func currentTimestampMs() -> Int64 {
        timestampProvider()
    }
}
