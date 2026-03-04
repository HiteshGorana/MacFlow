import FlowCore

func runHoldToTalkDictationUnitChecks() {
    let holdService = StubSpeechService()
    let holdPath = AppContainer(
        speechService: holdService,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(holdToTalkEnabled: true))
    )

    holdPath.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    assert(holdPath.isHoldToTalkActive)
    assert(holdPath.isListening)
    assert(holdPath.activeSessionId != nil)
    if case .dictationStart(let command)? = holdPath.recentCommands.last {
        assert(command.triggerSource == .hotkey)
        assert(command.targetAppBundleId == "com.apple.TextEdit")
    } else {
        assertionFailure("Expected dictation.start command from hold-to-talk begin")
    }

    holdPath.endHoldToTalk(reason: .userRelease)
    assert(holdPath.isHoldToTalkActive == false)
    assert(holdPath.isListening == false)
    assert(holdPath.lastHoldToTalkDurationMs != nil)
    if case .dictationStop(let command)? = holdPath.recentCommands.last {
        assert(command.reason == .userRelease)
    } else {
        assertionFailure("Expected dictation.stop command from hold-to-talk release")
    }

    let releaseWithoutPressPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    releaseWithoutPressPath.endHoldToTalk()
    assert(releaseWithoutPressPath.currentErrorEvent == nil)
    assert(releaseWithoutPressPath.errorHistory.isEmpty)

    let disabledConfigStore = InMemoryConfigStore(config: .init(holdToTalkEnabled: true))
    let disabledPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: disabledConfigStore
    )

    disabledPath.setHoldToTalkEnabled(false)
    assert(disabledConfigStore.config.holdToTalkEnabled == false)
    assert(disabledPath.holdToTalkEnabled == false)
    if case .configUpdate(let command)? = disabledPath.recentCommands.last {
        assert(command.patch.holdToTalkEnabled == false)
    } else {
        assertionFailure("Expected config.update command for holdToTalkEnabled")
    }

    disabledPath.beginHoldToTalk()
    if case .error(let errorEvent)? = disabledPath.recentEvents.last {
        assert(errorEvent.code == FlowErrorCode.holdToTalkDisabled.rawValue)
        assert(errorEvent.recoverable)
    } else {
        assertionFailure("Expected hold_to_talk_disabled error event")
    }

    let recovered = disabledPath.retryLastRecoverableError()
    assert(recovered)
    assert(disabledPath.holdToTalkEnabled)

    let permissionFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: [.microphone]),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    permissionFailurePath.handleFinalTranscript("preserve transcript during hold start failure")
    permissionFailurePath.beginHoldToTalk()
    assert(permissionFailurePath.isHoldToTalkActive == false)
    assert(permissionFailurePath.isListening == false)
    assert(permissionFailurePath.lastTranscript == "preserve transcript during hold start failure")
    if case .error(let errorEvent)? = permissionFailurePath.recentEvents.last {
        assert(errorEvent.code == FlowErrorCode.permissionsMissing.rawValue)
    } else {
        assertionFailure("Expected permissions_missing error for hold-to-talk with blocked permission")
    }

    let waveformService = StubSpeechService()
    let waveformPath = AppContainer(
        speechService: waveformService,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(holdToTalkEnabled: true))
    )

    assert(waveformPath.waveformSamples.count == 11)
    assert(waveformPath.waveformSamples.allSatisfy { abs($0 - 0.1) < 0.0001 })
    waveformService.simulateInputAudioLevel(0.9)
    assert(waveformPath.inputAudioLevel == 0)

    waveformPath.beginHoldToTalk()
    waveformService.simulateInputAudioLevel(0.65)
    assert(waveformPath.inputAudioLevel > 0)
    assert((waveformPath.waveformSamples.last ?? 0) > 0.1)
    assert(waveformPath.isHoldToTalkFinalizingWaveformVisible == false)
    waveformPath.endHoldToTalk(reason: .userRelease)
    assert(waveformPath.inputAudioLevel == 0)
    assert(waveformPath.waveformSamples.allSatisfy { abs($0 - 0.1) < 0.0001 })
    assert(waveformPath.isHoldToTalkFinalizingWaveformVisible == false)
}

private let _holdToTalkDictationUnitChecksExecuted: Void = {
    runHoldToTalkDictationUnitChecks()
}()
