import FlowCore

func runFinalTranscriptCommitUnitChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    primaryPath.startDictation(triggerSource: .ui)
    let primarySessionId = primaryPath.activeSessionId
    primarySpeech.simulatePartialTranscript(text: "stable final from partial", stability: 0.93)
    primaryPath.stopDictation(reason: .userRelease)

    assert(primaryPath.lastTranscript == "stable final from partial")
    assert(primaryPath.finalTranscriptCommitState == .committed)
    assert(primaryPath.lastCompletedSessionId == primarySessionId)
    assert(primaryInsertion.insertedValues == ["stable final from partial"])
    assert(primaryPath.recentTranscriptSnippets.first?.text == "stable final from partial")
    assert(primaryPath.recentTranscriptSnippets.first?.sessionId == primarySessionId)

    let finalEventCountAfterStop = primaryPath.recentEvents.reduce(into: 0) { count, event in
        if case .transcriptFinal = event {
            count += 1
        }
    }
    assert(finalEventCountAfterStop == 1)

    primaryPath.handleFinalTranscript(
        "late duplicate should be ignored",
        sessionIdOverride: primarySessionId
    )
    assert(primaryPath.lastTranscript == "stable final from partial")
    assert(primaryInsertion.insertedValues.count == 1)
    let finalEventCountAfterDuplicate = primaryPath.recentEvents.reduce(into: 0) { count, event in
        if case .transcriptFinal = event {
            count += 1
        }
    }
    assert(finalEventCountAfterDuplicate == 1)

    let cancelSpeech = StubSpeechService()
    let cancelInsertion = StubInsertionService()
    let cancelPath = AppContainer(
        speechService: cancelSpeech,
        insertionService: cancelInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    cancelPath.startDictation()
    cancelSpeech.simulatePartialTranscript(text: "preserve this cancellation text", stability: 0.7)
    cancelPath.stopDictation(reason: .userCancel)
    assert(cancelPath.lastTranscript == "preserve this cancellation text")
    assert(cancelPath.finalTranscriptCommitState == .committed)
    assert(cancelInsertion.insertedValues.isEmpty)
    let hasInsertionEventForCancel = cancelPath.recentEvents.contains { event in
        if case .insertionResult = event {
            return true
        }
        return false
    }
    assert(hasInsertionEventForCancel == false)

    let failureSpeech = StubSpeechService()
    let failurePath = AppContainer(
        speechService: failureSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    failurePath.startDictation()
    failureSpeech.simulatePartialTranscript(text: "keep this final text", stability: 0.81)
    failurePath.stopDictation(reason: .userRelease)
    assert(failurePath.lastTranscript == "keep this final text")
    assert(failurePath.finalTranscriptCommitState == .failed)
    assert(failurePath.recentTranscriptSnippets.first?.text == "keep this final text")
    if case .error(let event)? = failurePath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
    } else {
        assertionFailure("Expected insertion_failed event for final commit failure path")
    }

    let disabledConfigStore = InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    let disabledSpeech = StubSpeechService()
    let disabledInsertion = StubInsertionService()
    let disabledPath = AppContainer(
        speechService: disabledSpeech,
        insertionService: disabledInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: disabledConfigStore
    )

    disabledPath.setFinalTranscriptCommitEnabled(false)
    assert(disabledConfigStore.config.finalTranscriptCommitEnabled == false)
    if case .configUpdate(let command)? = disabledPath.recentCommands.last {
        assert(command.patch.finalTranscriptCommitEnabled == false)
    } else {
        assertionFailure("Expected config.update for finalTranscriptCommitEnabled")
    }

    disabledPath.startDictation()
    disabledSpeech.simulatePartialTranscript(text: "should not auto commit", stability: 0.88)
    disabledPath.stopDictation(reason: .userRelease)
    assert(disabledPath.lastTranscript.isEmpty)
    assert(disabledPath.finalTranscriptCommitState == .idle)
    assert(disabledInsertion.insertedValues.isEmpty)
    let hasFinalEventWhenDisabled = disabledPath.recentEvents.contains { event in
        if case .transcriptFinal = event {
            return true
        }
        return false
    }
    assert(hasFinalEventWhenDisabled == false)

    var nowMs: Int64 = 5_000
    let retentionSpeech = StubSpeechService()
    let retentionPath = AppContainer(
        speechService: retentionSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true)),
        timestampProvider: { nowMs }
    )

    retentionPath.startDictation()
    retentionSpeech.simulatePartialTranscript(text: "snippet one", stability: 0.6)
    retentionPath.stopDictation(reason: .userRelease)

    nowMs += 1_000
    retentionPath.startDictation()
    retentionSpeech.simulatePartialTranscript(text: "snippet two", stability: 0.7)
    retentionPath.stopDictation(reason: .userRelease)

    nowMs += 86_400_001
    retentionPath.startDictation()
    retentionSpeech.simulatePartialTranscript(text: "snippet three", stability: 0.8)
    retentionPath.stopDictation(reason: .userRelease)

    assert(retentionPath.recentTranscriptSnippets.count == 1)
    assert(retentionPath.recentTranscriptSnippets.first?.text == "snippet three")
}

private let _finalTranscriptCommitUnitChecksExecuted: Void = {
    runFinalTranscriptCommitUnitChecks()
}()
