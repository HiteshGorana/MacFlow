import FlowCore
import FlowFeatures

@MainActor
func runTextExpanderIntegrationChecks() {
    let monitor = StubTextInputMonitorService()
    let insertion = StubInsertionService()
    let container = AppContainer(
        speechService: StubSpeechService(),
        insertionService: insertion,
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(
            statuses: [
                .microphone: .authorized,
                .speechRecognition: .authorized,
                .accessibility: .authorized,
                .inputMonitoring: .authorized,
            ]
        ),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: AppConfig(textExpanderEnabled: true)),
        textInputMonitorService: monitor,
        textExpanderStore: InMemoryTextExpanderStore(
            snippets: [
                TextExpanderSnippet(trigger: ":addr", replacement: "221B Baker Street")
            ]
        )
    )

    _ = SettingsRootView().environmentObject(container)
    _ = TextExpanderSettingsView().environmentObject(container)

    monitor.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitor.emit(characters: "a", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitor.emit(characters: "d", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    monitor.emit(characters: "d", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    monitor.emit(characters: "r", keyCode: 3, targetAppBundleId: "com.apple.TextEdit")
    monitor.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")

    assert(container.textExpanderExpansionCount == 1)
    assert(insertion.insertedValues.last == "221B Baker Street ")
    assert(container.currentErrorEvent == nil)

    let fallbackMonitor = StubTextInputMonitorService()
    let fallbackInsertion = StubInsertionService(shouldFail: true)
    let fallbackContainer = AppContainer(
        speechService: StubSpeechService(),
        insertionService: fallbackInsertion,
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(
            statuses: [
                .microphone: .authorized,
                .speechRecognition: .authorized,
                .accessibility: .authorized,
                .inputMonitoring: .authorized,
            ]
        ),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: AppConfig(textExpanderEnabled: true)),
        textInputMonitorService: fallbackMonitor,
        textExpanderStore: InMemoryTextExpanderStore(
            snippets: [
                TextExpanderSnippet(trigger: ":sig", replacement: "Regards")
            ]
        )
    )

    fallbackMonitor.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    fallbackMonitor.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    fallbackMonitor.emit(characters: "i", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    fallbackMonitor.emit(characters: "g", keyCode: 3, targetAppBundleId: "com.apple.TextEdit")
    fallbackMonitor.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")

    assert(fallbackContainer.textExpanderExpansionCount == 1)
    assert(fallbackContainer.currentErrorEvent == nil)
    assert(fallbackInsertion.insertedValues.last == "Regards ")
}

private let _textExpanderIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runTextExpanderIntegrationChecks()
    }
}()
