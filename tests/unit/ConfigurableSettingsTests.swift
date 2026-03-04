import FlowCore
import Foundation

private enum ConfigurableSettingsTestError: Error {
    case saveFailed
}

private final class FailingConfigStore: ConfigStore {
    var config: AppConfig

    init(config: AppConfig = .init()) {
        self.config = config
    }

    func save() throws {
        throw ConfigurableSettingsTestError.saveFailed
    }
}

func runConfigurableSettingsUnitChecks() {
    let mutableStore = InMemoryConfigStore(
        config: .init(
            languageCode: "en-US",
            preferOnDeviceRecognition: true,
            holdToTalkEnabled: true
        )
    )
    let mutableSpeech = StubSpeechService(languageCode: "en-US")
    let mutablePath = AppContainer(
        speechService: mutableSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: mutableStore
    )

    assert(mutablePath.settingsPersistenceState == .idle)
    assert(mutablePath.settingsUpdateCount == 0)

    mutablePath.setAppearanceMode(.dark)
    assert(mutablePath.appearanceMode == .dark)
    assert(mutableStore.config.appearanceMode == .dark)
    assert(mutablePath.settingsPersistenceState == .saved)
    assert(mutablePath.settingsUpdateCount == 1)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.appearanceMode == .dark)
    } else {
        assertionFailure("Expected config.update command for appearanceMode")
    }

    mutablePath.setLaunchAtLoginEnabled(true)
    assert(mutablePath.launchAtLoginEnabled == true)
    assert(mutableStore.config.launchAtLoginEnabled == true)
    assert(mutablePath.settingsUpdateCount == 2)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.launchAtLoginEnabled == true)
    } else {
        assertionFailure("Expected config.update command for launchAtLoginEnabled")
    }

    mutablePath.setDeveloperModeEnabled(true)
    assert(mutablePath.developerModeEnabled == true)
    assert(mutableStore.config.developerModeEnabled == true)
    assert(mutablePath.settingsUpdateCount == 3)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.developerModeEnabled == true)
    } else {
        assertionFailure("Expected config.update command for developerModeEnabled")
    }

    mutablePath.setTextExpanderEnabled(true)
    assert(mutablePath.textExpanderEnabled == true)
    assert(mutableStore.config.textExpanderEnabled == true)
    assert(mutablePath.settingsUpdateCount == 4)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.textExpanderEnabled == true)
    } else {
        assertionFailure("Expected config.update command for textExpanderEnabled")
    }

    mutablePath.setLanguageCode("en-GB")
    assert(mutablePath.languageCode == "en-GB")
    assert(mutableStore.config.languageCode == "en-GB")
    assert(mutableSpeech.languageCode == "en-GB")
    assert(mutableSpeech.languageUpdateCount == 1)
    assert(mutablePath.settingsPersistenceState == .saved)
    assert(mutablePath.settingsUpdateCount == 5)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.languageCode == "en-GB")
    } else {
        assertionFailure("Expected config.update command for languageCode")
    }

    mutablePath.setLanguageCode("en-GB")
    assert(mutableSpeech.languageUpdateCount == 1)
    assert(mutablePath.settingsUpdateCount == 5)

    mutablePath.setHoldToTalkEnabled(false)
    assert(mutablePath.holdToTalkEnabled == false)
    assert(mutableStore.config.holdToTalkEnabled == false)
    assert(mutablePath.settingsUpdateCount == 6)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.holdToTalkEnabled == false)
    } else {
        assertionFailure("Expected config.update command for holdToTalkEnabled")
    }

    mutablePath.setPreferOnDeviceRecognition(false)
    assert(mutablePath.preferOnDeviceRecognition == false)
    assert(mutableStore.config.preferOnDeviceRecognition == false)
    assert(mutablePath.onDeviceRecognitionStatus == .disabled)
    assert(mutablePath.settingsUpdateCount == 7)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.preferOnDeviceRecognition == false)
    } else {
        assertionFailure("Expected config.update command for preferOnDeviceRecognition")
    }

    mutablePath.setConfidenceHighlightingEnabled(false)
    assert(mutablePath.confidenceHighlightingEnabled == false)
    assert(mutableStore.config.confidenceHighlightingEnabled == false)
    assert(mutablePath.settingsUpdateCount == 8)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.confidenceHighlightingEnabled == false)
    } else {
        assertionFailure("Expected config.update command for confidenceHighlightingEnabled")
    }

    mutablePath.setAdaptiveTriggerCoachingEnabled(false)
    assert(mutablePath.adaptiveTriggerCoachingEnabled == false)
    assert(mutableStore.config.adaptiveTriggerCoachingEnabled == false)
    assert(mutablePath.settingsUpdateCount == 9)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.adaptiveTriggerCoachingEnabled == false)
    } else {
        assertionFailure("Expected config.update command for adaptiveTriggerCoachingEnabled")
    }

    mutablePath.setHandsFreeModeEnabled(true)
    assert(mutablePath.handsFreeModeEnabled == true)
    assert(mutableStore.config.handsFreeModeEnabled == true)
    assert(mutablePath.settingsUpdateCount == 10)
    if case .configUpdate(let command)? = mutablePath.recentCommands.last {
        assert(command.patch.handsFreeModeEnabled == true)
    } else {
        assertionFailure("Expected config.update command for handsFreeModeEnabled")
    }

    let tempRoot = URL(fileURLWithPath: NSTemporaryDirectory(), isDirectory: true)
        .appendingPathComponent("flow-configurable-settings-unit-\(UUID().uuidString)", isDirectory: true)
    let fileURL = tempRoot.appendingPathComponent("config.json")
    defer {
        try? FileManager.default.removeItem(at: tempRoot)
    }

    let fileStoreWrite = FileConfigStore(fileURL: fileURL)
    var persistedConfig = fileStoreWrite.config
    persistedConfig.appearanceMode = .light
    persistedConfig.launchAtLoginEnabled = true
    persistedConfig.developerModeEnabled = true
    persistedConfig.textExpanderEnabled = true
    persistedConfig.languageCode = "fr-FR"
    persistedConfig.preferOnDeviceRecognition = false
    persistedConfig.holdToTalkEnabled = false
    persistedConfig.handsFreeModeEnabled = true
    persistedConfig.confidenceHighlightingEnabled = false
    persistedConfig.adaptiveTriggerCoachingEnabled = false
    fileStoreWrite.config = persistedConfig

    do {
        try fileStoreWrite.save()
    } catch {
        assertionFailure("Expected FileConfigStore save to succeed in unit test temp directory")
    }

    let fileStoreRead = FileConfigStore(fileURL: fileURL)
    assert(fileStoreRead.config.appearanceMode == .light)
    assert(fileStoreRead.config.launchAtLoginEnabled == true)
    assert(fileStoreRead.config.developerModeEnabled == true)
    assert(fileStoreRead.config.textExpanderEnabled == true)
    assert(fileStoreRead.config.languageCode == "fr-FR")
    assert(fileStoreRead.config.preferOnDeviceRecognition == false)
    assert(fileStoreRead.config.holdToTalkEnabled == false)
    assert(fileStoreRead.config.handsFreeModeEnabled == true)
    assert(fileStoreRead.config.confidenceHighlightingEnabled == false)
    assert(fileStoreRead.config.adaptiveTriggerCoachingEnabled == false)

    let failingSpeech = StubSpeechService(languageCode: "en-US")
    let failingPath = AppContainer(
        speechService: failingSpeech,
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: FailingConfigStore()
    )

    failingPath.setLanguageCode("es-ES")
    assert(failingPath.languageCode == "es-ES")
    assert(failingSpeech.languageCode == "es-ES")
    assert(failingPath.settingsPersistenceState == .failed)
    assert(failingPath.settingsUpdateCount == 0)
    assert(failingPath.currentErrorEvent?.code == FlowErrorCode.configSaveFailed.rawValue)
    let emittedConfigUpdate = failingPath.recentCommands.contains { command in
        if case .configUpdate = command {
            return true
        }
        return false
    }
    assert(emittedConfigUpdate == false)
}

private let _configurableSettingsUnitChecksExecuted: Void = {
    runConfigurableSettingsUnitChecks()
}()
