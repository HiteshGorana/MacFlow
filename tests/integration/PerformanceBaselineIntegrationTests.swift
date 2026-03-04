import FlowCore
import FlowFeatures
import Foundation

@MainActor
func runPerformanceBaselineIntegrationChecks() {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-performance-baseline-integration-\(UUID().uuidString)", isDirectory: true)
    let configURL = tempRoot.appendingPathComponent("config.json")
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let firstSpeech = StubSpeechService()
    let firstInsertion = StubInsertionService()
    let firstPath = AppContainer(
        speechService: firstSpeech,
        insertionService: firstInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        performanceSamplingService: StubPerformanceSamplingService(
            fallbackSample: RuntimeResourceSample(timestampMs: 0, cpuPercent: 1.0, memoryMB: 200)
        ),
        configStore: FileConfigStore(fileURL: configURL)
    )

    _ = SettingsRootView().environmentObject(firstPath)
    _ = DictationPlaceholderView().environmentObject(firstPath)

    firstPath.setPerformanceProfile(.efficiency)
    firstPath.beginHoldToTalk(triggerSource: .hotkey)
    firstSpeech.simulatePartialTranscript(text: "persisted performance profile", stability: 0.78)
    firstPath.endHoldToTalk(reason: .userRelease)

    assert(firstPath.lastTranscript == "persisted performance profile")
    assert(firstInsertion.insertedValues.last == "persisted performance profile")

    let secondPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        performanceSamplingService: StubPerformanceSamplingService(
            fallbackSample: RuntimeResourceSample(timestampMs: 0, cpuPercent: 0.9, memoryMB: 210)
        ),
        configStore: FileConfigStore(fileURL: configURL)
    )

    _ = SettingsRootView().environmentObject(secondPath)
    assert(secondPath.performanceProfile == .efficiency)

    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        performanceSamplingService: StubPerformanceSamplingService(
            samples: [
                RuntimeResourceSample(timestampMs: 0, cpuPercent: 26, memoryMB: 720),
                RuntimeResourceSample(timestampMs: 0, cpuPercent: 22, memoryMB: 700),
                RuntimeResourceSample(timestampMs: 0, cpuPercent: 1.1, memoryMB: 240)
            ],
            fallbackSample: RuntimeResourceSample(timestampMs: 0, cpuPercent: 1.1, memoryMB: 240)
        ),
        configStore: InMemoryConfigStore(config: .init(performanceProfile: .balanced))
    )

    _ = DictationPlaceholderView().environmentObject(recoveryPath)
    _ = SettingsRootView().environmentObject(recoveryPath)

    recoveryPath.handleFinalTranscript("preserve transcript across performance recovery", shouldInsert: false)
    recoveryPath.refreshPerformanceBaseline()
    assert(recoveryPath.performanceBaselineState == .critical)
    recoveryPath.refreshPerformanceBaseline()
    assert(recoveryPath.performanceBaselineState == .idle || recoveryPath.performanceBaselineState == .healthy)
    assert(recoveryPath.lastTranscript == "preserve transcript across performance recovery")
}

private let _performanceBaselineIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runPerformanceBaselineIntegrationChecks()
    }
}()

