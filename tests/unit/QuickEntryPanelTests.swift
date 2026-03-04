import FlowCore

func runQuickEntryPanelUnitChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryStore = InMemoryConfigStore(config: .init(quickEntryPanelEnabled: true))
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: primaryStore
    )

    primaryPath.openQuickEntryPanel()
    assert(primaryPath.quickEntryPanelState == .ready)
    assert(primaryPath.quickEntryOpenCount == 1)

    primaryPath.startQuickEntryDictation()
    assert(primaryPath.quickEntryPanelState == .dictating)
    assert(primaryPath.isListening)

    primarySpeech.simulatePartialTranscript(text: "quick entry live draft", stability: 0.82)
    assert(primaryPath.quickEntryDraftText == "quick entry live draft")

    primaryPath.stopQuickEntryDictation()
    assert(primaryPath.quickEntryPanelState == .reviewing)
    assert(primaryPath.quickEntryDraftText == "quick entry live draft")

    let inserted = primaryPath.insertQuickEntryDraft()
    assert(inserted)
    assert(primaryInsertion.insertedValues.last == "quick entry live draft")
    assert(primaryPath.quickEntryInsertCount == 1)
    assert(primaryPath.quickEntryLastCommittedText == "quick entry live draft")
    assert(primaryPath.quickEntryPanelState == .hidden)

    primaryPath.setQuickEntryPanelEnabled(false)
    assert(primaryPath.quickEntryPanelEnabled == false)
    assert(primaryStore.config.quickEntryPanelEnabled == false)
    if case .configUpdate(let update)? = primaryPath.recentCommands.last {
        assert(update.patch.quickEntryPanelEnabled == false)
    } else {
        assertionFailure("Expected config.update command for quickEntryPanelEnabled")
    }

    primaryPath.openQuickEntryPanel()
    assert(primaryPath.quickEntryPanelState == .error)

    let failurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(quickEntryPanelEnabled: true))
    )

    failurePath.openQuickEntryPanel()
    failurePath.setQuickEntryDraftText("preserve this draft")
    let insertFailure = failurePath.insertQuickEntryDraft()
    assert(insertFailure == false)
    assert(failurePath.quickEntryPanelState == .error)
    assert(failurePath.quickEntryDraftText == "preserve this draft")
    if case .error(let event)? = failurePath.recentEvents.last {
        assert(event.code == FlowErrorCode.insertionFailed.rawValue)
    } else {
        assertionFailure("Expected insertion_failed error after quick entry insert failure")
    }
}

private let _quickEntryPanelUnitChecksExecuted: Void = {
    runQuickEntryPanelUnitChecks()
}()

