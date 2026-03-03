import FlowCore
import FlowFeatures

@MainActor
func runBootstrapIntegrationSmokeChecks() {
    let container = AppContainer()
    assert(container.isListening == false)
    assert(container.lastTranscript.isEmpty)

    _ = StatusMenuView()
    _ = SettingsRootView()

    let insertionPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    insertionPath.handleFinalTranscript("integration smoke")
    assert(insertionPath.lastTranscript == "integration smoke")
    assert(insertionPath.lastError == nil)
}

private let _integrationSmokeChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runBootstrapIntegrationSmokeChecks()
    }
}()
