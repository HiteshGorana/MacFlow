import Combine
import Foundation

public final class AppContainer: ObservableObject {
    @Published public private(set) var isListening = false
    @Published public private(set) var lastTranscript = ""
    @Published public private(set) var lastError: String?
    @Published public private(set) var preferOnDeviceRecognition: Bool
    @Published public private(set) var onDeviceRecognitionStatus: OnDeviceRecognitionStatus = .preferredAndAvailable
    @Published public private(set) var onDeviceRecognitionMessage: String?
    @Published public private(set) var holdToTalkEnabled: Bool
    @Published public private(set) var partialTranscriptionEnabled: Bool
    @Published public private(set) var finalTranscriptCommitEnabled: Bool
    @Published public private(set) var accessibilityInsertionEnabled: Bool
    @Published public private(set) var insertionState: InsertionExecutionState = .idle
    @Published public private(set) var insertionStatusMessage: String?
    @Published public private(set) var insertionAttemptCount = 0
    @Published public private(set) var lastInsertionMethod: InsertionMethod?
    @Published public private(set) var lastInsertionTargetAppBundleId: String?
    @Published public private(set) var lastInsertedText = ""
    @Published public private(set) var isHoldToTalkActive = false
    @Published public private(set) var lastHoldToTalkDurationMs: Int?
    @Published public private(set) var partialTranscript = ""
    @Published public private(set) var partialTranscriptStability: Double?
    @Published public private(set) var partialUpdateCount = 0
    @Published public private(set) var firstPartialLatencyMs: Int?
    @Published public private(set) var finalTranscriptCommitState: FinalTranscriptCommitState = .idle
    @Published public private(set) var finalTranscriptCommitMessage: String?
    @Published public private(set) var recentTranscriptSnippets: [TranscriptSnippet] = []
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

    public let speechService: SpeechService
    public let insertionService: InsertionService
    public let permissionService: PermissionService
    public let diagnosticsService: DiagnosticsService
    public let configStore: ConfigStore
    private let maxProtocolHistory = 50
    private let maxErrorHistory = 50
    private let maxRecentSnippetHistory = 3
    private let snippetRetentionWindowMs: Int64 = 86_400_000
    private var holdToTalkStartedAtMs: Int64?
    private var dictationStartedAtMs: Int64?
    private var activeTargetAppBundleId: String?
    private var finalizedSessionIds = Set<UUID>()
    private var finalizedSessionOrder: [UUID] = []
    private let timestampProvider: () -> Int64

    public init(
        speechService: SpeechService = StubSpeechService(),
        insertionService: InsertionService = StubInsertionService(),
        permissionService: PermissionService = StubPermissionService(),
        diagnosticsService: DiagnosticsService = LocalDiagnosticsService(),
        configStore: ConfigStore = InMemoryConfigStore(),
        timestampProvider: @escaping () -> Int64 = {
            Int64(Date().timeIntervalSince1970 * 1000)
        }
    ) {
        self.speechService = speechService
        self.insertionService = insertionService
        self.permissionService = permissionService
        self.diagnosticsService = diagnosticsService
        self.configStore = configStore
        self.timestampProvider = timestampProvider
        self.preferOnDeviceRecognition = configStore.config.preferOnDeviceRecognition
        self.holdToTalkEnabled = configStore.config.holdToTalkEnabled
        self.partialTranscriptionEnabled = configStore.config.partialTranscriptionEnabled
        self.finalTranscriptCommitEnabled = configStore.config.finalTranscriptCommitEnabled
        self.accessibilityInsertionEnabled = configStore.config.accessibilityInsertionEnabled

        if let streamingService = speechService as? PartialTranscriptionStreamingService {
            streamingService.partialTranscriptHandler = { [weak self] text, stability in
                self?.handlePartialTranscript(text, stability: stability)
            }
        }

        refreshPermissionState()
        applyOnDeviceRecognitionPreference()
        pruneExpiredTranscriptSnippets()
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

        do {
            try speechService.startDictation()
            activeSessionId = sessionId
            activeTargetAppBundleId = targetAppBundleId
            isListening = true
            sessionState = .listening(sessionId: sessionId)
            dictationStartedAtMs = currentTimestampMs()
            clearPartialTranscriptState(resetLatency: true)
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = nil
            insertionState = .idle
            insertionStatusMessage = nil
            pruneExpiredTranscriptSnippets()
            lastError = nil
            currentErrorEvent = nil
            diagnosticsService.log(.info("dictation.start:\(sessionId.uuidString)"))
        } catch {
            setError(
                "Unable to start dictation: \(error.localizedDescription)",
                sessionId: sessionId,
                code: "dictation_start_failed",
                recoverable: true,
                recommendedAction: "Try again after confirming microphone and speech services."
            )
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
        holdToTalkStartedAtMs = currentTimestampMs()
        lastHoldToTalkDurationMs = nil

        startDictation(triggerSource: triggerSource, targetAppBundleId: targetAppBundleId)
        if !isListening {
            isHoldToTalkActive = false
            holdToTalkStartedAtMs = nil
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
        stopDictation(reason: reason)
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

        if isHoldToTalkActive {
            isHoldToTalkActive = false
            if let startedAt = holdToTalkStartedAtMs {
                lastHoldToTalkDurationMs = Int(max(0, currentTimestampMs() - startedAt))
            }
            holdToTalkStartedAtMs = nil
        }

        let finalPartialSnapshot = partialTranscript.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalPartialStability = partialTranscriptStability
        let sessionDurationMs = currentSessionDurationMs()
        let insertionTargetAppBundleId = activeTargetAppBundleId
        let shouldCommitFinalTranscript =
            !finalPartialSnapshot.isEmpty && (finalTranscriptCommitEnabled || reason != .userRelease)
        let shouldInsertCommittedTranscript = reason == .userRelease
        if shouldCommitFinalTranscript {
            finalTranscriptCommitState = .pending
            finalTranscriptCommitMessage = "Finalizing transcript..."
        } else {
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = nil
        }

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
        isListening = false
        activeSessionId = nil
        lastCompletedSessionId = sessionId
        sessionState = .completed(sessionId: sessionId)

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
    }

    public func handlePartialTranscript(_ text: String, stability: Double) {
        guard partialTranscriptionEnabled else { return }
        guard isListening, let sessionId = activeSessionId else { return }

        let clampedStability = max(0.0, min(1.0, stability))
        partialTranscript = text
        partialTranscriptStability = clampedStability
        partialUpdateCount += 1

        if firstPartialLatencyMs == nil, let startedAt = dictationStartedAtMs {
            firstPartialLatencyMs = Int(max(0, currentTimestampMs() - startedAt))
        }

        appendEvent(
            .transcriptPartial(
                TranscriptPartialEvent(
                    sessionId: sessionId,
                    timestampMs: currentTimestampMs(),
                    text: text,
                    stability: clampedStability
                )
            )
        )
        diagnosticsService.log(
            .info("transcript.partial.stability=\(String(format: "%.2f", clampedStability))")
        )
    }

    public func handleFinalTranscript(
        _ text: String,
        confidence: Double? = nil,
        durationMs: Int = 0,
        sessionIdOverride: UUID? = nil,
        targetAppBundleIdOverride: String? = nil,
        shouldInsert: Bool = true,
        isAutoCommit: Bool = false
    ) {
        let normalizedText = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !normalizedText.isEmpty else {
            finalTranscriptCommitState = .idle
            finalTranscriptCommitMessage = "No final transcript captured."
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("transcript.final.skipped_empty"))
            return
        }

        let sessionId = sessionIdOverride ?? resolvedSessionIdForEvent()
        guard !finalizedSessionIds.contains(sessionId) else {
            clearPartialTranscriptState(resetLatency: false)
            diagnosticsService.log(.info("transcript.final.duplicate_ignored:\(sessionId.uuidString)"))
            return
        }
        let targetAppBundleId = targetAppBundleIdOverride ?? activeTargetAppBundleId

        let timestampMs = currentTimestampMs()
        lastTranscript = normalizedText
        clearPartialTranscriptState(resetLatency: false)
        appendTranscriptSnippet(text: normalizedText, sessionId: sessionId, timestampMs: timestampMs)
        markSessionFinalized(sessionId)

        appendEvent(
            .transcriptFinal(
                TranscriptFinalEvent(
                    sessionId: sessionId,
                    timestampMs: timestampMs,
                    text: normalizedText,
                    confidence: confidence,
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
            if !isListening {
                sessionState = .completed(sessionId: sessionId)
            }
            insertionState = .idle
            insertionStatusMessage = "Transcript committed without insertion."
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
        }

        setError(
            message,
            sessionId: interruptedSessionId,
            code: "session_interruption",
            recoverable: true,
            recommendedAction: "Retry dictation."
        )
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
        missingPermissions = permissionService.missingPermissions()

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

    public func setSingleSessionEnforcement(_ isEnabled: Bool) {
        var config = configStore.config
        config.enforceSingleSession = isEnabled
        configStore.config = config

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(enforceSingleSession: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.enforceSingleSession:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save session guardrail settings.",
                sessionId: nil,
                code: "config_save_failed",
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    public func setHoldToTalkEnabled(_ isEnabled: Bool) {
        holdToTalkEnabled = isEnabled

        var config = configStore.config
        config.holdToTalkEnabled = isEnabled
        configStore.config = config

        if !isEnabled, isHoldToTalkActive {
            endHoldToTalk(reason: .userCancel)
        }

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(holdToTalkEnabled: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.holdToTalkEnabled:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save hold-to-talk settings.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    public func setPartialTranscriptionEnabled(_ isEnabled: Bool) {
        partialTranscriptionEnabled = isEnabled
        if !isEnabled {
            clearPartialTranscriptState(resetLatency: false)
        }

        var config = configStore.config
        config.partialTranscriptionEnabled = isEnabled
        configStore.config = config

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(partialTranscriptionEnabled: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.partialTranscriptionEnabled:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save partial transcription settings.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    public func setAccessibilityInsertionEnabled(_ isEnabled: Bool) {
        accessibilityInsertionEnabled = isEnabled

        var config = configStore.config
        config.accessibilityInsertionEnabled = isEnabled
        configStore.config = config

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(accessibilityInsertionEnabled: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.accessibilityInsertionEnabled:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save accessibility insertion preference.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    public func setPreferOnDeviceRecognition(_ isEnabled: Bool) {
        preferOnDeviceRecognition = isEnabled

        var config = configStore.config
        config.preferOnDeviceRecognition = isEnabled
        configStore.config = config

        applyOnDeviceRecognitionPreference()

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(preferOnDeviceRecognition: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.preferOnDeviceRecognition:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save on-device recognition preference.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
    }

    public func refreshOnDeviceRecognitionStatus() {
        applyOnDeviceRecognitionPreference()
    }

    public func setFinalTranscriptCommitEnabled(_ isEnabled: Bool) {
        finalTranscriptCommitEnabled = isEnabled

        var config = configStore.config
        config.finalTranscriptCommitEnabled = isEnabled
        configStore.config = config

        do {
            try configStore.save()
            appendConfigUpdateCommand(
                patch: ConfigPatch(finalTranscriptCommitEnabled: isEnabled),
                source: .settings
            )
            diagnosticsService.log(.info("config.update.finalTranscriptCommitEnabled:\(isEnabled)"))
        } catch {
            setError(
                "Unable to save final transcript commit settings.",
                sessionId: nil,
                code: FlowErrorCode.configSaveFailed.rawValue,
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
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
            dismissCurrentError()
            return true
        case .configSaveFailed:
            refreshPermissionState()
            dismissCurrentError()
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
                code: "config_save_failed",
                recoverable: true,
                recommendedAction: "Retry after checking local storage permissions."
            )
        }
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
            try insertionService.insert(text: text)
            lastError = nil
            currentErrorEvent = nil
            lastCompletedSessionId = sessionId
            insertionState = .success
            insertionStatusMessage = "Inserted into the focused app via Accessibility."
            if updatesFinalCommitState {
                finalTranscriptCommitState = .committed
                finalTranscriptCommitMessage = "Final transcript inserted."
            }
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
    }

    private func pruneExpiredTranscriptSnippets(referenceTimestampMs: Int64? = nil) {
        let timestampMs = referenceTimestampMs ?? currentTimestampMs()
        let expirationCutoff = timestampMs - snippetRetentionWindowMs
        recentTranscriptSnippets.removeAll { snippet in
            snippet.timestampMs < expirationCutoff
        }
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

    private func clearPartialTranscriptState(resetLatency: Bool) {
        partialTranscript = ""
        partialTranscriptStability = nil
        partialUpdateCount = 0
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
