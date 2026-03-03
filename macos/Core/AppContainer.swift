import Combine
import Foundation

public final class AppContainer: ObservableObject {
    @Published public private(set) var isListening = false
    @Published public private(set) var lastTranscript = ""
    @Published public private(set) var lastError: String?

    public let speechService: SpeechService
    public let insertionService: InsertionService
    public let permissionService: PermissionService
    public let diagnosticsService: DiagnosticsService
    public let configStore: ConfigStore

    public init(
        speechService: SpeechService = StubSpeechService(),
        insertionService: InsertionService = StubInsertionService(),
        permissionService: PermissionService = StubPermissionService(),
        diagnosticsService: DiagnosticsService = LocalDiagnosticsService(),
        configStore: ConfigStore = InMemoryConfigStore()
    ) {
        self.speechService = speechService
        self.insertionService = insertionService
        self.permissionService = permissionService
        self.diagnosticsService = diagnosticsService
        self.configStore = configStore
    }

    public func startDictation() {
        let missing = permissionService.missingPermissions()
        guard missing.isEmpty else {
            setError("Missing permissions: \(missing.map(\.rawValue).joined(separator: ", "))")
            return
        }

        do {
            try speechService.startDictation()
            isListening = true
            lastError = nil
            diagnosticsService.log(.info("dictation.start"))
        } catch {
            setError("Unable to start dictation: \(error.localizedDescription)")
        }
    }

    public func stopDictation() {
        speechService.stopDictation()
        isListening = false
        diagnosticsService.log(.info("dictation.stop"))
    }

    public func handleFinalTranscript(_ text: String) {
        lastTranscript = text
        do {
            try insertionService.insert(text: text)
            lastError = nil
            diagnosticsService.log(.info("insertion.result.success"))
        } catch {
            setError("Insertion failed: \(error.localizedDescription)")
            diagnosticsService.log(.error("insertion.result.failure"))
        }
    }

    public func clearError() {
        lastError = nil
    }

    private func setError(_ message: String) {
        lastError = message
        diagnosticsService.log(.error(message))
    }
}
