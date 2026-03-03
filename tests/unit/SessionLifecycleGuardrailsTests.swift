import FlowCore

func runSessionLifecycleGuardrailsUnitChecks() {
    let startPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    startPath.startDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")

    assert(startPath.isListening)
    assert(startPath.activeSessionId != nil)
    if case .listening(let sessionId) = startPath.sessionState {
        assert(sessionId == startPath.activeSessionId)
    } else {
        assertionFailure("Expected listening state after start")
    }
    if case .dictationStart(let command)? = startPath.recentCommands.last {
        assert(command.triggerSource == .hotkey)
        assert(command.targetAppBundleId == "com.apple.TextEdit")
    } else {
        assertionFailure("Expected dictation.start command")
    }

    let singleSessionGuardrailPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    singleSessionGuardrailPath.startDictation()
    let firstSession = singleSessionGuardrailPath.activeSessionId
    singleSessionGuardrailPath.startDictation()

    assert(singleSessionGuardrailPath.activeSessionId == firstSession)
    assert(singleSessionGuardrailPath.lastError != nil)
    if case .error(let event)? = singleSessionGuardrailPath.recentEvents.last {
        assert(event.code == "session_already_active")
        assert(event.recoverable)
    } else {
        assertionFailure("Expected recoverable session_already_active error")
    }

    let stopWithoutSessionPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    stopWithoutSessionPath.stopDictation()

    assert(stopWithoutSessionPath.isListening == false)
    assert(stopWithoutSessionPath.activeSessionId == nil)
    if case .error(let event)? = stopWithoutSessionPath.recentEvents.last {
        assert(event.code == "session_not_active")
    } else {
        assertionFailure("Expected session_not_active error")
    }

    let insertionFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    insertionFailurePath.startDictation()
    let sessionId = insertionFailurePath.activeSessionId
    insertionFailurePath.stopDictation()
    insertionFailurePath.handleFinalTranscript("Do not lose this transcript")

    assert(insertionFailurePath.lastTranscript == "Do not lose this transcript")
    assert(insertionFailurePath.lastCompletedSessionId == sessionId)
    if case .error(let event)? = insertionFailurePath.recentEvents.last {
        assert(event.code == "insertion_failed")
    } else {
        assertionFailure("Expected insertion_failed error")
    }

    let configStore = InMemoryConfigStore()
    let configPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: configStore
    )

    configPath.setSingleSessionEnforcement(false)
    assert(configStore.config.enforceSingleSession == false)
    assert(configPath.lastError == nil)
}

private let _sessionLifecycleGuardrailsUnitChecksExecuted: Void = {
    runSessionLifecycleGuardrailsUnitChecks()
}()
