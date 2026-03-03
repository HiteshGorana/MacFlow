import FlowCore

func runFlowCoreUnitSmokeChecks() {
    let happyPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: []),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    assert(happyPath.isListening == false)
    happyPath.startDictation()
    assert(happyPath.isListening == true)
    happyPath.stopDictation()
    assert(happyPath.isListening == false)

    let missingPermissionPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: [.microphone]),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    missingPermissionPath.startDictation()
    assert(missingPermissionPath.isListening == false)
    assert(missingPermissionPath.lastError != nil)
}

private let _unitSmokeChecksExecuted: Void = {
    runFlowCoreUnitSmokeChecks()
}()
