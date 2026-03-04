import FlowCore

func runAdaptiveTriggerCoachingUnitChecks() {
    var nowMs: Int64 = 1_000
    let primarySpeech = StubSpeechService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: StubInsertionService(),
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

    assert(primaryPath.adaptiveTriggerCoachingEnabled)
    assert(primaryPath.adaptiveTriggerCoachingState == .monitoring)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)

    for attempt in 1...3 {
        primaryPath.beginHoldToTalk(triggerSource: .hotkey)
        nowMs += 400
        primaryPath.endHoldToTalk(reason: .userRelease)

        if attempt < 3 {
            assert(primaryPath.adaptiveTriggerCoachingState == .monitoring)
            assert(primaryPath.adaptiveTriggerCoachingTip == nil)
        }
    }

    assert(primaryPath.adaptiveTriggerShortFailureStreak == 3)
    assert(primaryPath.adaptiveTriggerCoachingState == .tipAvailable)
    assert(primaryPath.adaptiveTriggerCoachingTip?.kind == .holdSlightlyLonger)
    assert(primaryPath.adaptiveTriggerTipDisplayCount == 1)

    primaryPath.dismissAdaptiveTriggerCoachingTip()
    assert(primaryPath.adaptiveTriggerCoachingState == .resolved)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)
    assert(primaryPath.adaptiveTriggerShortFailureStreak == 0)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    nowMs += 1_500
    primarySpeech.simulatePartialTranscript(text: "stable trigger dictation", stability: 0.93)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.lastTranscript == "stable trigger dictation")
    assert(primaryPath.adaptiveTriggerCoachingState == .resolved)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)
    assert(primaryPath.currentErrorEvent == nil)

    primaryPath.setAdaptiveTriggerCoachingEnabled(false)
    assert(primaryPath.adaptiveTriggerCoachingEnabled == false)
    assert(primaryPath.adaptiveTriggerCoachingState == .disabled)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    nowMs += 300
    primaryPath.endHoldToTalk(reason: .userRelease)
    assert(primaryPath.adaptiveTriggerCoachingState == .disabled)
    assert(primaryPath.adaptiveTriggerCoachingTip == nil)

    var recoveryNowMs: Int64 = 9_000
    let recoverySpeech = StubSpeechService()
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: StubInsertionService(),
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

    for _ in 1...3 {
        recoveryPath.beginHoldToTalk(triggerSource: .hotkey)
        recoveryNowMs += 350
        recoveryPath.endHoldToTalk(reason: .error)
    }

    assert(recoveryPath.adaptiveTriggerShortFailureStreak == 3)
    assert(recoveryPath.adaptiveTriggerCoachingState == .failed)
    assert(recoveryPath.adaptiveTriggerCoachingTip == nil)

    recoveryPath.beginHoldToTalk(triggerSource: .ui)
    recoveryNowMs += 1_400
    recoverySpeech.simulatePartialTranscript(text: "recovered after failed pattern", stability: 0.88)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    assert(recoveryPath.lastTranscript == "recovered after failed pattern")
    assert(recoveryPath.adaptiveTriggerCoachingState == .resolved)
    assert(recoveryPath.adaptiveTriggerShortFailureStreak == 0)
    assert(recoveryPath.currentErrorEvent == nil)
}

private let _adaptiveTriggerCoachingUnitChecksExecuted: Void = {
    runAdaptiveTriggerCoachingUnitChecks()
}()
