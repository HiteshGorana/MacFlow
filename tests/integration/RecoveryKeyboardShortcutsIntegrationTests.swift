import FlowCore
import FlowFeatures

@MainActor
func runRecoveryKeyboardShortcutsIntegrationChecks() {
    let insertionFailureSpeech = StubSpeechService()
    let fallbackCopyService = StubFallbackInsertionService()
    let insertionFailurePath = AppContainer(
        speechService: insertionFailureSpeech,
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: fallbackCopyService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(fallbackInsertionEnabled: true))
    )

    _ = PermissionsPlaceholderView().environmentObject(insertionFailurePath)
    _ = InsertionPlaceholderView().environmentObject(insertionFailurePath)
    _ = StatusMenuView().environmentObject(insertionFailurePath)

    insertionFailurePath.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    insertionFailureSpeech.simulatePartialTranscript(text: "integration keyboard recovery copy", stability: 0.78)
    insertionFailurePath.endHoldToTalk(reason: .userRelease)

    assert(insertionFailurePath.currentErrorEvent?.code == FlowErrorCode.insertionFailed.rawValue)
    let copied = insertionFailurePath.copyRecoveryTranscriptToClipboard()
    assert(copied)
    assert(fallbackCopyService.copiedValues.contains("integration keyboard recovery copy"))
    assert(insertionFailurePath.currentErrorEvent == nil)
    assert(insertionFailurePath.lastTranscript == "integration keyboard recovery copy")

    let permissionService = StubPermissionService(
        statuses: [
            .microphone: .denied,
            .speechRecognition: .authorized,
            .accessibility: .authorized,
        ]
    )
    let permissionRecoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: permissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    _ = PermissionsPlaceholderView().environmentObject(permissionRecoveryPath)
    permissionRecoveryPath.startDictation(triggerSource: .ui)
    assert(permissionRecoveryPath.currentErrorEvent?.code == FlowErrorCode.permissionsMissing.rawValue)
    let opened = permissionRecoveryPath.openRecoverySettings()
    assert(opened)
    assert(permissionService.openedSettingsKinds.contains(.microphone))
}

private let _recoveryKeyboardShortcutsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runRecoveryKeyboardShortcutsIntegrationChecks()
    }
}()
