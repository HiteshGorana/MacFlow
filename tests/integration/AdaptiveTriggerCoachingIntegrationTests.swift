import FlowCore
import FlowFeatures

@MainActor
func runAdaptiveTriggerCoachingIntegrationChecks() {
    var nowMs: Int64 = 5_000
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
                adaptiveTriggerCoachingEnabled: true
            )
        ),
        timestampProvider: { nowMs }
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    for _ in 1...3 {
        primaryPath.beginHoldToTalk(triggerSource: .hotkey)
        nowMs += 450
        primaryPath.endHoldToTalk(reason: .userRelease)
    }

    assert(primaryPath.adaptiveTriggerCoachingState == .tipAvailable)
    assert(primaryPath.adaptiveTriggerCoachingTip?.kind == .holdSlightlyLonger)
    assert(primaryPath.adaptiveTriggerTipDisplayCount == 1)
    assert(primaryPath.lastTranscript.isEmpty)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    nowMs += 1_600
    primarySpeech.simulatePartialTranscript(text: "integration stable trigger", stability: 0.9)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.lastTranscript == "integration stable trigger")
    assert(primaryInsertion.insertedValues.last == "integration stable trigger")
    assert(primaryPath.adaptiveTriggerCoachingState == .resolved)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)
    assert(primaryPath.currentErrorEvent == nil)

    var recoveryNowMs: Int64 = 12_000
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
                adaptiveTriggerCoachingEnabled: true
            )
        ),
        timestampProvider: { recoveryNowMs }
    )

    _ = DictationPlaceholderView().environmentObject(recoveryPath)
    _ = StatusMenuView().environmentObject(recoveryPath)

    for _ in 1...3 {
        recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
        recoveryNowMs += 300
        recoveryPath.endHoldToTalk(reason: .error)
    }

    assert(recoveryPath.adaptiveTriggerCoachingState == .failed)
    assert(recoveryPath.adaptiveTriggerCoachingTip == nil)
    assert(recoveryPath.lastTranscript.isEmpty)

    recoveryPath.setAdaptiveTriggerCoachingEnabled(false)
    assert(recoveryPath.adaptiveTriggerCoachingState == .disabled)

    recoveryPath.setAdaptiveTriggerCoachingEnabled(true)
    assert(recoveryPath.adaptiveTriggerCoachingState == .monitoring)
    assert(recoveryPath.adaptiveTriggerCoachingTip == nil)

    recoveryPath.beginHoldToTalk(triggerSource: .ui)
    recoveryNowMs += 1_500
    recoverySpeech.simulatePartialTranscript(text: "recovered integration trigger", stability: 0.88)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    assert(recoveryPath.lastTranscript == "recovered integration trigger")
    assert(recoveryInsertion.insertedValues.last == "recovered integration trigger")
    assert(recoveryPath.adaptiveTriggerCoachingState == .resolved)
    assert(recoveryPath.currentErrorEvent == nil)
}

private let _adaptiveTriggerCoachingIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runAdaptiveTriggerCoachingIntegrationChecks()
    }
}()
