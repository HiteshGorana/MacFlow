import FlowCore
import FlowFeatures

@MainActor
func runSpokenSnippetsIntegrationChecks() {
    let referralText = "Hey, use my referral link to get 1 month off Wispr Flow! https://wisprflow.ai/r?HITESH236"
    let snippetStore = InMemorySpokenSnippetStore(
        snippets: [
            SpokenSnippet(
                triggerPhrase: "my flow referral",
                expandedText: referralText,
                isEnabled: true,
                createdAtMs: 100,
                updatedAtMs: 100
            )
        ]
    )

    let speech = StubSpeechService()
    let insertion = StubInsertionService()
    let container = AppContainer(
        speechService: speech,
        insertionService: insertion,
        fallbackInsertionService: StubFallbackInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: AppConfig(spokenSnippetsEnabled: true)),
        spokenSnippetStore: snippetStore
    )

    _ = SettingsRootView().environmentObject(container)
    _ = TextExpanderSettingsView().environmentObject(container)

    container.beginHoldToTalk(triggerSource: .ui)
    speech.simulatePartialTranscript(text: "please send my flow referral", stability: 0.93)
    container.endHoldToTalk(reason: .userRelease)

    assert(container.isListening == false)
    assert(container.lastTranscript == "please send \(referralText)")
    assert(insertion.insertedValues.last == "please send \(referralText)")
    assert(container.spokenSnippetExpansionCount == 1)

    container.beginHoldToTalk(triggerSource: .hotkey)
    speech.simulatePartialTranscript(text: "no replacement phrase here", stability: 0.88)
    container.endHoldToTalk(reason: .userRelease)

    assert(container.lastTranscript == "no replacement phrase here")
    assert(insertion.insertedValues.last == "no replacement phrase here")

    let duplicateCreateResult = container.createSpokenSnippet(
        triggerPhrase: "  MY   FLOW   REFERRAL  ",
        expandedText: "duplicate"
    )
    assert(duplicateCreateResult == false)
    assert(container.spokenSnippetStatusMessage == "Spoken trigger phrase already exists.")

    let preview = container.previewSpokenSnippetExpansion("my flow referral")
    assert(preview.didExpand)
    assert(preview.text == referralText)
}

private let _spokenSnippetsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runSpokenSnippetsIntegrationChecks()
    }
}()
