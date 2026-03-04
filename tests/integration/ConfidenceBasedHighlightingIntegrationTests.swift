import FlowCore
import FlowFeatures

@MainActor
func runConfidenceBasedHighlightingIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                partialTranscriptionEnabled: true,
                confidenceHighlightingEnabled: true
            )
        )
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .hotkey)
    primarySpeech.simulatePartialTranscript(
        text: "flow should mark uncertain words",
        stability: 0.94,
        confidenceSpans: [
            TranscriptConfidenceSpan(location: 0, length: 4, confidence: 0.88),
            TranscriptConfidenceSpan(location: 5, length: 6, confidence: 0.9),
            TranscriptConfidenceSpan(location: 12, length: 4, confidence: 0.22),
            TranscriptConfidenceSpan(location: 17, length: 9, confidence: 0.91),
            TranscriptConfidenceSpan(location: 27, length: 5, confidence: 0.82)
        ]
    )

    assert(primaryPath.partialTranscript == "flow should mark uncertain words")
    assert(primaryPath.partialTranscriptConfidenceSpans.count == 1)
    assert(primaryPath.confidenceHighlightingState == .active)

    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.lastTranscript == "flow should mark uncertain words")
    assert(primaryPath.lastTranscriptConfidenceSpans.count == 1)
    assert(primaryPath.confidenceHighlightingState == .success)
    assert(primaryInsertion.insertedValues.last == "flow should mark uncertain words")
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
                partialTranscriptionEnabled: true,
                confidenceHighlightingEnabled: true
            )
        )
    )

    _ = DictationPlaceholderView().environmentObject(recoveryPath)
    _ = StatusMenuView().environmentObject(recoveryPath)

    recoveryPath.beginHoldToTalk(triggerSource: .ui)
    recoverySpeech.simulatePartialTranscript(
        text: "metadata failure still transcribes",
        stability: 0.9,
        confidenceSpans: [TranscriptConfidenceSpan(location: 999, length: 3, confidence: 0.1)]
    )

    assert(recoveryPath.partialTranscript == "metadata failure still transcribes")
    assert(recoveryPath.confidenceHighlightingState == .failed)
    assert(recoveryPath.currentErrorEvent == nil)

    recoveryPath.setConfidenceHighlightingEnabled(false)
    assert(recoveryPath.confidenceHighlightingState == .disabled)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    assert(recoveryPath.lastTranscript == "metadata failure still transcribes")
    assert(recoveryInsertion.insertedValues.last == "metadata failure still transcribes")
    assert(recoveryPath.currentErrorEvent == nil)
}

private let _confidenceBasedHighlightingIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runConfidenceBasedHighlightingIntegrationChecks()
    }
}()
