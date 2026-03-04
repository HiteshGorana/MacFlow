import FlowCore

func runPostInsertUndoUnitChecks() {
    var now: Int64 = 10_000
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryStore = InMemoryConfigStore(config: .init(postInsertUndoEnabled: true))
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: primaryStore,
        timestampProvider: { now }
    )

    primaryPath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    primarySpeech.simulatePartialTranscript(text: "undo this insertion", stability: 0.87)
    primaryPath.stopDictation(reason: .userRelease)

    assert(primaryPath.postInsertUndoState == .available)
    assert(primaryPath.postInsertUndoRemainingMs == 5_000)
    assert(primaryPath.postInsertUndoLastText == "undo this insertion")

    now += 1_000
    primaryPath.refreshPostInsertUndoState()
    assert(primaryPath.postInsertUndoState == .available)
    assert((primaryPath.postInsertUndoRemainingMs ?? 0) <= 4_000)

    let undoSucceeded = primaryPath.performPostInsertUndo()
    assert(undoSucceeded)
    assert(primaryPath.postInsertUndoState == .success)
    assert(primaryPath.postInsertUndoCount == 1)
    assert(primaryInsertion.undoCallCount == 1)
    assert(primaryInsertion.undoneValues == ["undo this insertion"])
    assert(primaryPath.currentErrorEvent == nil)

    primaryPath.setPostInsertUndoEnabled(false)
    assert(primaryStore.config.postInsertUndoEnabled == false)
    assert(primaryPath.postInsertUndoEnabled == false)
    if case .configUpdate(let command)? = primaryPath.recentCommands.last {
        assert(command.patch.postInsertUndoEnabled == false)
    } else {
        assertionFailure("Expected config.update command for postInsertUndoEnabled")
    }

    let expiredSpeech = StubSpeechService()
    let expiredInsertion = StubInsertionService()
    let expiredPath = AppContainer(
        speechService: expiredSpeech,
        insertionService: expiredInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(postInsertUndoEnabled: true)),
        timestampProvider: { now }
    )

    expiredPath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    expiredSpeech.simulatePartialTranscript(text: "expire undo window", stability: 0.9)
    expiredPath.stopDictation(reason: .userRelease)
    now += 6_000
    expiredPath.refreshPostInsertUndoState()
    assert(expiredPath.postInsertUndoState == .expired)
    assert(expiredPath.performPostInsertUndo() == false)

    let flakySpeech = StubSpeechService()
    let flakyInsertion = StubInsertionService(undoFailuresBeforeSuccess: 1)
    let flakyPath = AppContainer(
        speechService: flakySpeech,
        insertionService: flakyInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(postInsertUndoEnabled: true)),
        timestampProvider: { now }
    )

    flakyPath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    flakySpeech.simulatePartialTranscript(text: "retry undo path", stability: 0.8)
    flakyPath.stopDictation(reason: .userRelease)
    assert(flakyPath.performPostInsertUndo() == false)
    assert(flakyPath.postInsertUndoState == .failed)
    assert(flakyPath.currentErrorEvent?.code == FlowErrorCode.postInsertUndoFailed.rawValue)
    assert(flakyPath.lastTranscript == "retry undo path")

    let recovered = flakyPath.retryLastRecoverableError()
    assert(recovered)
    assert(flakyPath.postInsertUndoState == .success)
    assert(flakyPath.postInsertUndoCount == 1)
    assert(flakyPath.currentErrorEvent == nil)
}

private let _postInsertUndoUnitChecksExecuted: Void = {
    runPostInsertUndoUnitChecks()
}()

