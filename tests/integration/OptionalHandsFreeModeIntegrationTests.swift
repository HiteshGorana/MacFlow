import FlowCore
import FlowFeatures

@MainActor
func runOptionalHandsFreeModeIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                holdToTalkEnabled: true,
                handsFreeModeEnabled: true
            )
        )
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.toggleHandsFreeDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    assert(primaryPath.isListening)
    assert(primaryPath.handsFreeModeState == .listening)
    primarySpeech.simulatePartialTranscript(text: "integration hands free mode", stability: 0.9)
    primaryPath.toggleHandsFreeDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")

    assert(primaryPath.isListening == false)
    assert(primaryPath.handsFreeModeState == .success)
    assert(primaryPath.lastTranscript == "integration hands free mode")
    assert(primaryInsertion.insertedValues.last == "integration hands free mode")
    assert(primaryPath.currentErrorEvent == nil)

    let recoverySpeech = StubSpeechService()
    let recoveryInsertion = StubInsertionService()
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: recoveryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                holdToTalkEnabled: true,
                handsFreeModeEnabled: false
            )
        )
    )

    _ = DictationPlaceholderView().environmentObject(recoveryPath)
    _ = StatusMenuView().environmentObject(recoveryPath)

    recoveryPath.handleFinalTranscript("keep transcript in hands-free recovery", shouldInsert: false)
    recoveryPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(recoveryPath.handsFreeModeState == .failed)
    assert(recoveryPath.currentErrorEvent?.code == FlowErrorCode.handsFreeModeDisabled.rawValue)
    assert(recoveryPath.lastTranscript == "keep transcript in hands-free recovery")

    let recovered = recoveryPath.retryLastRecoverableError()
    assert(recovered)
    assert(recoveryPath.handsFreeModeEnabled)
    assert(recoveryPath.handsFreeModeState == .ready)
    assert(recoveryPath.currentErrorEvent == nil)

    recoveryPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(recoveryPath.isListening)
    recoverySpeech.simulatePartialTranscript(text: "recovered hands free mode", stability: 0.83)
    recoveryPath.toggleHandsFreeDictation(triggerSource: .ui)
    assert(recoveryPath.isListening == false)
    assert(recoveryPath.handsFreeModeState == .success)
    assert(recoveryInsertion.insertedValues.last == "recovered hands free mode")
}

private let _optionalHandsFreeModeIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runOptionalHandsFreeModeIntegrationChecks()
    }
}()
