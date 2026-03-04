import FlowCore

func runSpokenSnippetRuntimeUnitChecks() {
    let expandedReferral = "Hey, use my referral link to get 1 month off Wispr Flow! https://wisprflow.ai/r?HITESH236"
    let snippet = SpokenSnippet(
        triggerPhrase: "my flow referral",
        expandedText: expandedReferral,
        isEnabled: true,
        createdAtMs: 10,
        updatedAtMs: 10
    )

    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: primaryInsertion,
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: AppConfig(
                fallbackInsertionEnabled: true,
                spokenSnippetsEnabled: true
            )
        ),
        spokenSnippetStore: InMemorySpokenSnippetStore(snippets: [snippet])
    )

    primaryPath.handleFinalTranscript("my flow referral")
    assert(primaryPath.lastTranscript == expandedReferral)
    assert(primaryInsertion.insertedValues.last == expandedReferral)
    assert(primaryPath.spokenSnippetExpansionCount == 1)
    assert(primaryPath.spokenSnippetLastMatchedTriggers == ["my flow referral"])
    assert(primaryPath.spokenSnippetStatusMessage == "Expanded 1 spoken snippet.")

    primaryPath.setSpokenSnippetsEnabled(false)
    primaryPath.handleFinalTranscript("my flow referral")
    assert(primaryPath.lastTranscript == "my flow referral")
    assert(primaryInsertion.insertedValues.last == "my flow referral")
    assert(primaryPath.spokenSnippetStatusMessage == "Spoken Snippets are disabled.")

    let disabledSnippetPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: AppConfig(spokenSnippetsEnabled: true)),
        spokenSnippetStore: InMemorySpokenSnippetStore(
            snippets: [
                SpokenSnippet(
                    triggerPhrase: "my flow referral",
                    expandedText: expandedReferral,
                    isEnabled: false,
                    createdAtMs: 20,
                    updatedAtMs: 20
                )
            ]
        )
    )

    disabledSnippetPath.handleFinalTranscript("my flow referral")
    assert(disabledSnippetPath.lastTranscript == "my flow referral")
    assert(disabledSnippetPath.spokenSnippetExpansionCount == 0)
    assert(disabledSnippetPath.spokenSnippetStatusMessage == "Enable at least one spoken snippet.")

    let fallbackService = StubFallbackInsertionService()
    let fallbackPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(shouldFail: true),
        fallbackInsertionService: fallbackService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(
            config: AppConfig(
                fallbackInsertionEnabled: true,
                spokenSnippetsEnabled: true
            )
        ),
        spokenSnippetStore: InMemorySpokenSnippetStore(snippets: [snippet])
    )

    fallbackPath.handleFinalTranscript("please send my flow referral")
    assert(fallbackPath.insertionState == InsertionExecutionState.failed)
    assert(fallbackPath.fallbackInsertionState == FallbackInsertionState.available)
    assert(fallbackPath.fallbackBufferText == "please send \(expandedReferral)")

    let copied = fallbackPath.performFallbackCopy()
    assert(copied)
    assert(fallbackService.copiedValues.last == "please send \(expandedReferral)")
}

private let _spokenSnippetRuntimeUnitChecksExecuted: Void = {
    runSpokenSnippetRuntimeUnitChecks()
}()
