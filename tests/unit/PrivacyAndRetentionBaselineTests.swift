import FlowCore
import Foundation

private enum PrivacyRetentionTestError: Error {
    case pruneFailed
}

private final class NonCompliantSpeechService: SpeechService, RawAudioStoragePolicyReportingSpeechService {
    let storesRawAudioByDefault = true

    func startDictation() throws {}
    func stopDictation() {}
}

private final class FailingPruneDiagnosticsService: DiagnosticsService {
    private(set) var events: [DiagnosticsEvent] = []

    func log(_ event: DiagnosticsEvent) {
        events.append(event)
    }

    func recentRecords(limit: Int) -> [DiagnosticsRecord] {
        []
    }

    func logFileURL() -> URL? {
        nil
    }

    @discardableResult
    func exportRecords() throws -> URL {
        URL(fileURLWithPath: "/tmp/flow-diagnostics-export.log")
    }

    func clearRecords() throws {}

    @discardableResult
    func pruneExpiredRecords() throws -> Int {
        throw PrivacyRetentionTestError.pruneFailed
    }
}

func runPrivacyAndRetentionBaselineUnitChecks() {
    var nowMs: Int64 = 10_000
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-privacy-retention-unit-\(UUID().uuidString)", isDirectory: true)
    let logURL = tempRoot.appendingPathComponent("events.log")
    let exportURL = tempRoot.appendingPathComponent("exports", isDirectory: true)
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let compliantPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(fileURL: logURL, exportDirectoryURL: exportURL),
        configStore: InMemoryConfigStore(),
        timestampProvider: { nowMs }
    )

    compliantPath.handleFinalTranscript("privacy baseline snippet", shouldInsert: false)
    assert(compliantPath.recentTranscriptSnippets.count == 1)
    assert(compliantPath.lastTranscript == "privacy baseline snippet")

    nowMs += 86_400_001
    compliantPath.runPrivacyRetentionMaintenance()
    assert(compliantPath.privacyRetentionState == .success)
    assert(compliantPath.lastSnippetPruneCount == 1)
    assert(compliantPath.recentTranscriptSnippets.isEmpty)
    assert(compliantPath.rawAudioStorageStatus == .compliant)
    assert(compliantPath.lastTranscript == "privacy baseline snippet")

    compliantPath.handleFinalTranscript("manual clear snippet", shouldInsert: false)
    assert(compliantPath.recentTranscriptSnippets.count == 1)
    compliantPath.clearRecentTranscriptSnippets()
    assert(compliantPath.privacyRetentionState == .success)
    assert(compliantPath.recentTranscriptSnippets.isEmpty)
    assert(compliantPath.lastTranscript == "manual clear snippet")

    let failingPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: FailingPruneDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )
    failingPath.handleFinalTranscript("preserve on retention failure", shouldInsert: false)
    failingPath.runPrivacyRetentionMaintenance()
    assert(failingPath.privacyRetentionState == .failed)
    assert(failingPath.currentErrorEvent?.code == FlowErrorCode.privacyRetentionCheckFailed.rawValue)
    assert(failingPath.lastTranscript == "preserve on retention failure")

    let nonCompliantPath = AppContainer(
        speechService: NonCompliantSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(fileURL: logURL, exportDirectoryURL: exportURL),
        configStore: InMemoryConfigStore()
    )
    nonCompliantPath.runPrivacyRetentionMaintenance()
    assert(nonCompliantPath.rawAudioStorageStatus == .nonCompliant)
    assert(nonCompliantPath.privacyRetentionState == .failed)
    assert(nonCompliantPath.currentErrorEvent?.code == FlowErrorCode.privacyRetentionCheckFailed.rawValue)
}

private let _privacyAndRetentionBaselineUnitChecksExecuted: Void = {
    runPrivacyAndRetentionBaselineUnitChecks()
}()
