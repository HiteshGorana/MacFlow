import FlowCore
import FlowFeatures

@MainActor
func runPostInsertUndoIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(postInsertUndoEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = InsertionPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    primarySpeech.simulatePartialTranscript(text: "integration undo flow", stability: 0.88)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.insertionState == .success)
    assert(primaryPath.postInsertUndoState == .available)
    assert(primaryPath.postInsertUndoLastText == "integration undo flow")

    let undone = primaryPath.performPostInsertUndo()
    assert(undone)
    assert(primaryPath.postInsertUndoState == .success)
    assert(primaryPath.postInsertUndoCount == 1)
    assert(primaryInsertion.undoneValues == ["integration undo flow"])
    assert(primaryPath.currentErrorEvent == nil)

    let recoverySpeech = StubSpeechService()
    let recoveryInsertion = StubInsertionService(undoFailuresBeforeSuccess: 1)
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: recoveryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(postInsertUndoEnabled: true))
    )

    _ = InsertionPlaceholderView().environmentObject(recoveryPath)

    recoveryPath.beginHoldToTalk(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    recoverySpeech.simulatePartialTranscript(text: "recover undo integration", stability: 0.76)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    let firstUndoAttempt = recoveryPath.performPostInsertUndo()
    assert(firstUndoAttempt == false)
    assert(recoveryPath.postInsertUndoState == .failed)
    assert(recoveryPath.currentErrorEvent?.code == FlowErrorCode.postInsertUndoFailed.rawValue)
    assert(recoveryPath.lastTranscript == "recover undo integration")

    let retryUndo = recoveryPath.retryLastRecoverableError()
    assert(retryUndo)
    assert(recoveryPath.postInsertUndoState == .success)
    assert(recoveryPath.postInsertUndoCount == 1)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryInsertion.undoneValues == ["recover undo integration"])
}

private let _postInsertUndoIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runPostInsertUndoIntegrationChecks()
    }
}()

