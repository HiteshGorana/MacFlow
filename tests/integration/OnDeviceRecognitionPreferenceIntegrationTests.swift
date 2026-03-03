import FlowCore
import FlowFeatures

@MainActor
func runOnDeviceRecognitionPreferenceIntegrationChecks() {
    let fallbackSpeech = StubSpeechService(supportsOnDeviceRecognition: false)
    let fallbackPath = AppContainer(
        speechService: fallbackSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(preferOnDeviceRecognition: true))
    )

    _ = SettingsRootView().environmentObject(fallbackPath)
    _ = DictationPlaceholderView().environmentObject(fallbackPath)
    _ = StatusMenuView().environmentObject(fallbackPath)

    assert(fallbackPath.onDeviceRecognitionStatus == .preferredFallback)
    assert(fallbackPath.preferOnDeviceRecognition)

    fallbackPath.beginHoldToTalk(triggerSource: .ui)
    fallbackSpeech.simulatePartialTranscript(text: "fallback recognition still works", stability: 0.8)
    fallbackPath.endHoldToTalk(reason: .userRelease)

    assert(fallbackPath.lastTranscript == "fallback recognition still works")
    assert(fallbackPath.currentErrorEvent == nil)

    fallbackPath.setPreferOnDeviceRecognition(false)
    assert(fallbackPath.onDeviceRecognitionStatus == .disabled)
    assert(fallbackPath.preferOnDeviceRecognition == false)
    if case .configUpdate(let command)? = fallbackPath.recentCommands.last {
        assert(command.patch.preferOnDeviceRecognition == false)
    } else {
        assertionFailure("Expected config.update command for preferOnDeviceRecognition toggle off")
    }

    fallbackPath.setPreferOnDeviceRecognition(true)
    assert(fallbackPath.onDeviceRecognitionStatus == .preferredFallback)
    assert(fallbackSpeech.preferenceUpdateCount >= 3)

    let supportedSpeech = StubSpeechService(supportsOnDeviceRecognition: true)
    let supportedPath = AppContainer(
        speechService: supportedSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(preferOnDeviceRecognition: true))
    )

    _ = SettingsRootView().environmentObject(supportedPath)
    supportedPath.refreshOnDeviceRecognitionStatus()
    assert(supportedPath.onDeviceRecognitionStatus == .preferredAndAvailable)
    assert(supportedSpeech.prefersOnDeviceRecognition)
}

private let _onDeviceRecognitionPreferenceIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runOnDeviceRecognitionPreferenceIntegrationChecks()
    }
}()
