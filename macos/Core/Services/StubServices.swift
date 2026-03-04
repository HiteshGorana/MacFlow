import Foundation

public enum FlowBootstrapError: Error, Equatable {
    case alreadyListening
    case notListening
    case insertionUnavailable
    case fallbackInsertionUnavailable
    case clipboardUnavailable
    case startUnavailable
}

extension FlowBootstrapError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .alreadyListening:
            return "Dictation session is already active."
        case .notListening:
            return "No active dictation session."
        case .insertionUnavailable:
            return "Insertion is currently unavailable."
        case .fallbackInsertionUnavailable:
            return "Fallback insertion is currently unavailable."
        case .clipboardUnavailable:
            return "Clipboard fallback is currently unavailable."
        case .startUnavailable:
            return "Speech service is unavailable."
        }
    }
}

public final class StubSpeechService:
    SpeechService,
    OnDeviceRecognitionConfigurableSpeechService,
    LanguageConfigurableSpeechService,
    RawAudioStoragePolicyReportingSpeechService,
    PartialTranscriptionStreamingService,
    ConfidenceMetadataStreamingService,
    AudioLevelStreamingSpeechService
{
    private var isActive = false
    private let startShouldFail: Bool
    public let supportsOnDeviceRecognition: Bool
    public private(set) var prefersOnDeviceRecognition: Bool
    public private(set) var startCount = 0
    public private(set) var stopCount = 0
    public private(set) var preferenceUpdateCount = 0
    public private(set) var languageCode: String
    public private(set) var languageUpdateCount = 0
    public let storesRawAudioByDefault: Bool
    public var partialTranscriptHandler: ((String, Double) -> Void)?
    public var transcriptConfidenceHandler: ((String, Double, [TranscriptConfidenceSpan]) -> Void)?
    public var inputAudioLevelHandler: ((Double) -> Void)?

    public init(
        startShouldFail: Bool = false,
        supportsOnDeviceRecognition: Bool = true,
        prefersOnDeviceRecognition: Bool = true,
        languageCode: String = "en-US",
        storesRawAudioByDefault: Bool = false
    ) {
        self.startShouldFail = startShouldFail
        self.supportsOnDeviceRecognition = supportsOnDeviceRecognition
        self.prefersOnDeviceRecognition = prefersOnDeviceRecognition
        self.languageCode = languageCode
        self.storesRawAudioByDefault = storesRawAudioByDefault
    }

    public func startDictation() throws {
        guard !isActive else { throw FlowBootstrapError.alreadyListening }
        guard !startShouldFail else { throw FlowBootstrapError.startUnavailable }
        isActive = true
        startCount += 1
    }

    public func stopDictation() {
        guard isActive else { return }
        isActive = false
        stopCount += 1
    }

    public func setPrefersOnDeviceRecognition(_ isPreferred: Bool) {
        prefersOnDeviceRecognition = isPreferred
        preferenceUpdateCount += 1
    }

    public func setLanguageCode(_ languageCode: String) {
        self.languageCode = languageCode
        languageUpdateCount += 1
    }

    public func simulatePartialTranscript(
        text: String,
        stability: Double,
        confidenceSpans: [TranscriptConfidenceSpan] = []
    ) {
        guard isActive else { return }
        if let confidenceHandler = transcriptConfidenceHandler {
            confidenceHandler(text, stability, confidenceSpans)
        } else {
            partialTranscriptHandler?(text, stability)
        }
    }

    public func simulateInputAudioLevel(_ level: Double) {
        guard isActive else { return }
        inputAudioLevelHandler?(level)
    }
}

public final class StubInsertionService: InsertionService, UndoableInsertionService, TextExpansionInsertionService {
    public private(set) var insertedValues: [String] = []
    public private(set) var undoneValues: [String] = []
    public private(set) var undoCallCount = 0
    public private(set) var replacementCallCount = 0
    private let shouldFail: Bool
    private var undoFailuresRemaining: Int

    public init(shouldFail: Bool = false, undoFailuresBeforeSuccess: Int = 0) {
        self.shouldFail = shouldFail
        self.undoFailuresRemaining = max(0, undoFailuresBeforeSuccess)
    }

    public func insert(text: String) throws {
        guard !shouldFail else { throw FlowBootstrapError.insertionUnavailable }
        insertedValues.append(text)
    }

    public func undoLastInsertion(targetAppBundleId: String?) throws {
        undoCallCount += 1
        if undoFailuresRemaining > 0 {
            undoFailuresRemaining -= 1
            throw FlowBootstrapError.insertionUnavailable
        }
        guard let last = insertedValues.popLast() else {
            throw FlowBootstrapError.notListening
        }
        undoneValues.append(last)
    }

    public func replaceRecentlyTypedText(
        triggerLength: Int,
        boundaryText: String?,
        replacementText: String,
        targetAppBundleId: String?,
        allowFallback: Bool
    ) throws {
        replacementCallCount += 1
        if shouldFail {
            if allowFallback {
                insertedValues.append(replacementText + (boundaryText ?? ""))
                return
            }
            throw FlowBootstrapError.insertionUnavailable
        }
        insertedValues.append(replacementText + (boundaryText ?? ""))
    }
}

public final class StubFallbackInsertionService: FallbackInsertionService {
    public private(set) var fallbackInsertedValues: [String] = []
    public private(set) var copiedValues: [String] = []
    private let fallbackInsertShouldFail: Bool
    private let copyShouldFail: Bool

    public init(fallbackInsertShouldFail: Bool = false, copyShouldFail: Bool = false) {
        self.fallbackInsertShouldFail = fallbackInsertShouldFail
        self.copyShouldFail = copyShouldFail
    }

    public func insertUsingFallback(text: String, targetAppBundleId: String?) throws {
        guard !fallbackInsertShouldFail else { throw FlowBootstrapError.fallbackInsertionUnavailable }
        fallbackInsertedValues.append(text)
    }

    public func copyToClipboard(text: String) throws {
        guard !copyShouldFail else { throw FlowBootstrapError.clipboardUnavailable }
        copiedValues.append(text)
    }
}

public final class StubPermissionService: PermissionService {
    private var statuses: [PermissionKind: PermissionAuthorizationStatus]
    private let requestResponses: [PermissionKind: PermissionAuthorizationStatus]
    private let openSettingsShouldSucceed: Bool
    public private(set) var requestedKinds: [PermissionKind] = []
    public private(set) var openedSettingsKinds: [PermissionKind] = []

    public init(missing: [PermissionKind] = []) {
        var statuses = Dictionary(
            uniqueKeysWithValues: PermissionKind.allCases.map { ($0, PermissionAuthorizationStatus.authorized) }
        )
        for kind in missing {
            statuses[kind] = .denied
        }
        self.statuses = statuses
        self.requestResponses = [:]
        self.openSettingsShouldSucceed = true
    }

    public init(
        statuses: [PermissionKind: PermissionAuthorizationStatus],
        requestResponses: [PermissionKind: PermissionAuthorizationStatus] = [:],
        openSettingsShouldSucceed: Bool = true
    ) {
        var resolvedStatuses = Dictionary(
            uniqueKeysWithValues: PermissionKind.allCases.map { ($0, PermissionAuthorizationStatus.notDetermined) }
        )
        for (kind, status) in statuses {
            resolvedStatuses[kind] = status
        }
        self.statuses = resolvedStatuses
        self.requestResponses = requestResponses
        self.openSettingsShouldSucceed = openSettingsShouldSucceed
    }

    public func status(for kind: PermissionKind) -> PermissionAuthorizationStatus {
        statuses[kind] ?? .notDetermined
    }

    @discardableResult
    public func requestPermission(_ kind: PermissionKind) -> PermissionAuthorizationStatus {
        requestedKinds.append(kind)
        let next = requestResponses[kind] ?? .authorized
        statuses[kind] = next
        return next
    }

    public func missingPermissions() -> [PermissionKind] {
        PermissionKind.allCases.filter { status(for: $0) != .authorized }
    }

    public func openSystemSettings(for kind: PermissionKind) -> Bool {
        openedSettingsKinds.append(kind)
        return openSettingsShouldSucceed
    }

    public func setStatus(_ status: PermissionAuthorizationStatus, for kind: PermissionKind) {
        statuses[kind] = status
    }
}

public final class LocalDiagnosticsService: DiagnosticsService, DiagnosticsRuntimeConfigurableService {
    public private(set) var events: [DiagnosticsEvent] = []
    public private(set) var records: [DiagnosticsRecord] = []
    public private(set) var isLoggingEnabled: Bool

    private let fileURL: URL
    private let exportDirectoryURL: URL
    private let retentionDays: Int
    private let fileManager: FileManager
    private let dateProvider: () -> Date
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()
    private let maxInMemoryRecords = 2_000

    public init(
        fileURL: URL = LocalDiagnosticsService.defaultLogFileURL(),
        exportDirectoryURL: URL = LocalDiagnosticsService.defaultExportDirectoryURL(),
        retentionDays: Int = 7,
        loggingEnabled: Bool = true,
        bootstrapRecords: Bool = true,
        fileManager: FileManager = .default,
        dateProvider: @escaping () -> Date = Date.init
    ) {
        self.fileURL = fileURL
        self.exportDirectoryURL = exportDirectoryURL
        self.retentionDays = max(1, retentionDays)
        self.isLoggingEnabled = loggingEnabled
        self.fileManager = fileManager
        self.dateProvider = dateProvider
        let shouldBootstrap = loggingEnabled && bootstrapRecords
        self.records = shouldBootstrap ? Self.loadRecords(from: fileURL, fileManager: fileManager, decoder: decoder) : []
        self.events = records.map(Self.event(from:))

        do {
            try ensureParentDirectories()
            if shouldBootstrap {
                _ = try pruneExpiredRecords()
            }
        } catch {
            // Best-effort bootstrap; diagnostics must never block app startup.
        }
    }

    public func log(_ event: DiagnosticsEvent) {
        guard isLoggingEnabled else { return }
        events.append(event)
        let record = Self.record(from: event, timestampMs: nowTimestampMs())
        records.append(record)
        if records.count > maxInMemoryRecords {
            records.removeFirst(records.count - maxInMemoryRecords)
        }

        do {
            try ensureParentDirectories()
            try append(record: record)
        } catch {
            // Best-effort write; caller flow should not fail because diagnostics IO failed.
        }
    }

    public func setLoggingEnabled(_ isEnabled: Bool) {
        guard isLoggingEnabled != isEnabled else { return }
        isLoggingEnabled = isEnabled

        guard isEnabled else {
            events.removeAll(keepingCapacity: false)
            records.removeAll(keepingCapacity: false)
            return
        }

        records = Self.loadRecords(from: fileURL, fileManager: fileManager, decoder: decoder)
        events = records.map(Self.event(from:))
        do {
            _ = try pruneExpiredRecords()
        } catch {
            // Best-effort reload; diagnostics must never block caller flow.
        }
    }

    public func recentRecords(limit: Int) -> [DiagnosticsRecord] {
        guard limit > 0 else { return [] }
        if records.count <= limit {
            return records
        }
        return Array(records.suffix(limit))
    }

    public func logFileURL() -> URL? {
        fileURL
    }

    @discardableResult
    public func exportRecords() throws -> URL {
        try ensureParentDirectories()
        let fileName = "flow-diagnostics-\(timestampFileComponent()).log"
        let destinationURL = exportDirectoryURL.appendingPathComponent(fileName)

        let payload = serializedRecords(records)
        try payload.write(to: destinationURL, options: .atomic)
        return destinationURL
    }

    public func clearRecords() throws {
        events.removeAll()
        records.removeAll()
        if fileManager.fileExists(atPath: fileURL.path) {
            try fileManager.removeItem(at: fileURL)
        }
    }

    @discardableResult
    public func pruneExpiredRecords() throws -> Int {
        let cutoffMs = expirationCutoffTimestampMs()
        let beforeCount = records.count
        records.removeAll { $0.timestampMs < cutoffMs }
        let removedCount = beforeCount - records.count

        if removedCount > 0 || !fileManager.fileExists(atPath: fileURL.path) {
            let payload = serializedRecords(records)
            try payload.write(to: fileURL, options: .atomic)
        }

        events = records.map(Self.event(from:))
        return removedCount
    }

    public static func defaultLogFileURL() -> URL {
        let appSupport = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return appSupport
            .appendingPathComponent("Flow")
            .appendingPathComponent("diagnostics")
            .appendingPathComponent("events.log")
    }

    public static func defaultExportDirectoryURL() -> URL {
        defaultLogFileURL().deletingLastPathComponent().appendingPathComponent("exports")
    }

    private func ensureParentDirectories() throws {
        let logDirectory = fileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: logDirectory, withIntermediateDirectories: true)
        try fileManager.createDirectory(at: exportDirectoryURL, withIntermediateDirectories: true)
    }

    private func append(record: DiagnosticsRecord) throws {
        let line = try serializedLine(record)
        if !fileManager.fileExists(atPath: fileURL.path) {
            try line.write(to: fileURL, options: .atomic)
            return
        }

        let handle = try FileHandle(forWritingTo: fileURL)
        defer {
            try? handle.close()
        }
        try handle.seekToEnd()
        try handle.write(contentsOf: line)
    }

    private func serializedLine(_ record: DiagnosticsRecord) throws -> Data {
        var data = try encoder.encode(record)
        data.append(0x0A)
        return data
    }

    private func serializedRecords(_ records: [DiagnosticsRecord]) -> Data {
        let chunks: [Data] = records.compactMap { record in
            try? serializedLine(record)
        }
        return chunks.reduce(into: Data()) { partialResult, chunk in
            partialResult.append(chunk)
        }
    }

    private func nowTimestampMs() -> Int64 {
        Int64(dateProvider().timeIntervalSince1970 * 1000)
    }

    private func expirationCutoffTimestampMs() -> Int64 {
        let retentionSeconds = TimeInterval(retentionDays) * 24 * 60 * 60
        let cutoff = dateProvider().addingTimeInterval(-retentionSeconds)
        return Int64(cutoff.timeIntervalSince1970 * 1000)
    }

    private func timestampFileComponent() -> String {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        let formatted = formatter.string(from: dateProvider())
        return formatted.replacingOccurrences(of: ":", with: "-")
    }

    private static func record(from event: DiagnosticsEvent, timestampMs: Int64) -> DiagnosticsRecord {
        switch event {
        case .info(let message):
            return DiagnosticsRecord(timestampMs: timestampMs, level: .info, message: message)
        case .error(let message):
            return DiagnosticsRecord(timestampMs: timestampMs, level: .error, message: message)
        }
    }

    private static func event(from record: DiagnosticsRecord) -> DiagnosticsEvent {
        switch record.level {
        case .info:
            return .info(record.message)
        case .error:
            return .error(record.message)
        }
    }

    private static func loadRecords(
        from fileURL: URL,
        fileManager: FileManager,
        decoder: JSONDecoder
    ) -> [DiagnosticsRecord] {
        guard fileManager.fileExists(atPath: fileURL.path) else { return [] }
        guard let data = try? Data(contentsOf: fileURL) else { return [] }
        guard let text = String(data: data, encoding: .utf8) else { return [] }

        return text.split(whereSeparator: \.isNewline).compactMap { line in
            guard let lineData = String(line).data(using: .utf8) else { return nil }
            return try? decoder.decode(DiagnosticsRecord.self, from: lineData)
        }
    }
}

public final class InMemoryConfigStore: ConfigStore {
    public var config: AppConfig

    public init(config: AppConfig = .init()) {
        self.config = config
    }

    public func save() throws {
        // In-memory bootstrap store intentionally performs no IO.
    }
}

public final class StubTextInputMonitorService: TextInputMonitorService {
    public var textInputEventHandler: ((TextInputEvent) -> Void)?
    public private(set) var isMonitoring = false
    public private(set) var startCount = 0
    public private(set) var stopCount = 0

    private let startShouldFail: Bool
    private let timestampProvider: () -> Int64

    public init(
        startShouldFail: Bool = false,
        timestampProvider: @escaping () -> Int64 = {
            Int64(Date().timeIntervalSince1970 * 1000)
        }
    ) {
        self.startShouldFail = startShouldFail
        self.timestampProvider = timestampProvider
    }

    public func startMonitoring() throws {
        guard !isMonitoring else { return }
        guard !startShouldFail else { throw FlowBootstrapError.startUnavailable }
        isMonitoring = true
        startCount += 1
    }

    public func stopMonitoring() {
        guard isMonitoring else { return }
        isMonitoring = false
        stopCount += 1
    }

    public func emit(
        characters: String,
        keyCode: UInt16,
        targetAppBundleId: String? = nil,
        timestampMs: Int64? = nil
    ) {
        guard isMonitoring else { return }
        let payload = TextInputEvent(
            characters: characters,
            keyCode: keyCode,
            targetAppBundleId: targetAppBundleId,
            timestampMs: timestampMs ?? timestampProvider()
        )
        textInputEventHandler?(payload)
    }
}

public final class StubPerformanceSamplingService: PerformanceSamplingService {
    private var queuedSamples: [RuntimeResourceSample]
    private var fallbackSample: RuntimeResourceSample

    public init(
        samples: [RuntimeResourceSample] = [],
        fallbackSample: RuntimeResourceSample = RuntimeResourceSample(
            timestampMs: 0,
            cpuPercent: 0,
            memoryMB: 120
        )
    ) {
        self.queuedSamples = samples
        self.fallbackSample = fallbackSample
    }

    public func captureSample(timestampMs: Int64) -> RuntimeResourceSample {
        if !queuedSamples.isEmpty {
            var sample = queuedSamples.removeFirst()
            sample.timestampMs = timestampMs
            fallbackSample = sample
            return sample
        }

        var sample = fallbackSample
        sample.timestampMs = timestampMs
        return sample
    }
}
