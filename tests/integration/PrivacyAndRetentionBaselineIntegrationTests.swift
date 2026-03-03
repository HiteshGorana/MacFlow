import FlowCore
import FlowFeatures
import Foundation

private enum FlakyRetentionDiagnosticsError: Error {
    case pruneFailed
}

private final class FlakyRetentionDiagnosticsService: DiagnosticsService {
    private(set) var events: [DiagnosticsEvent] = []
    private var records: [DiagnosticsRecord] = []
    private var remainingPruneFailures: Int

    init(remainingPruneFailures: Int) {
        self.remainingPruneFailures = remainingPruneFailures
    }

    func log(_ event: DiagnosticsEvent) {
        events.append(event)
        let timestampMs = Int64(Date().timeIntervalSince1970 * 1000)
        switch event {
        case .info(let message):
            records.append(DiagnosticsRecord(timestampMs: timestampMs, level: .info, message: message))
        case .error(let message):
            records.append(DiagnosticsRecord(timestampMs: timestampMs, level: .error, message: message))
        }
    }

    func recentRecords(limit: Int) -> [DiagnosticsRecord] {
        if records.count <= limit {
            return records
        }
        return Array(records.suffix(limit))
    }

    func logFileURL() -> URL? {
        URL(fileURLWithPath: "/tmp/flow-flaky-retention-diagnostics.log")
    }

    @discardableResult
    func exportRecords() throws -> URL {
        URL(fileURLWithPath: "/tmp/flow-flaky-retention-export.log")
    }

    func clearRecords() throws {
        records.removeAll()
    }

    @discardableResult
    func pruneExpiredRecords() throws -> Int {
        if remainingPruneFailures > 0 {
            remainingPruneFailures -= 1
            throw FlakyRetentionDiagnosticsError.pruneFailed
        }
        return 0
    }
}

@MainActor
func runPrivacyAndRetentionBaselineIntegrationChecks() {
    var nowMs: Int64 = 25_000
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-privacy-retention-integration-\(UUID().uuidString)", isDirectory: true)
    let logURL = tempRoot.appendingPathComponent("events.log")
    let exportURL = tempRoot.appendingPathComponent("exports", isDirectory: true)
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let successPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(fileURL: logURL, exportDirectoryURL: exportURL),
        configStore: InMemoryConfigStore(),
        timestampProvider: { nowMs }
    )

    _ = SettingsRootView().environmentObject(successPath)
    _ = StatusMenuView().environmentObject(successPath)

    successPath.handleFinalTranscript("integration privacy snippet", shouldInsert: false)
    assert(successPath.recentTranscriptSnippets.count == 1)

    nowMs += 86_400_001
    successPath.runPrivacyRetentionMaintenance()
    assert(successPath.privacyRetentionState == .success)
    assert(successPath.lastSnippetPruneCount == 1)
    assert(successPath.recentTranscriptSnippets.isEmpty)
    assert(successPath.rawAudioStorageStatus == .compliant)

    successPath.handleFinalTranscript("snippet to clear", shouldInsert: false)
    assert(successPath.recentTranscriptSnippets.count == 1)
    successPath.clearRecentTranscriptSnippets()
    assert(successPath.recentTranscriptSnippets.isEmpty)
    assert(successPath.lastTranscript == "snippet to clear")

    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: FlakyRetentionDiagnosticsService(remainingPruneFailures: 1),
        configStore: InMemoryConfigStore()
    )
    _ = SettingsRootView().environmentObject(recoveryPath)

    recoveryPath.handleFinalTranscript("keep transcript during retention recovery", shouldInsert: false)
    recoveryPath.runPrivacyRetentionMaintenance()
    assert(recoveryPath.privacyRetentionState == .failed)
    assert(recoveryPath.currentErrorEvent?.code == FlowErrorCode.privacyRetentionCheckFailed.rawValue)
    assert(recoveryPath.lastTranscript == "keep transcript during retention recovery")

    let recovered = recoveryPath.retryLastRecoverableError()
    assert(recovered)
    assert(recoveryPath.privacyRetentionState == .success)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryPath.lastTranscript == "keep transcript during retention recovery")
}

private let _privacyAndRetentionBaselineIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runPrivacyAndRetentionBaselineIntegrationChecks()
    }
}()
