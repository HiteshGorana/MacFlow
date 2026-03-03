import FlowCore

private final class FlakyInsertionService: InsertionService {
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

func runAccessibilityFirstInsertionUnitChecks() {
    let primarySpeech = StubSpeechService()
    let primaryInsertion = StubInsertionService()
    let primaryPath = AppContainer(
        speechService: primarySpeech,
        insertionService: primaryInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    )

    primaryPath.startDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    primarySpeech.simulatePartialTranscript(text: "accessibility insert works", stability: 0.92)
    primaryPath.stopDictation(reason: .userRelease)

    assert(primaryPath.lastTranscript == "accessibility insert works")
    assert(primaryPath.insertionState == .success)
    assert(primaryPath.lastInsertionMethod == .accessibility)
    assert(primaryPath.lastInsertionTargetAppBundleId == "com.apple.TextEdit")
    assert(primaryPath.lastInsertedText == "accessibility insert works")
    assert(primaryPath.insertionAttemptCount == 1)
    assert(primaryInsertion.insertedValues == ["accessibility insert works"])

    if case .insertionResult(let event)? = primaryPath.recentEvents.last {
        assert(event.success)
        assert(event.method == .accessibility)
        assert(event.targetAppBundleId == "com.apple.TextEdit")
    } else {
        assertionFailure("Expected insertion.result event for accessibility success")
    }

    let disabledStore = InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    let disabledSpeech = StubSpeechService()
    let disabledPath = AppContainer(
        speechService: disabledSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: disabledStore
    )

    disabledPath.setAccessibilityInsertionEnabled(false)
    assert(disabledStore.config.accessibilityInsertionEnabled == false)
    if case .configUpdate(let command)? = disabledPath.recentCommands.last {
        assert(command.patch.accessibilityInsertionEnabled == false)
    } else {
        assertionFailure("Expected config.update command for accessibility insertion preference")
    }

    disabledPath.startDictation(triggerSource: .ui, targetAppBundleId: "com.apple.Notes")
    disabledSpeech.simulatePartialTranscript(text: "transcript preserved even when disabled", stability: 0.81)
    disabledPath.stopDictation(reason: .userRelease)

    assert(disabledPath.lastTranscript == "transcript preserved even when disabled")
    assert(disabledPath.insertionState == .failed)
    assert(disabledPath.insertionAttemptCount == 1)
    assert(disabledPath.lastInsertionTargetAppBundleId == "com.apple.Notes")
    if case .error(let errorEvent)? = disabledPath.recentEvents.last {
        assert(errorEvent.code == FlowErrorCode.insertionFailed.rawValue)
    } else {
        assertionFailure("Expected insertion_failed error when accessibility insertion is disabled")
    }

    let flakySpeech = StubSpeechService()
    let flakyInsertion = FlakyInsertionService(failuresBeforeSuccess: 1)
    let retryPath = AppContainer(
        speechService: flakySpeech,
        insertionService: flakyInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    )

    retryPath.startDictation(triggerSource: .hotkey, targetAppBundleId: "com.apple.TextEdit")
    flakySpeech.simulatePartialTranscript(text: "retry this text", stability: 0.74)
    retryPath.stopDictation(reason: .userRelease)

    assert(retryPath.lastTranscript == "retry this text")
    assert(retryPath.insertionState == .failed)
    assert(retryPath.insertionAttemptCount == 1)

    let retried = retryPath.retryAccessibilityInsertion()
    assert(retried)
    assert(retryPath.insertionState == .success)
    assert(retryPath.insertionAttemptCount == 2)
    assert(flakyInsertion.insertedValues == ["retry this text"])
    assert(retryPath.currentErrorEvent == nil)

    let cancelSpeech = StubSpeechService()
    let cancelInsertion = StubInsertionService()
    let cancelPath = AppContainer(
        speechService: cancelSpeech,
        insertionService: cancelInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore(config: .init(accessibilityInsertionEnabled: true))
    )

    cancelPath.startDictation()
    cancelSpeech.simulatePartialTranscript(text: "cancel should not insert", stability: 0.68)
    cancelPath.stopDictation(reason: .userCancel)

    assert(cancelPath.lastTranscript == "cancel should not insert")
    assert(cancelPath.insertionState == .idle)
    assert(cancelPath.insertionAttemptCount == 0)
    assert(cancelInsertion.insertedValues.isEmpty)
}

private let _accessibilityFirstInsertionUnitChecksExecuted: Void = {
    runAccessibilityFirstInsertionUnitChecks()
}()
