import FlowCore
import FlowFeatures

@MainActor
func runRealTimePartialTranscriptionIntegrationChecks() {
    let streamingSpeech = StubSpeechService()
    let primaryPath = AppContainer(
        speechService: streamingSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(partialTranscriptionEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    streamingSpeech.simulatePartialTranscript(text: "integration par", stability: 0.4)
    streamingSpeech.simulatePartialTranscript(text: "integration partial", stability: 0.83)

    assert(primaryPath.isListening)
    assert(primaryPath.partialTranscript == "integration partial")
    assert(primaryPath.partialTranscriptStability == 0.83)
    assert(primaryPath.partialUpdateCount == 2)

    primaryPath.endHoldToTalk(reason: .userRelease)
    primaryPath.handleFinalTranscript("integration final transcript")

    assert(primaryPath.lastTranscript == "integration final transcript")
    assert(primaryPath.partialTranscript.isEmpty)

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
    assert(partialIndex != nil)
    assert(finalIndex != nil)
    if let partialIndex, let finalIndex {
        assert(partialIndex < finalIndex)
    }

    let recoverySpeech = StubSpeechService()
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(partialTranscriptionEnabled: true))
    )

    recoveryPath.setPartialTranscriptionEnabled(false)
    recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
    recoverySpeech.simulatePartialTranscript(text: "ignored partial", stability: 0.9)
    assert(recoveryPath.partialTranscript.isEmpty)

    recoveryPath.setPartialTranscriptionEnabled(true)
    recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
    recoverySpeech.simulatePartialTranscript(text: "recovered partial", stability: 0.7)
    assert(recoveryPath.partialTranscript == "recovered partial")
    recoveryPath.endHoldToTalk(reason: .userRelease)
}

private let _realTimePartialTranscriptionIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runRealTimePartialTranscriptionIntegrationChecks()
    }
}()
