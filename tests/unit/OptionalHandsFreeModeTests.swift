import FlowCore

func runOptionalHandsFreeModeUnitChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                holdToTalkEnabled: true,
                handsFreeModeEnabled: true
            )
        )
    )

    assert(primaryPath.handsFreeModeEnabled)
    assert(primaryPath.handsFreeModeState == .ready)
    assert(primaryPath.handsFreeModeToggleCount == 0)

    primaryPath.toggleHandsFreeDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    assert(primaryPath.isListening)
    assert(primaryPath.isHoldToTalkActive == false)
    assert(primaryPath.handsFreeModeState == .listening)
    assert(primaryPath.handsFreeModeToggleCount == 1)
    if case .dictationStart(let command)? = primaryPath.recentCommands.last {
        assert(command.triggerSource == .hotkey)
        assert(command.targetAppBundleId == "com.apple.TextEdit")
    } else {
        assertionFailure("Expected dictation.start command for hands-free start")
    }

    primarySpeech.simulatePartialTranscript(text: "hands free primary path", stability: 0.88)
    primaryPath.toggleHandsFreeDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    assert(primaryPath.isListening == false)
    assert(primaryPath.handsFreeModeState == .success)
    assert(primaryPath.handsFreeModeToggleCount == 2)
    assert(primaryPath.lastTranscript == "hands free primary path")
    assert(primaryInsertion.insertedValues.last == "hands free primary path")
    if case .dictationStop(let command)? = primaryPath.recentCommands.last {
        assert(command.reason == .userRelease)
    } else {
        assertionFailure("Expected dictation.stop command for hands-free stop")
    }

    let disabledPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                holdToTalkEnabled: true,
                handsFreeModeEnabled: false
            )
        )
    )

    disabledPath.handleFinalTranscript("preserve transcript through hands-free failure", shouldInsert: false)
    disabledPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(disabledPath.handsFreeModeState == .failed)
    assert(disabledPath.currentErrorEvent?.code == FlowErrorCode.handsFreeModeDisabled.rawValue)
    assert(disabledPath.lastTranscript == "preserve transcript through hands-free failure")
    assert(disabledPath.handsFreeModeEnabled == false)

    let recovered = disabledPath.retryLastRecoverableError()
    assert(recovered)
    assert(disabledPath.handsFreeModeEnabled == true)
    assert(disabledPath.handsFreeModeState == .ready)
    assert(disabledPath.currentErrorEvent == nil)

    disabledPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(disabledPath.isListening)
    disabledPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(disabledPath.isListening == false)

    let disableWhileListeningSpeech = StubSpeechService()
    let disableWhileListeningPath = AppContainer(
        speechService: disableWhileListeningSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                holdToTalkEnabled: true,
                handsFreeModeEnabled: true
            )
        )
    )

    disableWhileListeningPath.toggleHandsFreeDictation(triggerSource: .hotkey)
    disableWhileListeningSpeech.simulatePartialTranscript(text: "disable while active", stability: 0.8)
    assert(disableWhileListeningPath.isListening)
    disableWhileListeningPath.setHandsFreeModeEnabled(false)
    assert(disableWhileListeningPath.handsFreeModeEnabled == false)
    assert(disableWhileListeningPath.isListening == false)
    assert(disableWhileListeningPath.handsFreeModeState == .disabled)
    assert(disableWhileListeningPath.lastTranscript == "disable while active")
}

private let _optionalHandsFreeModeUnitChecksExecuted: Void = {
    runOptionalHandsFreeModeUnitChecks()
}()
