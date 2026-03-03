import FlowCore

func runFallbackInsertionPathUnitChecks() {
    let fallbackSpeech = StubSpeechService()
    let fallbackService = StubFallbackInsertionService()
    let fallbackPath = AppContainer(
        speechService: fallbackSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: fallbackService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true, fallbackInsertionEnabled: true))
    )

    fallbackPath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    fallbackSpeech.simulatePartialTranscript(text: "fallback buffer text", stability: 0.79)
    fallbackPath.stopDictation(reason: .userRelease)

    assert(fallbackPath.lastTranscript == "fallback buffer text")
    assert(fallbackPath.insertionState == .failed)
    assert(fallbackPath.fallbackInsertionState == .available)
    assert(fallbackPath.fallbackBufferText == "fallback buffer text")
    assert(fallbackPath.currentErrorEvent != nil)

    let copied = fallbackPath.performFallbackCopy()
    assert(copied)
    assert(fallbackPath.fallbackInsertionState == .copied)
    assert(fallbackPath.fallbackCopyCount == 1)
    assert(fallbackPath.lastInsertionMethod == .fallback)
    assert(fallbackPath.currentErrorEvent == nil)
    assert(fallbackService.copiedValues == ["fallback buffer text"])

    let inserted = fallbackPath.performFallbackInsert()
    assert(inserted)
    assert(fallbackPath.fallbackInsertionState == .inserted)
    assert(fallbackPath.fallbackInsertCount == 1)
    assert(fallbackService.fallbackInsertedValues == ["fallback buffer text"])

    let hasFallbackSuccessEvent = fallbackPath.recentEvents.contains { event in
        if case .insertionResult(let payload) = event {
            return payload.success && payload.method == .fallback
        }
        return false
    }
    assert(hasFallbackSuccessEvent)

    let disabledConfigStore = InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    let disabledPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: disabledConfigStore
    )

    disabledPath.setFallbackInsertionEnabled(false)
    assert(disabledConfigStore.config.fallbackInsertionEnabled == false)
    if case .configUpdate(let command)? = disabledPath.recentCommands.last {
        assert(command.patch.fallbackInsertionEnabled == false)
    } else {
        assertionFailure("Expected config.update command for fallback insertion preference")
    }

    disabledPath.handleFinalTranscript("manual final text", shouldInsert: false)
    assert(disabledPath.performFallbackCopy() == false)
    assert(disabledPath.performFallbackInsert() == false)

    let fallbackFailureService = StubFallbackInsertionService(
        fallbackInsertShouldFail: true,
        copyShouldFail: true
    )
    let fallbackFailureSpeech = StubSpeechService()
    let fallbackFailurePath = AppContainer(
        speechService: fallbackFailureSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: fallbackFailureService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    )

    fallbackFailurePath.startDictation()
    fallbackFailureSpeech.simulatePartialTranscript(text: "fallback should fail but preserve", stability: 0.73)
    fallbackFailurePath.stopDictation(reason: .userRelease)
    assert(fallbackFailurePath.lastTranscript == "fallback should fail but preserve")

    let copyFailed = fallbackFailurePath.performFallbackCopy()
    assert(copyFailed == false)
    assert(fallbackFailurePath.fallbackInsertionState == .failed)
    assert(fallbackFailurePath.lastTranscript == "fallback should fail but preserve")

    let insertFailed = fallbackFailurePath.performFallbackInsert()
    assert(insertFailed == false)
    assert(fallbackFailurePath.fallbackInsertionState == .failed)
    assert(fallbackFailurePath.lastTranscript == "fallback should fail but preserve")
}

private let _fallbackInsertionPathUnitChecksExecuted: Void = {
    runFallbackInsertionPathUnitChecks()
}()
