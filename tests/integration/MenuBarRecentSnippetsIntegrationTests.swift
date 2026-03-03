import FlowCore
import FlowFeatures

private final class FlakyMenuBarSnippetCopyService: FallbackInsertionService {
    private var remainingFailures: Int
    private(set) var copiedValues: [String] = []

    init(remainingFailures: Int) {
        self.remainingFailures = remainingFailures
    }

    func insertUsingFallback(text: String, targetAppBundleId: String?) throws {}

    func copyToClipboard(text: String) throws {
        if remainingFailures > 0 {
            remainingFailures -= 1
            throw FlowBootstrapError.clipboardUnavailable
        }
        copiedValues.append(text)
    }
}

@MainActor
func runMenuBarRecentSnippetsIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryFallback = StubFallbackInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: StubInsertionService(),
        fallbackInsertionService: primaryFallback,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    _ = StatusMenuView().environmentObject(primaryPath)
    _ = DictationPlaceholderView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    primarySpeech.simulatePartialTranscript(text: "menu snippet one", stability: 0.84)
    primaryPath.endHoldToTalk(reason: .userCancel)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    primarySpeech.simulatePartialTranscript(text: "menu snippet two", stability: 0.84)
    primaryPath.endHoldToTalk(reason: .userCancel)

    primaryPath.beginHoldToTalk(triggerSource: .ui)
    primarySpeech.simulatePartialTranscript(text: "menu snippet three", stability: 0.84)
    primaryPath.endHoldToTalk(reason: .userCancel)

    assert(primaryPath.recentTranscriptSnippets.count == 3)
    assert(primaryPath.recentTranscriptSnippets.first?.text == "menu snippet three")

    if let latestSnippet = primaryPath.recentTranscriptSnippets.first {
        let copied = primaryPath.copyRecentSnippetToClipboard(snippetId: latestSnippet.id)
        assert(copied)
        assert(primaryPath.recentSnippetActionState == .success)
        assert(primaryPath.recentSnippetCopyCount == 1)
        assert(primaryFallback.copiedValues.last == "menu snippet three")
    } else {
        assertionFailure("Expected recent snippet in menu integration path")
    }

    let flakyService = FlakyMenuBarSnippetCopyService(remainingFailures: 1)
    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: flakyService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    _ = StatusMenuView().environmentObject(recoveryPath)
    recoveryPath.handleFinalTranscript("menu snippet retry", shouldInsert: false)
    assert(recoveryPath.lastTranscript == "menu snippet retry")

    guard let retrySnippet = recoveryPath.recentTranscriptSnippets.first else {
        assertionFailure("Expected retry snippet in menu recovery integration path")
        return
    }

    let firstAttempt = recoveryPath.copyRecentSnippetToClipboard(snippetId: retrySnippet.id)
    assert(firstAttempt == false)
    assert(recoveryPath.recentSnippetActionState == .failed)
    assert(recoveryPath.currentErrorEvent?.code == FlowErrorCode.snippetReuseFailed.rawValue)
    assert(recoveryPath.lastTranscript == "menu snippet retry")

    let recovered = recoveryPath.retryLastRecoverableError()
    assert(recovered)
    assert(recoveryPath.recentSnippetActionState == .success)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryPath.lastTranscript == "menu snippet retry")
    assert(flakyService.copiedValues == ["menu snippet retry"])
}

private let _menuBarRecentSnippetsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runMenuBarRecentSnippetsIntegrationChecks()
    }
}()
