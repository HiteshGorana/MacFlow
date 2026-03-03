import FlowCore

func runPermissionOnboardingRecoveryUnitChecks() {
    let onboardingService = StubPermissionService(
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
    let onboardingConfig = InMemoryConfigStore()
    let onboardingPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: onboardingService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: onboardingConfig
    )

    onboardingPath.startPermissionOnboarding()
    if case .onboarding = onboardingPath.permissionOnboardingState {
        // Expected setup flow.
    } else {
        assertionFailure("Expected onboarding state when permissions are not determined")
    }

    onboardingPath.requestMissingPermissions()
    if case .ready = onboardingPath.permissionOnboardingState {
        // Expected success state.
    } else {
        assertionFailure("Expected ready state after granting all permissions")
    }
    assert(onboardingPath.missingPermissions.isEmpty)
    assert(onboardingConfig.config.didCompletePermissionOnboarding)

    let hasConfigUpdate = onboardingPath.recentCommands.contains { command in
        if case .configUpdate(let payload) = command {
            return payload.patch.didCompletePermissionOnboarding == true
        }
        return false
    }
    assert(hasConfigUpdate)

    let recoveryService = StubPermissionService(
        statuses: [
            .microphone: .denied,
            .speechRecognition: .authorized,
            .accessibility: .authorized
        ],
        requestResponses: [.microphone: .denied]
    )
    let recoveryPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: recoveryService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    recoveryPath.startPermissionOnboarding()
    if case .recoveryRequired(let kind) = recoveryPath.permissionOnboardingState {
        assert(kind == .microphone)
    } else {
        assertionFailure("Expected recoveryRequired state for denied permission")
    }

    recoveryPath.requestPermission(.microphone)
    if case .error(let errorEvent)? = recoveryPath.recentEvents.last {
        assert(errorEvent.code == "permission_recovery_required")
        assert(errorEvent.recoverable)
    } else {
        assertionFailure("Expected recoverable permission error event")
    }

    let openFailureService = StubPermissionService(
        statuses: [
            .microphone: .denied,
            .speechRecognition: .authorized,
            .accessibility: .authorized
        ],
        openSettingsShouldSucceed: false
    )
    let openFailurePath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: openFailureService,
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    openFailurePath.openPermissionSettings(for: .microphone)
    assert(openFailurePath.lastError != nil)
    if case .error(let event)? = openFailurePath.recentEvents.last {
        assert(event.code == "permission_open_settings_failed")
    } else {
        assertionFailure("Expected permission_open_settings_failed event")
    }

    let transcriptPreservationPath = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: StubPermissionService(missing: [.microphone]),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    transcriptPreservationPath.handleFinalTranscript("preserve me")
    transcriptPreservationPath.startDictation()
    assert(transcriptPreservationPath.lastTranscript == "preserve me")
}

private let _permissionOnboardingRecoveryUnitChecksExecuted: Void = {
    runPermissionOnboardingRecoveryUnitChecks()
}()
