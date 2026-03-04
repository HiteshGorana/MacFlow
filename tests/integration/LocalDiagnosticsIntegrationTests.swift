import FlowCore
import FlowFeatures
import Foundation

private enum FlakyDiagnosticsError: Error {
    case unavailable
}

private final class FlakyDiagnosticsService: DiagnosticsService {
    private(set) var events: [DiagnosticsEvent] = []
    private var records: [DiagnosticsRecord] = []
    private let logURL: URL
    private var remainingRefreshFailures: Int

    init(logURL: URL, remainingRefreshFailures: Int) {
        self.logURL = logURL
        self.remainingRefreshFailures = remainingRefreshFailures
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
        logURL
    }

    @discardableResult
    func exportRecords() throws -> URL {
        logURL
    }

    func clearRecords() throws {
        records.removeAll()
    }

    @discardableResult
    func pruneExpiredRecords() throws -> Int {
        if remainingRefreshFailures > 0 {
            remainingRefreshFailures -= 1
            throw FlakyDiagnosticsError.unavailable
        }
        return 0
    }
}

@MainActor
func runLocalDiagnosticsIntegrationChecks() {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-local-diagnostics-integration-\(UUID().uuidString)", isDirectory: true)
    let logURL = tempRoot.appendingPathComponent("events.log")
    let exportDirectoryURL = tempRoot.appendingPathComponent("exports", isDirectory: true)
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let successPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(
            fileURL: logURL,
            exportDirectoryURL: exportDirectoryURL
        ),
        configStore: InMemoryConfigStore(config: .init(developerModeEnabled: true))
    )

    _ = SettingsRootView().environmentObject(successPath)
    _ = StatusMenuView().environmentObject(successPath)

    successPath.beginHoldToTalk(triggerSource: .ui)
    successPath.handlePartialTranscript("integration diagnostics partial", stability: 0.82)
    successPath.endHoldToTalk(reason: .userCancel)
    successPath.handleFinalTranscript("integration diagnostics transcript", shouldInsert: false)

    successPath.refreshDiagnosticsSnapshot()
    assert(successPath.diagnosticsOperationState == .success)
    assert(successPath.diagnosticsLogFilePath == logURL.path)
    assert(!successPath.diagnosticsRecords.isEmpty)

    successPath.exportDiagnostics()
    assert(successPath.diagnosticsOperationState == .success)
    assert(successPath.diagnosticsLastExportPath != nil)
    if let exportPath = successPath.diagnosticsLastExportPath {
        assert(FileManager.default.fileExists(atPath: exportPath))
    }

    successPath.clearDiagnostics()
    assert(successPath.diagnosticsOperationState == .success)
    assert(successPath.diagnosticsRecords.isEmpty)
    assert(successPath.lastTranscript == "integration diagnostics transcript")

    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: FlakyDiagnosticsService(logURL: logURL, remainingRefreshFailures: 1),
        configStore: InMemoryConfigStore()
    )

    _ = SettingsRootView().environmentObject(recoveryPath)
    recoveryPath.handleFinalTranscript("keep transcript during diagnostics recovery", shouldInsert: false)
    recoveryPath.refreshDiagnosticsSnapshot()
    assert(recoveryPath.diagnosticsOperationState == .failed)
    assert(recoveryPath.currentErrorEvent?.code == FlowErrorCode.diagnosticsOperationFailed.rawValue)

    let recovered = recoveryPath.retryLastRecoverableError()
    assert(recovered)
    assert(recoveryPath.diagnosticsOperationState == .success)
    assert(recoveryPath.currentErrorEvent == nil)
    assert(recoveryPath.lastTranscript == "keep transcript during diagnostics recovery")
}

private let _localDiagnosticsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runLocalDiagnosticsIntegrationChecks()
    }
}()
