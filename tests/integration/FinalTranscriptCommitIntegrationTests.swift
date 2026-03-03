import FlowCore
import FlowFeatures

@MainActor
func runFinalTranscriptCommitIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    primarySpeech.simulatePartialTranscript(text: "integration final commit", stability: 0.9)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.isListening == false)
    assert(primaryPath.finalTranscriptCommitState == .committed)
    assert(primaryPath.lastTranscript == "integration final commit")
    assert(primaryInsertion.insertedValues.last == "integration final commit")
    assert(primaryPath.recentTranscriptSnippets.first?.text == "integration final commit")

    let partialIndex = primaryPath.recentEvents.firstIndex { event in
        if case .transcriptPartial = event {
            return true
        }
        return false
    }
    let finalIndex = primaryPath.recentEvents.firstIndex { event in
        if case .transcriptFinal = event {
            return true
        }
        return false
    }
    let insertionIndex = primaryPath.recentEvents.firstIndex { event in
        if case .insertionResult(let result) = event {
            return result.success
        }
        return false
    }

    assert(partialIndex != nil)
    assert(finalIndex != nil)
    assert(insertionIndex != nil)
    if let partialIndex, let finalIndex, let insertionIndex {
        assert(partialIndex < finalIndex)
        assert(finalIndex < insertionIndex)
    }

    let recoverySpeech = StubSpeechService()
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(recoveryPath)
    recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
    recoverySpeech.simulatePartialTranscript(text: "keep this on failure", stability: 0.84)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    assert(recoveryPath.lastTranscript == "keep this on failure")
    assert(recoveryPath.finalTranscriptCommitState == .failed)
    assert(recoveryPath.currentErrorEvent != nil)
    if case .error(let event)? = recoveryPath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
        assert(event.recoverable)
    } else {
        assertionFailure("Expected insertion_failed event for integration failure path")
    }

    let recovered = recoveryPath.retryLastRecoverableError()
    assert(recovered)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryPath.lastTranscript == "keep this on failure")

    let interruptionSpeech = StubSpeechService()
    let interruptionInsertion = StubInsertionService()
    let interruptionPath = AppContainer(
        speechService: interruptionSpeech,
        insertionService: interruptionInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    interruptionPath.beginHoldToTalk(triggerSource: .ui)
    interruptionSpeech.simulatePartialTranscript(text: "interruption should preserve", stability: 0.72)
    interruptionPath.handleInterruption()

    assert(interruptionPath.isListening == false)
    assert(interruptionPath.lastTranscript == "interruption should preserve")
    assert(interruptionInsertion.insertedValues.isEmpty)
    assert(interruptionPath.currentErrorEvent != nil)
}

private let _finalTranscriptCommitIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runFinalTranscriptCommitIntegrationChecks()
    }
}()
