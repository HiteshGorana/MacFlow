import Combine
import Foundation

public final class AppContainer: ObservableObject {
    @Published public private(set) var isListening = false
    @Published public private(set) var lastTranscript = ""
    @Published public private(set) var lastError: String?
    @Published public private(set) var sessionState: SessionLifecycleState = .idle
    @Published public private(set) var activeSessionId: UUID?
    @Published public private(set) var lastCompletedSessionId: UUID?
    @Published public private(set) var recentCommands: [FlowCommand] = []
    @Published public private(set) var recentEvents: [FlowEvent] = []

    public let speechService: SpeechService
    public let insertionService: InsertionService
    public let permissionService: PermissionService
    public let diagnosticsService: DiagnosticsService
    public let configStore: ConfigStore
    private let maxProtocolHistory = 50

    public init(
        speechService: SpeechService = StubSpeechService(),
        insertionService: InsertionService = StubInsertionService(),
        permissionService: PermissionService = StubPermissionService(),
        diagnosticsService: DiagnosticsService = LocalDiagnosticsService(),
        configStore: ConfigStore = InMemoryConfigStore()
    ) {
        self.speechService = speechService
        self.insertionService = insertionService
        self.permissionService = permissionService
        self.diagnosticsService = diagnosticsService
        self.configStore = configStore
    }

    public func startDictation(
        triggerSource: DictationTriggerSource = .ui,
        targetAppBundleId: String? = nil
    ) {
        let missing = permissionService.missingPermissions()
        guard missing.isEmpty else {
            let missingSummary = missing.map(\.rawValue).joined(separator: ", ")
            setError(
                "Missing permissions: \(missingSummary)",
                sessionId: activeSessionId,
                code: "permissions_missing",
                recoverable: true,
                recommendedAction: "Grant the missing permissions in System Settings."
            )
            return
        }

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

        do {
            try speechService.startDictation()
            activeSessionId = sessionId
            isListening = true
            sessionState = .listening(sessionId: sessionId)
            lastError = nil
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
        diagnosticsService.log(.info("dictation.stop:\(reason.rawValue):\(sessionId.uuidString)"))
    }

    public func handleFinalTranscript(_ text: String, confidence: Double? = nil, durationMs: Int = 0) {
        lastTranscript = text
        let sessionId = resolvedSessionIdForEvent()

        appendEvent(
            .transcriptFinal(
                TranscriptFinalEvent(
                    sessionId: sessionId,
                    timestampMs: currentTimestampMs(),
                    text: text,
                    confidence: confidence,
                    durationMs: durationMs
                )
            )
        )

        do {
            try insertionService.insert(text: text)
            lastError = nil
            lastCompletedSessionId = sessionId
            if !isListening {
                sessionState = .completed(sessionId: sessionId)
            }
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: true,
                        method: .accessibility
                    )
                )
            )
            diagnosticsService.log(.info("insertion.result.success"))
        } catch {
            appendEvent(
                .insertionResult(
                    InsertionResultEvent(
                        sessionId: sessionId,
                        timestampMs: currentTimestampMs(),
                        success: false,
                        method: .accessibility,
                        errorCode: "insertion_failed"
                    )
                )
            )
            setError(
                "Insertion failed: \(error.localizedDescription)",
                sessionId: sessionId,
                code: "insertion_failed",
                recoverable: true,
                recommendedAction: "Use fallback insertion or copy transcript."
            )
            diagnosticsService.log(.error("insertion.result.failure"))
        }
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
        }

        setError(
            message,
            sessionId: interruptedSessionId,
            code: "session_interruption",
            recoverable: true,
            recommendedAction: "Retry dictation."
        )
    }

    public func setSingleSessionEnforcement(_ isEnabled: Bool) {
        var config = configStore.config
        config.enforceSingleSession = isEnabled
        configStore.config = config

        do {
            try configStore.save()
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

    public func clearError() {
        lastError = nil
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
        lastError = message
        sessionState = .failed(sessionId: sessionId)
        appendEvent(
            .error(
                ErrorEvent(
                    sessionId: sessionId,
                    timestampMs: currentTimestampMs(),
                    code: code,
                    message: message,
                    recoverable: recoverable,
                    recommendedAction: recommendedAction
                )
            )
        )
        diagnosticsService.log(.error("[\(code)] \(message)"))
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
        Int64(Date().timeIntervalSince1970 * 1000)
    }
}
