import FlowCore

func runRealTimePartialTranscriptionUnitChecks() {
    let streamingSpeech = StubSpeechService()
    let primaryPath = AppContainer(
        speechService: streamingSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(partialTranscriptionEnabled: true))
    )

    primaryPath.startDictation(triggerSource: .ui)
    let sessionId = primaryPath.activeSessionId
    streamingSpeech.simulatePartialTranscript(text: "hello wor", stability: 0.41)
    streamingSpeech.simulatePartialTranscript(text: "hello world", stability: 1.27)

    assert(primaryPath.partialTranscript == "hello world")
    assert(primaryPath.partialTranscriptStability == 1.0)
    assert(primaryPath.partialUpdateCount == 2)
    assert(primaryPath.firstPartialLatencyMs != nil)

    if case .transcriptPartial(let event)? = primaryPath.recentEvents.last {
        assert(event.sessionId == sessionId)
        assert(event.text == "hello world")
        assert(event.stability == 1.0)
    } else {
        assertionFailure("Expected transcript.partial event")
    }

    primaryPath.handleFinalTranscript("hello world")
    assert(primaryPath.lastTranscript == "hello world")
    assert(primaryPath.partialTranscript.isEmpty)
    assert(primaryPath.partialTranscriptStability == nil)
    assert(primaryPath.partialUpdateCount == 0)

    let disabledPath = AppContainer(
        speechService: streamingSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(partialTranscriptionEnabled: true))
    )

    disabledPath.setPartialTranscriptionEnabled(false)
    disabledPath.startDictation()
    streamingSpeech.simulatePartialTranscript(text: "should not stream", stability: 0.72)

    assert(disabledPath.partialTranscript.isEmpty)
    let hasPartialEvent = disabledPath.recentEvents.contains { event in
        if case .transcriptPartial = event {
            return true
        }
        return false
    }
    assert(hasPartialEvent == false)

    let insertionFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(partialTranscriptionEnabled: true))
    )

    insertionFailurePath.startDictation()
    if let failureSpeech = insertionFailurePath.speechService as? StubSpeechService {
        failureSpeech.simulatePartialTranscript(text: "keep this", stability: 0.6)
    }
    insertionFailurePath.handleFinalTranscript("final text survives")

    assert(insertionFailurePath.lastTranscript == "final text survives")
    assert(insertionFailurePath.partialTranscript.isEmpty)
    if case .error(let event)? = insertionFailurePath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
    } else {
        assertionFailure("Expected insertion_failed error event")
    }
}

private let _realTimePartialTranscriptionUnitChecksExecuted: Void = {
    runRealTimePartialTranscriptionUnitChecks()
}()
