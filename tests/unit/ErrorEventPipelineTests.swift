import FlowCore

func runErrorEventPipelineUnitChecks() {
    let missingPermissionPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: [.microphone]),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    missingPermissionPath.startDictation()
    assert(missingPermissionPath.currentErrorEvent != nil)
    assert(missingPermissionPath.errorHistory.count == 1)

    if case .error(let event)? = missingPermissionPath.recentEvents.last {
        assert(event.code == FlowErrorCode.permissionsMissing.rawValue)
        assert(event.recoverable)
        assert(event.recommendedAction != nil)
    } else {
        assertionFailure("Expected permissions_missing error event")
    }

    missingPermissionPath.dismissCurrentError()
    assert(missingPermissionPath.currentErrorEvent == nil)
    assert(missingPermissionPath.lastError == nil)
    assert(missingPermissionPath.errorHistory.count == 1)

    let retryPermissionService = StubPermissionService(
        statuses: [
            .microphone: .notDetermined,
            .speechRecognition: .authorized,
            .accessibility: .authorized
        ],
        requestResponses: [.microphone: .authorized]
    )
    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: retryPermissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    recoveryPath.startDictation()
    let retried = recoveryPath.retryLastRecoverableError()
    assert(retried)
    assert(retryPermissionService.requestedKinds.contains(.microphone))
    assert(recoveryPath.missingPermissions.isEmpty)
    assert(recoveryPath.currentErrorEvent == nil)

    recoveryPath.startDictation()
    assert(recoveryPath.isListening)
    recoveryPath.stopDictation()

    let insertionFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    insertionFailurePath.startDictation()
    insertionFailurePath.stopDictation()
    insertionFailurePath.handleFinalTranscript("retain transcript on insertion error")
    assert(insertionFailurePath.lastTranscript == "retain transcript on insertion error")

    if case .error(let event)? = insertionFailurePath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
    } else {
        assertionFailure("Expected insertion_failed error event")
    }

    let insertionRetried = insertionFailurePath.retryLastRecoverableError()
    assert(insertionRetried)
    assert(insertionFailurePath.currentErrorEvent == nil)
    assert(insertionFailurePath.lastTranscript == "retain transcript on insertion error")

    let cappedHistoryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: [.microphone]),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    for _ in 0..<80 {
        cappedHistoryPath.startDictation()
    }
    assert(cappedHistoryPath.errorHistory.count <= 50)
}

private let _errorEventPipelineUnitChecksExecuted: Void = {
    runErrorEventPipelineUnitChecks()
}()
