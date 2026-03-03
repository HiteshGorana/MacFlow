import FlowCore
import FlowFeatures

@MainActor
func runErrorEventPipelineIntegrationChecks() {
    let permissionService = StubPermissionService(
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
        permissionService: permissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    _ = PermissionsPlaceholderView().environmentObject(recoveryPath)
    _ = StatusMenuView().environmentObject(recoveryPath)
    _ = SettingsRootView().environmentObject(recoveryPath)

    recoveryPath.startDictation()
    if case .error(let event)? = recoveryPath.recentEvents.last {
        assert(event.code == FlowErrorCode.permissionsMissing.rawValue)
    } else {
        assertionFailure("Expected permissions_missing event from integration recovery path")
    }

    let retried = recoveryPath.retryLastRecoverableError()
    assert(retried)
    assert(permissionService.requestedKinds.contains(.microphone))
    assert(recoveryPath.currentErrorEvent == nil)

    recoveryPath.startDictation()
    assert(recoveryPath.isListening)
    recoveryPath.stopDictation(reason: .userRelease)

    let insertionFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    insertionFailurePath.startDictation()
    insertionFailurePath.stopDictation(reason: .userRelease)
    insertionFailurePath.handleFinalTranscript("integration transcript retention")

    assert(insertionFailurePath.lastTranscript == "integration transcript retention")
    assert(insertionFailurePath.currentErrorEvent != nil)

    if case .error(let event)? = insertionFailurePath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
        assert(event.recoverable)
    } else {
        assertionFailure("Expected insertion_failed event from integration failure path")
    }

    let recovered = insertionFailurePath.retryLastRecoverableError()
    assert(recovered)
    assert(insertionFailurePath.currentErrorEvent == nil)
    assert(insertionFailurePath.lastTranscript == "integration transcript retention")
}

private let _errorEventPipelineIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runErrorEventPipelineIntegrationChecks()
    }
}()
