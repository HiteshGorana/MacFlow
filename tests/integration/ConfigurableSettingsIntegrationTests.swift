import FlowCore
import FlowFeatures
import Foundation

private enum FlakyConfigStoreError: Error {
    case saveFailed
}

private final class FlakyConfigStore: ConfigStore {
    var config: AppConfig
    private var failuresRemaining: Int

    init(config: AppConfig = .init(), failuresRemaining: Int) {
        self.config = config
        self.failuresRemaining = failuresRemaining
    }

    func save() throws {
        if failuresRemaining > 0 {
            failuresRemaining -= 1
            throw FlakyConfigStoreError.saveFailed
        }
    }
}

@MainActor
func runConfigurableSettingsIntegrationChecks() {
    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-configurable-settings-integration-\(UUID().uuidString)", isDirectory: true)
    let fileURL = tempRoot.appendingPathComponent("config.json")
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let firstSpeech = StubSpeechService(languageCode: "en-US")
    let firstInsertion = StubInsertionService()
    let firstPath = AppContainer(
        speechService: firstSpeech,
        insertionService: firstInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: FileConfigStore(fileURL: fileURL)
    )

    _ = SettingsRootView().environmentObject(firstPath)
    _ = DictationPlaceholderView().environmentObject(firstPath)

    firstPath.setAppearanceMode(.dark)
    firstPath.setLaunchAtLoginEnabled(true)
    firstPath.setDeveloperModeEnabled(true)
    firstPath.setTextExpanderEnabled(true)
    firstPath.setLanguageCode("en-IN")
    firstPath.setPreferOnDeviceRecognition(false)
    firstPath.setHoldToTalkEnabled(false)
    firstPath.setConfidenceHighlightingEnabled(false)
    firstPath.setAdaptiveTriggerCoachingEnabled(false)
    firstPath.setHandsFreeModeEnabled(true)

    assert(firstPath.settingsPersistenceState == .saved)
    assert(firstPath.settingsUpdateCount >= 10)

    let secondSpeech = StubSpeechService(languageCode: "en-US")
    let secondInsertion = StubInsertionService()
    let secondPath = AppContainer(
        speechService: secondSpeech,
        insertionService: secondInsertion,
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: FileConfigStore(fileURL: fileURL)
    )

    _ = SettingsRootView().environmentObject(secondPath)
    _ = StatusMenuView().environmentObject(secondPath)

    assert(secondPath.appearanceMode == .dark)
    assert(secondPath.launchAtLoginEnabled == true)
    assert(secondPath.developerModeEnabled == true)
    assert(secondPath.textExpanderEnabled == true)
    assert(secondPath.languageCode == "en-IN")
    assert(secondPath.preferOnDeviceRecognition == false)
    assert(secondPath.holdToTalkEnabled == false)
    assert(secondPath.handsFreeModeEnabled == true)
    assert(secondPath.confidenceHighlightingEnabled == false)
    assert(secondPath.adaptiveTriggerCoachingEnabled == false)
    assert(secondSpeech.languageCode == "en-IN")
    assert(secondSpeech.prefersOnDeviceRecognition == false)

    secondPath.toggleHandsFreeDictation(triggerSource: .hotkey)
    secondSpeech.simulatePartialTranscript(text: "persisted settings integration", stability: 0.83)
    secondPath.toggleHandsFreeDictation(triggerSource: .hotkey)

    assert(secondPath.lastTranscript == "persisted settings integration")
    assert(secondInsertion.insertedValues.last == "persisted settings integration")
    assert(secondPath.currentErrorEvent == nil)

    let flakyPath = AppContainer(
        speechService: StubSpeechService(languageCode: "en-US"),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: FlakyConfigStore(failuresRemaining: 1)
    )

    _ = SettingsRootView().environmentObject(flakyPath)

    flakyPath.handleFinalTranscript("settings changes should not drop transcript", shouldInsert: false)
    flakyPath.setLanguageCode("de-DE")
    assert(flakyPath.settingsPersistenceState == .failed)
    assert(flakyPath.currentErrorEvent?.code == FlowErrorCode.configSaveFailed.rawValue)
    assert(flakyPath.lastTranscript == "settings changes should not drop transcript")

    flakyPath.setPreferOnDeviceRecognition(false)
    assert(flakyPath.settingsPersistenceState == .saved)
    assert(flakyPath.settingsUpdateCount == 1)
    assert(flakyPath.currentErrorEvent == nil)
    assert(flakyPath.lastTranscript == "settings changes should not drop transcript")
}

private let _configurableSettingsIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runConfigurableSettingsIntegrationChecks()
    }
}()
