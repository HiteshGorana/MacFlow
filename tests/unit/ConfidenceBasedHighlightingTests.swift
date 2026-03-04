import FlowCore

func runConfidenceBasedHighlightingUnitChecks() {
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

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    primarySpeech.simulatePartialTranscript(
        text: "sample is clear",
        stability: 0.94,
        confidenceSpans: [
            TranscriptConfidenceSpan(location: 0, length: 6, confidence: 0.91),
            TranscriptConfidenceSpan(location: 7, length: 2, confidence: 0.26),
            TranscriptConfidenceSpan(location: 10, length: 5, confidence: 0.87)
        ]
    )

    assert(primaryPath.partialTranscript == "sample is clear")
    assert(primaryPath.partialTranscriptConfidenceSpans.count == 1)
    assert(primaryPath.partialTranscriptConfidenceSpans.first?.location == 7)
    assert(primaryPath.confidenceHighlightingState == .active)
    assert(primaryPath.confidenceHighlightingMessage?.contains("1 low-confidence") == true)

    if case .transcriptPartial(let partialEvent)? = primaryPath.recentEvents.last {
        assert(partialEvent.lowConfidenceSpans?.count == 1)
        assert(partialEvent.lowConfidenceSpans?.first?.location == 7)
    } else {
        assertionFailure("Expected transcript.partial event with confidence spans")
    }

    primaryPath.endHoldToTalk(reason: .userRelease)
    assert(primaryPath.lastTranscript == "sample is clear")
    assert(primaryInsertion.insertedValues.last == "sample is clear")
    assert(primaryPath.lastTranscriptConfidenceSpans.count == 1)
    assert(primaryPath.confidenceHighlightingState == .success)

    let lastFinalEvent = primaryPath.recentEvents.reversed().first { event in
        if case .transcriptFinal = event {
            return true
        }
        return false
    }
    if case .transcriptFinal(let finalEvent)? = lastFinalEvent {
        assert(finalEvent.lowConfidenceSpans?.count == 1)
        assert(finalEvent.lowConfidenceSpans?.first?.location == 7)
    } else {
        assertionFailure("Expected transcript.final event with confidence spans")
    }

    let fallbackSpeech = StubSpeechService()
    let fallbackPath = AppContainer(
        speechService: fallbackSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                partialTranscriptionEnabled: true,
                confidenceHighlightingEnabled: true
            )
        )
    )

    fallbackPath.startDictation(triggerSource: .ui)
    fallbackSpeech.simulatePartialTranscript(text: "uncertain phrase", stability: 0.2)
    assert(fallbackPath.partialTranscript == "uncertain phrase")
    assert(fallbackPath.partialTranscriptConfidenceSpans.count >= 2)
    assert(fallbackPath.confidenceHighlightingState == .active)

    let lowStabilitySpanSpeech = StubSpeechService()
    let lowStabilitySpanPath = AppContainer(
        speechService: lowStabilitySpanSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                partialTranscriptionEnabled: true,
                confidenceHighlightingEnabled: true
            )
        )
    )

    lowStabilitySpanPath.startDictation(triggerSource: .ui)
    lowStabilitySpanSpeech.simulatePartialTranscript(
        text: "partial spans ignored",
        stability: 0.86,
        confidenceSpans: [
            TranscriptConfidenceSpan(location: 0, length: 7, confidence: 0.1),
            TranscriptConfidenceSpan(location: 8, length: 5, confidence: 0.12),
            TranscriptConfidenceSpan(location: 14, length: 7, confidence: 0.15)
        ]
    )
    assert(lowStabilitySpanPath.partialTranscript == "partial spans ignored")
    assert(lowStabilitySpanPath.partialTranscriptConfidenceSpans.isEmpty)

    let invalidMetadataSpeech = StubSpeechService()
    let invalidMetadataPath = AppContainer(
        speechService: invalidMetadataSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: .init(
                partialTranscriptionEnabled: true,
                confidenceHighlightingEnabled: true
            )
        )
    )

    invalidMetadataPath.startDictation(triggerSource: .ui)
    invalidMetadataSpeech.simulatePartialTranscript(
        text: "metadata failure",
        stability: 0.88,
        confidenceSpans: [TranscriptConfidenceSpan(location: 500, length: 3, confidence: 0.12)]
    )
    assert(invalidMetadataPath.partialTranscript == "metadata failure")
    assert(invalidMetadataPath.partialTranscriptConfidenceSpans.isEmpty)
    assert(invalidMetadataPath.confidenceHighlightingState == .failed)

    invalidMetadataPath.setConfidenceHighlightingEnabled(false)
    assert(invalidMetadataPath.confidenceHighlightingEnabled == false)
    assert(invalidMetadataPath.confidenceHighlightingState == .disabled)
    invalidMetadataSpeech.simulatePartialTranscript(
        text: "metadata failure recovered",
        stability: 0.25,
        confidenceSpans: [TranscriptConfidenceSpan(location: 0, length: 8, confidence: 0.11)]
    )
    assert(invalidMetadataPath.partialTranscriptConfidenceSpans.isEmpty)
    if case .transcriptPartial(let disabledEvent)? = invalidMetadataPath.recentEvents.last {
        assert(disabledEvent.lowConfidenceSpans == nil)
    } else {
        assertionFailure("Expected transcript.partial event after disabling highlighting")
    }
}

private let _confidenceBasedHighlightingUnitChecksExecuted: Void = {
    runConfidenceBasedHighlightingUnitChecks()
}()
