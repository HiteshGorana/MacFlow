import FlowCore

func runPerformanceBaselineUnitChecks() {
    var now: Int64 = 1_000
    let speech = StubSpeechService()
    let insertion = StubInsertionService()
    let sampler = StubPerformanceSamplingService(
        samples: [
            RuntimeResourceSample(timestampMs: 0, cpuPercent: 1.0, memoryMB: 180),
            RuntimeResourceSample(timestampMs: 0, cpuPercent: 20.0, memoryMB: 260),
            RuntimeResourceSample(timestampMs: 0, cpuPercent: 3.0, memoryMB: 240),
            RuntimeResourceSample(timestampMs: 0, cpuPercent: 3.0, memoryMB: 240)
        ],
        fallbackSample: RuntimeResourceSample(timestampMs: 0, cpuPercent: 1.2, memoryMB: 200)
    )
    let configStore = InMemoryConfigStore(config: .init(performanceProfile: .balanced))
    let primaryPath = AppContainer(
        speechService: speech,
        insertionService: insertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        performanceSamplingService: sampler,
        configStore: configStore,
        timestampProvider: { now }
    )

    primaryPath.startDictation(triggerSource: .ui)
    now = 1_180
    speech.simulatePartialTranscript(text: "performance baseline sample", stability: 0.82)
    primaryPath.stopDictation(reason: .userRelease)

    assert(primaryPath.performanceFirstPartialP50Ms == 180)
    assert(primaryPath.performanceFirstPartialP95Ms == 180)
    assert(primaryPath.performanceRefreshCount >= 3)

    primaryPath.setPerformanceProfile(.efficiency)
    assert(primaryPath.performanceProfile == .efficiency)
    assert(configStore.config.performanceProfile == .efficiency)
    if case .configUpdate(let update)? = primaryPath.recentCommands.last {
        assert(update.patch.performanceProfile == .efficiency)
    } else {
        assertionFailure("Expected config.update command for performance profile")
    }

    let partialEventCountBefore = primaryPath.recentEvents.reduce(into: 0) { count, event in
        if case .transcriptPartial = event {
            count += 1
        }
    }

    now = 2_000
    primaryPath.startDictation(triggerSource: .ui)
    now = 2_090
    speech.simulatePartialTranscript(text: "event one", stability: 0.42)
    now = 2_120
    speech.simulatePartialTranscript(text: "event two", stability: 0.45)
    primaryPath.stopDictation(reason: .userRelease)

    let partialEventCountAfter = primaryPath.recentEvents.reduce(into: 0) { count, event in
        if case .transcriptPartial = event {
            count += 1
        }
    }
    assert(primaryPath.partialTranscript.isEmpty)
    assert(primaryPath.lastTranscript == "event two")
    assert(partialEventCountAfter - partialEventCountBefore == 1)

    let criticalPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        performanceSamplingService: StubPerformanceSamplingService(
            fallbackSample: RuntimeResourceSample(
                timestampMs: 0,
                cpuPercent: 28,
                memoryMB: 760
            )
        ),
        configStore: InMemoryConfigStore(config: .init(performanceProfile: .balanced))
    )

    criticalPath.refreshPerformanceBaseline()
    assert(criticalPath.performanceBaselineState == .critical)
    assert(!criticalPath.performanceOverBudgetReasons.isEmpty)
}

private let _performanceBaselineUnitChecksExecuted: Void = {
    runPerformanceBaselineUnitChecks()
}()

