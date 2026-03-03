import Foundation

public enum FlowBootstrapError: Error, Equatable {
    case alreadyListening
    case notListening
    case insertionUnavailable
}

public final class StubSpeechService: SpeechService {
    private var isActive = false

    public init() {}

    public func startDictation() throws {
        guard !isActive else { throw FlowBootstrapError.alreadyListening }
        isActive = true
    }

    public func stopDictation() {
        isActive = false
    }
}

public final class StubInsertionService: InsertionService {
    public private(set) var insertedValues: [String] = []
    private let shouldFail: Bool

    public init(shouldFail: Bool = false) {
        self.shouldFail = shouldFail
    }

    public func insert(text: String) throws {
        guard !shouldFail else { throw FlowBootstrapError.insertionUnavailable }
        insertedValues.append(text)
    }
}

public final class StubPermissionService: PermissionService {
    private let missingSet: [PermissionKind]

    public init(missing: [PermissionKind] = []) {
        self.missingSet = missing
    }

    public func missingPermissions() -> [PermissionKind] {
        missingSet
    }
}

public final class LocalDiagnosticsService: DiagnosticsService {
    public private(set) var events: [DiagnosticsEvent] = []

    public init() {}

    public func log(_ event: DiagnosticsEvent) {
        events.append(event)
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
