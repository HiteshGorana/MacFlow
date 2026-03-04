import FlowCore
import FlowFeatures

private enum FlakyQuickEntryInsertionError: Error {
    case unavailable
}

private final class FlakyQuickEntryInsertionService: InsertionService, TargetedInsertionService {
    private var remainingFailures: Int
    private(set) var insertedValues: [String] = []

    init(remainingFailures: Int) {
        self.remainingFailures = remainingFailures
    }

    func insert(text: String) throws {
        if remainingFailures > 0 {
            remainingFailures -= 1
            throw FlakyQuickEntryInsertionError.unavailable
        }
        insertedValues.append(text)
    }

    func insert(text: String, targetAppBundleId: String?) throws {
        try insert(text: text)
    }
}

@MainActor
func runQuickEntryPanelIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(quickEntryPanelEnabled: true))
    )

    _ = QuickEntryPanelView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.openQuickEntryPanel()
    primaryPath.startQuickEntryDictation()
    primarySpeech.simulatePartialTranscript(text: "integration quick entry transcript", stability: 0.84)
    primaryPath.stopQuickEntryDictation()

    assert(primaryPath.quickEntryPanelState == .reviewing)
    assert(primaryPath.quickEntryDraftText == "integration quick entry transcript")

    let inserted = primaryPath.insertQuickEntryDraft()
    assert(inserted)
    assert(primaryInsertion.insertedValues.last == "integration quick entry transcript")
    assert(primaryPath.quickEntryInsertCount == 1)
    assert(primaryPath.quickEntryPanelState == .hidden)

    let flakyInsertion = FlakyQuickEntryInsertionService(remainingFailures: 1)
    let recoverySpeech = StubSpeechService()
    let recoveryPath = AppContainer(
        speechService: recoverySpeech,
        insertionService: flakyInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(quickEntryPanelEnabled: true))
    )

    _ = QuickEntryPanelView().environmentObject(recoveryPath)

    recoveryPath.openQuickEntryPanel()
    recoveryPath.startQuickEntryDictation()
    recoverySpeech.simulatePartialTranscript(text: "preserve draft through retry", stability: 0.79)
    recoveryPath.stopQuickEntryDictation()

    let firstInsertAttempt = recoveryPath.insertQuickEntryDraft()
    assert(firstInsertAttempt == false)
    assert(recoveryPath.quickEntryPanelState == .error)
    assert(recoveryPath.quickEntryDraftText == "preserve draft through retry")

    let secondInsertAttempt = recoveryPath.insertQuickEntryDraft()
    assert(secondInsertAttempt)
    assert(flakyInsertion.insertedValues.last == "preserve draft through retry")
    assert(recoveryPath.quickEntryPanelState == .hidden)
    assert(recoveryPath.quickEntryInsertCount == 1)
}

private let _quickEntryPanelIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runQuickEntryPanelIntegrationChecks()
    }
}()

