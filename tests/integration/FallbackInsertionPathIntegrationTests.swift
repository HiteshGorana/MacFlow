import FlowCore
import FlowFeatures

@MainActor
func runFallbackInsertionPathIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryFallbackService = StubFallbackInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: primaryFallbackService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = InsertionPlaceholderView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    primarySpeech.simulatePartialTranscript(text: "integration fallback text", stability: 0.85)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.lastTranscript == "integration fallback text")
    assert(primaryPath.insertionState == .failed)
    assert(primaryPath.fallbackInsertionState == .available)
    assert(primaryPath.fallbackBufferText == "integration fallback text")

    let copied = primaryPath.performFallbackCopy()
    assert(copied)
    assert(primaryPath.fallbackInsertionState == .copied)
    assert(primaryFallbackService.copiedValues == ["integration fallback text"])

    let inserted = primaryPath.performFallbackInsert()
    assert(inserted)
    assert(primaryPath.fallbackInsertionState == .inserted)
    assert(primaryFallbackService.fallbackInsertedValues == ["integration fallback text"])
    assert(primaryPath.currentErrorEvent == nil)

    let disabledSpeech = StubSpeechService()
    let disabledPath = AppContainer(
        speechService: disabledSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    )

    _ = InsertionPlaceholderView().environmentObject(disabledPath)
    disabledPath.setFallbackInsertionEnabled(false)
    disabledPath.beginHoldToTalk(triggerSource: .ui)
    disabledSpeech.simulatePartialTranscript(text: "no fallback path", stability: 0.7)
    disabledPath.endHoldToTalk(reason: .userRelease)

    assert(disabledPath.fallbackInsertionEnabled == false)
    assert(disabledPath.performFallbackCopy() == false)
    assert(disabledPath.performFallbackInsert() == false)
    assert(disabledPath.lastTranscript == "no fallback path")
}

private let _fallbackInsertionPathIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runFallbackInsertionPathIntegrationChecks()
    }
}()
