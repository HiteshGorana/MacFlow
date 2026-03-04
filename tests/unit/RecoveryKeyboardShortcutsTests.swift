import FlowCore

func runRecoveryKeyboardShortcutsUnitChecks() {
    let insertionFailureSpeech = StubSpeechService()
    let copyFallbackService = StubFallbackInsertionService()
    let insertionFailurePath = AppContainer(
        speechService: insertionFailureSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: copyFallbackService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    )

    insertionFailurePath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.TextEdit")
    insertionFailureSpeech.simulatePartialTranscript(text: "copy me from recovery", stability: 0.82)
    insertionFailurePath.stopDictation(reason: .userRelease)

    assert(insertionFailurePath.currentErrorEvent?.code == FlowErrorCode.insertionFailed.rawValue)
    let copiedFromFallback = insertionFailurePath.copyRecoveryTranscriptToClipboard()
    assert(copiedFromFallback)
    assert(copyFallbackService.copiedValues.contains("copy me from recovery"))
    assert(insertionFailurePath.currentErrorEvent == nil)
    assert(insertionFailurePath.lastTranscript == "copy me from recovery")

    let emptyCopyPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )
    assert(emptyCopyPath.copyRecoveryTranscriptToClipboard() == false)

    let copyFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(copyShouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )
    copyFailurePath.handleFinalTranscript("copy failure transcript", shouldInsert: false)
    assert(copyFailurePath.copyRecoveryTranscriptToClipboard() == false)
    assert(copyFailurePath.currentErrorEvent?.code == FlowErrorCode.insertionFailed.rawValue)

    let permissionService = StubPermissionService(
        statuses: [
            .microphone: .denied,
            .speechRecognition: .authorized,
            .accessibility: .authorized,
        ]
    )
    let settingsPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: permissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    settingsPath.startDictation()
    let openedSettings = settingsPath.openRecoverySettings()
    assert(openedSettings)
    assert(permissionService.openedSettingsKinds.contains(.microphone))

    let noSettingsPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )
    assert(noSettingsPath.openRecoverySettings() == false)
}

private let _recoveryKeyboardShortcutsUnitChecksExecuted: Void = {
    runRecoveryKeyboardShortcutsUnitChecks()
}()
