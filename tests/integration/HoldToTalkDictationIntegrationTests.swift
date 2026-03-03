import FlowCore
import FlowFeatures

@MainActor
func runHoldToTalkDictationIntegrationChecks() {
    let primaryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(holdToTalkEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    assert(primaryPath.isHoldToTalkActive)
    assert(primaryPath.isListening)
    if case .listening = primaryPath.sessionState {
        // Expected active session state.
    } else {
        assertionFailure("Expected listening state during hold-to-talk press")
    }

    primaryPath.endHoldToTalk(reason: .userRelease)
    assert(primaryPath.isHoldToTalkActive == false)
    assert(primaryPath.isListening == false)
    assert(primaryPath.lastHoldToTalkDurationMs != nil)

    let recoveryPermissionService = StubPermissionService(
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
        permissionService: recoveryPermissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(holdToTalkEnabled: true))
    )

    recoveryPath.handleFinalTranscript("keep transcript through hold recovery")
    recoveryPath.beginHoldToTalk(triggerSource: .hotkey)

    if case .error(let errorEvent)? = recoveryPath.recentEvents.last {
        assert(errorEvent.code == FlowErrorCode.permissionsMissing.rawValue)
    } else {
        assertionFailure("Expected permissions_missing error during hold-to-talk recovery path")
    }

    let retried = recoveryPath.retryLastRecoverableError()
    assert(retried)
    assert(recoveryPermissionService.requestedKinds.contains(.microphone))
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryPath.lastTranscript == "keep transcript through hold recovery")

    recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
    assert(recoveryPath.isListening)
    recoveryPath.endHoldToTalk(reason: .userRelease)
    assert(recoveryPath.isListening == false)
}

private let _holdToTalkDictationIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runHoldToTalkDictationIntegrationChecks()
    }
}()
