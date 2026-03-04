import FlowCore
import Foundation

func runTextExpanderRuntimeUnitChecks() {
    var nowMs: Int64 = 10_000
    let monitorService = StubTextInputMonitorService(timestampProvider: { nowMs })
    let insertionService = StubInsertionService()
    let speechService = StubSpeechService()
    let textStore = InMemoryTextExpanderStore(
        snippets: [
            TextExpanderSnippet(
                trigger: ":sig",
                replacement: "Regards",
                isEnabled: true,
                appFilter: .allowAll,
                createdAtMs: 10,
                updatedAtMs: 10
            ),
            TextExpanderSnippet(
                trigger: ":hello",
                replacement: "hello {{args}}",
                isEnabled: true,
                appFilter: .allowAll,
                createdAtMs: 11,
                updatedAtMs: 11
            ),
            TextExpanderSnippet(
                trigger: ":meet",
                replacement: "Hi {{arg1}} from {{arg2}}.",
                isEnabled: true,
                appFilter: .allowAll,
                createdAtMs: 12,
                updatedAtMs: 12
            )
        ]
    )
    let configStore = InMemoryConfigStore(config: AppConfig(textExpanderEnabled: true))
    let permissionService = StubPermissionService(
        statuses: [
            .microphone: .authorized,
            .speechRecognition: .authorized,
            .accessibility: .authorized,
            .inputMonitoring: .authorized,
        ]
    )

    let runtimePath = AppContainer(
        speechService: speechService,
        insertionService: insertionService,
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: permissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: configStore,
        textInputMonitorService: monitorService,
        textExpanderStore: textStore,
        timestampProvider: { nowMs }
    )

    assert(runtimePath.textExpanderRuntimeState == .monitoring)
    assert(monitorService.isMonitoring)
    assert(monitorService.startCount >= 1)

    monitorService.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "g", keyCode: 3, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")

    assert(runtimePath.textExpanderExpansionCount == 1)
    assert(insertionService.insertedValues.last == "Regards ")
    assert(runtimePath.textExpanderLastExpandedTrigger == ":sig")

    monitorService.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "g", keyCode: 3, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    assert(runtimePath.textExpanderExpansionCount == 1)

    nowMs += 260
    monitorService.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "g", keyCode: 3, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    assert(runtimePath.textExpanderExpansionCount == 2)

    nowMs += 300
    monitorService.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "h", keyCode: 4, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "l", keyCode: 37, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "l", keyCode: 37, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "o", keyCode: 31, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "h", keyCode: 4, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 34, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "t", keyCode: 17, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "h", keyCode: 4, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    assert(runtimePath.textExpanderExpansionCount == 3)
    assert(insertionService.insertedValues.last == "hello hitesh ")

    nowMs += 300
    monitorService.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "m", keyCode: 46, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "t", keyCode: 17, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "h", keyCode: 4, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 34, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "t", keyCode: 17, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "s", keyCode: 1, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "h", keyCode: 4, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "j", keyCode: 38, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "a", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "i", keyCode: 34, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "p", keyCode: 35, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "u", keyCode: 32, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: "r", keyCode: 15, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    assert(runtimePath.textExpanderExpansionCount == 4)
    assert(insertionService.insertedValues.last == "Hi hitesh from jaipur. ")

    let burstStart = Date()
    for _ in 0..<5_000 {
        nowMs += 1
        monitorService.emit(characters: "x", keyCode: 7, targetAppBundleId: "com.apple.TextEdit")
    }
    nowMs += 1
    monitorService.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    let burstElapsedMs = Date().timeIntervalSince(burstStart) * 1000
    assert(burstElapsedMs < 2_500)

    runtimePath.startDictation()
    assert(runtimePath.isListening)
    assert(runtimePath.textExpanderRuntimeState == .paused)
    assert(monitorService.isMonitoring == false)

    runtimePath.stopDictation()
    assert(runtimePath.textExpanderRuntimeState == .monitoring)
    assert(monitorService.isMonitoring)

    let deniedMonitor = StubTextInputMonitorService()
    let deniedPermissionsPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(
            statuses: [
                .microphone: .authorized,
                .speechRecognition: .authorized,
                .accessibility: .authorized,
                .inputMonitoring: .denied,
            ]
        ),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: AppConfig(textExpanderEnabled: true)),
        textInputMonitorService: deniedMonitor,
        textExpanderStore: InMemoryTextExpanderStore(
            snippets: [
                TextExpanderSnippet(trigger: ":x", replacement: "expanded")
            ]
        )
    )
    assert(deniedPermissionsPath.textExpanderRuntimeState == .permissionRequired)
    assert(deniedMonitor.isMonitoring == false)

    let dateMonitor = StubTextInputMonitorService(timestampProvider: { nowMs })
    let dateInsertion = StubInsertionService()
    let datePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: dateInsertion,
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
        textInputMonitorService: dateMonitor,
        textExpanderStore: InMemoryTextExpanderStore(
            snippets: [TextExpanderSnippet(trigger: ":date", replacement: "{{date}}")]
        ),
        timestampProvider: { nowMs }
    )
    assert(datePath.textExpanderRuntimeState == .monitoring)

    nowMs += 1_000
    dateMonitor.emit(characters: ":", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    dateMonitor.emit(characters: "d", keyCode: 2, targetAppBundleId: "com.apple.TextEdit")
    dateMonitor.emit(characters: "a", keyCode: 0, targetAppBundleId: "com.apple.TextEdit")
    dateMonitor.emit(characters: "t", keyCode: 17, targetAppBundleId: "com.apple.TextEdit")
    dateMonitor.emit(characters: "e", keyCode: 14, targetAppBundleId: "com.apple.TextEdit")
    dateMonitor.emit(characters: " ", keyCode: 49, targetAppBundleId: "com.apple.TextEdit")
    guard let dateExpansion = dateInsertion.insertedValues.last else {
        assertionFailure("Expected date expansion insertion")
        return
    }
    assert(dateExpansion.range(of: #"^\d{4}-\d{2}-\d{2}\s$"#, options: .regularExpression) != nil)

    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-text-expander-seed-\(UUID().uuidString)", isDirectory: true)
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }
    let fileStoreURL = tempRoot.appendingPathComponent("text-expander.json")
    let fileStore = FileTextExpanderStore(fileURL: fileStoreURL)
    assert(fileStore.snippets.isEmpty)

    _ = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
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
        configStore: InMemoryConfigStore(config: AppConfig(textExpanderEnabled: false)),
        textInputMonitorService: StubTextInputMonitorService(timestampProvider: { nowMs }),
        textExpanderStore: fileStore,
        timestampProvider: { nowMs }
    )
    let seededStore = FileTextExpanderStore(fileURL: fileStoreURL)
    let seededTriggers = Set(seededStore.snippets.map { $0.trigger.lowercased() })
    assert(seededTriggers.contains(":date"))
    assert(seededTriggers.contains(":time"))
    assert(seededTriggers.contains(":datetime"))
}

private let _textExpanderRuntimeUnitChecksExecuted: Void = {
    runTextExpanderRuntimeUnitChecks()
}()
