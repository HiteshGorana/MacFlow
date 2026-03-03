import FlowCore
import FlowFeatures

@MainActor
func runSessionLifecycleGuardrailsIntegrationChecks() {
    let primaryFlowPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    primaryFlowPath.startDictation(triggerSource: .ui)
    let sessionId = primaryFlowPath.activeSessionId
    primaryFlowPath.stopDictation(reason: .userRelease)
    primaryFlowPath.handleFinalTranscript("integration lifecycle transcript", confidence: 0.9, durationMs: 1200)

    assert(primaryFlowPath.isListening == false)
    assert(primaryFlowPath.activeSessionId == nil)
    assert(primaryFlowPath.lastCompletedSessionId == sessionId)
    assert(primaryFlowPath.lastTranscript == "integration lifecycle transcript")
    assert(primaryFlowPath.lastError == nil)

    if case .dictationStart? = primaryFlowPath.recentCommands.first {
        // Expected command sequence start.
    } else {
        assertionFailure("Expected first command to be dictation.start")
    }

    if case .dictationStop? = primaryFlowPath.recentCommands.last {
        // Expected command sequence stop.
    } else {
        assertionFailure("Expected last command to be dictation.stop")
    }

    let hasFinalEvent = primaryFlowPath.recentEvents.contains { event in
        if case .transcriptFinal = event {
            return true
        }
        return false
    }
    let hasInsertionEvent = primaryFlowPath.recentEvents.contains { event in
        if case .insertionResult(let result) = event {
            return result.success
        }
        return false
    }
    assert(hasFinalEvent)
    assert(hasInsertionEvent)

    _ = DictationPlaceholderView().environmentObject(primaryFlowPath)

    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    recoveryPath.startDictation()
    recoveryPath.stopDictation(reason: .userCancel)
    recoveryPath.handleFinalTranscript("preserve this on failure")

    assert(recoveryPath.lastTranscript == "preserve this on failure")
    assert(recoveryPath.lastError != nil)

    recoveryPath.clearError()
    recoveryPath.startDictation()

    assert(recoveryPath.isListening)
    assert(recoveryPath.activeSessionId != nil)
}

private let _sessionLifecycleGuardrailsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runSessionLifecycleGuardrailsIntegrationChecks()
    }
}()
