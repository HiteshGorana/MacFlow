import FlowCore
import FlowFeatures

@MainActor
func runPermissionOnboardingRecoveryIntegrationChecks() {
    let permissionService = StubPermissionService(
        statuses: [
            .microphone: .notDetermined,
            .speechRecognition: .notDetermined,
            .accessibility: .notDetermined
        ],
        requestResponses: [
            .microphone: .authorized,
            .speechRecognition: .authorized,
            .accessibility: .authorized
        ]
    )
    let configStore = InMemoryConfigStore()
    let onboardingPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: permissionService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: configStore
    )

    _ = PermissionsPlaceholderView().environmentObject(onboardingPath)
    onboardingPath.startPermissionOnboarding()
    onboardingPath.requestMissingPermissions()

    if case .ready = onboardingPath.permissionOnboardingState {
        // Expected ready status.
    } else {
        assertionFailure("Expected ready state after requesting missing permissions")
    }
    assert(onboardingPath.lastError == nil)
    assert(configStore.config.didCompletePermissionOnboarding)

    let recoveryService = StubPermissionService(
        statuses: [
            .microphone: .denied,
            .speechRecognition: .authorized,
            .accessibility: .authorized
        ]
    )
    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: recoveryService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    recoveryPath.handleFinalTranscript("keep this transcript")
    recoveryPath.startDictation()
    assert(recoveryPath.lastTranscript == "keep this transcript")

    recoveryPath.openPermissionSettings(for: .microphone)
    assert(recoveryService.openedSettingsKinds.contains(.microphone))
    assert(recoveryPath.permissionRecoveryMessage != nil)

    recoveryService.setStatus(.authorized, for: .microphone)
    recoveryPath.refreshPermissionState()
    recoveryPath.clearError()

    if case .ready = recoveryPath.permissionOnboardingState {
        // Expected state once permission is granted.
    } else {
        assertionFailure("Expected ready state after recovery path")
    }

    _ = SettingsRootView().environmentObject(recoveryPath)
}

private let _permissionOnboardingRecoveryIntegrationChecksExecuted: Void = {
    MainActor.assumeIsolated {
        runPermissionOnboardingRecoveryIntegrationChecks()
    }
}()
