import FlowCore
import FlowFeatures

private final class IntegrationFlakyInsertionService: InsertionService {
    private let failuresBeforeSuccess: Int
    private(set) var callCount = 0
    private(set) var insertedValues: [String] = []

    init(failuresBeforeSuccess: Int) {
        self.failuresBeforeSuccess = failuresBeforeSuccess
    }

    func insert(text: String) throws {
        callCount += 1
        guard callCount > failuresBeforeSuccess else {
            throw FlowBootstrapError.insertionUnavailable
        }
        insertedValues.append(text)
    }
}

@MainActor
func runAccessibilityFirstInsertionIntegrationChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    )

    _ = DictationPlaceholderView().environmentObject(primaryPath)
    _ = InsertionPlaceholderView().environmentObject(primaryPath)
    _ = StatusMenuView().environmentObject(primaryPath)
    _ = SettingsRootView().environmentObject(primaryPath)

    primaryPath.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    primarySpeech.simulatePartialTranscript(text: "integration accessibility insert", stability: 0.88)
    primaryPath.endHoldToTalk(reason: .userRelease)

    assert(primaryPath.insertionState == .success)
    assert(primaryPath.lastInsertionMethod == .accessibility)
    assert(primaryPath.lastInsertionTargetAppBundleId == "com.apple.TextEdit")
    assert(primaryInsertion.insertedValues.last == "integration accessibility insert")

    let flakySpeech = StubSpeechService()
    let flakyInsertion = IntegrationFlakyInsertionService(failuresBeforeSuccess: 1)
    let recoveryPath = AppContainer(
        speechService: flakySpeech,
        insertionService: flakyInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    )

    _ = InsertionPlaceholderView().environmentObject(recoveryPath)

    recoveryPath.beginHoldToTalk(triggerSource: .ui, targetAppBundleId: "com.apple.Notes")
    flakySpeech.simulatePartialTranscript(text: "integration recovery text", stability: 0.77)
    recoveryPath.endHoldToTalk(reason: .userRelease)

    assert(recoveryPath.lastTranscript == "integration recovery text")
    assert(recoveryPath.insertionState == .failed)
    assert(recoveryPath.currentErrorEvent != nil)

    let recovered = recoveryPath.retryAccessibilityInsertion()
    assert(recovered)
    assert(recoveryPath.insertionState == .success)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(flakyInsertion.insertedValues == ["integration recovery text"])
}

private let _accessibilityFirstInsertionIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runAccessibilityFirstInsertionIntegrationChecks()
    }
}()
