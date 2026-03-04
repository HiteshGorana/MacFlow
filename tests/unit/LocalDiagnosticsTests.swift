import FlowCore
import Foundation

private enum LocalDiagnosticsTestError: Error {
    case operationFailed
}

private final class FailingDiagnosticsService: DiagnosticsService {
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
        throw LocalDiagnosticsTestError.operationFailed
    }

    func clearRecords() throws {
        throw LocalDiagnosticsTestError.operationFailed
    }

    @discardableResult
    func pruneExpiredRecords() throws -> Int {
        throw LocalDiagnosticsTestError.operationFailed
    }
}

func runLocalDiagnosticsUnitChecks() {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-local-diagnostics-unit-\(UUID().uuidString)", isDirectory: true)
    let logURL = tempRoot.appendingPathComponent("events.log")
    let exportDirectoryURL = tempRoot.appendingPathComponent("exports", isDirectory: true)
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let baseDate = Date(timeIntervalSince1970: 1_700_000_000)
    let fileService = LocalDiagnosticsService(
        fileURL: logURL,
        exportDirectoryURL: exportDirectoryURL,
        retentionDays: 7,
        dateProvider: { baseDate }
    )
    fileService.log(.info("local diagnostics unit info"))
    fileService.log(.error("local diagnostics unit error"))

    let records = fileService.recentRecords(limit: 10)
    assert(records.count == 2)
    assert(records[0].level == .info)
    assert(records[1].level == .error)
    assert(fileService.logFileURL()?.path == logURL.path)
    assert(FileManager.default.fileExists(atPath: logURL.path))

    do {
        let exportURL = try fileService.exportRecords()
        assert(FileManager.default.fileExists(atPath: exportURL.path))
        let exportContent = try String(contentsOf: exportURL, encoding: .utf8)
        assert(exportContent.contains("local diagnostics unit info"))
        assert(exportContent.contains("local diagnostics unit error"))
    } catch {
        assertionFailure("Expected diagnostics export to succeed")
    }

    do {
        try fileService.clearRecords()
    } catch {
        assertionFailure("Expected diagnostics clear to succeed")
    }
    assert(fileService.recentRecords(limit: 10).isEmpty)
    assert(!FileManager.default.fileExists(atPath: logURL.path))

    let oldDate = Date(timeIntervalSince1970: 1_600_000_000)
    let oldWriter = LocalDiagnosticsService(
        fileURL: logURL,
        exportDirectoryURL: exportDirectoryURL,
        retentionDays: 7,
        dateProvider: { oldDate }
    )
    oldWriter.log(.info("stale entry"))
    assert(oldWriter.recentRecords(limit: 5).count == 1)

    let newDate = oldDate.addingTimeInterval(9 * 24 * 60 * 60)
    let prunedService = LocalDiagnosticsService(
        fileURL: logURL,
        exportDirectoryURL: exportDirectoryURL,
        retentionDays: 7,
        dateProvider: { newDate }
    )
    assert(prunedService.recentRecords(limit: 10).isEmpty)

    let container = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(
            fileURL: logURL,
            exportDirectoryURL: exportDirectoryURL
        ),
        configStore: InMemoryConfigStore(config: .init(developerModeEnabled: true))
    )

    container.handleFinalTranscript("diagnostics should not lose transcript", shouldInsert: false)
    assert(container.lastTranscript == "diagnostics should not lose transcript")

    container.refreshDiagnosticsSnapshot()
    assert(container.diagnosticsOperationState == .success)
    assert(container.diagnosticsLogFilePath == logURL.path)

    container.exportDiagnostics()
    assert(container.diagnosticsOperationState == .success)
    assert(container.diagnosticsLastExportPath != nil)
    if let exportedPath = container.diagnosticsLastExportPath {
        assert(FileManager.default.fileExists(atPath: exportedPath))
    }

    container.clearDiagnostics()
    assert(container.diagnosticsOperationState == .success)
    assert(container.diagnosticsRecords.isEmpty)
    assert(container.lastTranscript == "diagnostics should not lose transcript")

    let failingContainer = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: FailingDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )
    failingContainer.handleFinalTranscript("preserve transcript on diagnostics failure", shouldInsert: false)
    failingContainer.refreshDiagnosticsSnapshot()
    assert(failingContainer.diagnosticsOperationState == .failed)
    assert(failingContainer.currentErrorEvent?.code == FlowErrorCode.diagnosticsOperationFailed.rawValue)
    assert(failingContainer.lastTranscript == "preserve transcript on diagnostics failure")
}

private let _localDiagnosticsUnitChecksExecuted: Void = {
    runLocalDiagnosticsUnitChecks()
}()
