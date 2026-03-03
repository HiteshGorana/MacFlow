import FlowCore

private final class NonConfigurableSpeechService: SpeechService {
    private(set) var isListening = false

    func startDictation() throws {
        isListening = true
    }

    func stopDictation() {
        isListening = false
    }
}

func runOnDeviceRecognitionPreferenceUnitChecks() {
    let supportedConfigStore = InMemoryConfigStore(config: .init(preferOnDeviceRecognition: true))
    let supportedSpeech = StubSpeechService(supportsOnDeviceRecognition: true)
    let supportedPath = AppContainer(
        speechService: supportedSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: supportedConfigStore
    )

    assert(supportedPath.preferOnDeviceRecognition)
    assert(supportedPath.onDeviceRecognitionStatus == .preferredAndAvailable)
    assert(supportedSpeech.prefersOnDeviceRecognition)
    assert(supportedSpeech.preferenceUpdateCount >= 1)

    supportedPath.setPreferOnDeviceRecognition(false)
    assert(supportedPath.preferOnDeviceRecognition == false)
    assert(supportedPath.onDeviceRecognitionStatus == .disabled)
    assert(supportedConfigStore.config.preferOnDeviceRecognition == false)
    assert(supportedSpeech.prefersOnDeviceRecognition == false)
    if case .configUpdate(let command)? = supportedPath.recentCommands.last {
        assert(command.patch.preferOnDeviceRecognition == false)
    } else {
        assertionFailure("Expected config.update command for preferOnDeviceRecognition")
    }

    supportedPath.setPreferOnDeviceRecognition(true)
    assert(supportedPath.onDeviceRecognitionStatus == .preferredAndAvailable)
    assert(supportedConfigStore.config.preferOnDeviceRecognition)
    assert(supportedSpeech.prefersOnDeviceRecognition)

    let fallbackSpeech = StubSpeechService(supportsOnDeviceRecognition: false)
    let fallbackPath = AppContainer(
        speechService: fallbackSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(preferOnDeviceRecognition: true))
    )

    assert(fallbackPath.onDeviceRecognitionStatus == .preferredFallback)
    fallbackPath.startDictation()
    assert(fallbackPath.isListening)
    fallbackPath.stopDictation(reason: .userCancel)
    assert(fallbackPath.lastError == nil)

    let nonConfigurablePath = AppContainer(
        speechService: NonConfigurableSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(preferOnDeviceRecognition: true))
    )
    assert(nonConfigurablePath.onDeviceRecognitionStatus == .preferredFallback)

    nonConfigurablePath.setPreferOnDeviceRecognition(false)
    assert(nonConfigurablePath.onDeviceRecognitionStatus == .disabled)
}

private let _onDeviceRecognitionPreferenceUnitChecksExecuted: Void = {
    runOnDeviceRecognitionPreferenceUnitChecks()
}()
