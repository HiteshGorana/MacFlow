import FlowCore
import Foundation

private final class FlakySnippetCopyService: FallbackInsertionService {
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

func runMenuBarRecentSnippetsUnitChecks() {
    let snippetSpeech = StubSpeechService()
    let snippetFallback = StubFallbackInsertionService()
    let snippetPath = AppContainer(
        speechService: snippetSpeech,
        insertionService: StubInsertionService(),
        fallbackInsertionService: snippetFallback,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(finalTranscriptCommitEnabled: true))
    )

    snippetPath.handleFinalTranscript("snippet one", shouldInsert: false)
    snippetPath.handleFinalTranscript("snippet two", shouldInsert: false)
    snippetPath.handleFinalTranscript("snippet three", shouldInsert: false)

    assert(snippetPath.recentTranscriptSnippets.count == 3)
    assert(snippetPath.recentTranscriptSnippets.first?.text == "snippet three")

    if let latestSnippet = snippetPath.recentTranscriptSnippets.first {
        let copied = snippetPath.copyRecentSnippetToClipboard(snippetId: latestSnippet.id)
        assert(copied)
        assert(snippetPath.recentSnippetActionState == .success)
        assert(snippetPath.recentSnippetCopyCount == 1)
        assert(snippetPath.lastCopiedSnippetId == latestSnippet.id)
        assert(snippetFallback.copiedValues.last == "snippet three")
    } else {
        assertionFailure("Expected recent snippet for copy action")
    }

    let missingCopyResult = snippetPath.copyRecentSnippetToClipboard(snippetId: UUID())
    assert(missingCopyResult == false)
    assert(snippetPath.recentSnippetActionState == .failed)

    let flakyService = FlakySnippetCopyService(remainingFailures: 1)
    let flakyPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        fallbackInsertionService: flakyService,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    flakyPath.handleFinalTranscript("retry snippet copy", shouldInsert: false)
    guard let retrySnippet = flakyPath.recentTranscriptSnippets.first else {
        assertionFailure("Expected snippet for flaky copy test")
        return
    }

    let firstAttempt = flakyPath.copyRecentSnippetToClipboard(snippetId: retrySnippet.id)
    assert(firstAttempt == false)
    assert(flakyPath.recentSnippetActionState == .failed)
    assert(flakyPath.currentErrorEvent?.code == FlowErrorCode.snippetReuseFailed.rawValue)
    assert(flakyPath.lastTranscript == "retry snippet copy")

    let recovered = flakyPath.retryLastRecoverableError()
    assert(recovered)
    assert(flakyPath.recentSnippetActionState == .success)
    assert(flakyPath.currentErrorEvent == nil)
    assert(flakyPath.lastTranscript == "retry snippet copy")
    assert(flakyService.copiedValues == ["retry snippet copy"])
}

private let _menuBarRecentSnippetsUnitChecksExecuted: Void = {
    runMenuBarRecentSnippetsUnitChecks()
}()
