import AppKit
import FlowCore
import FlowFeatures
import SwiftUI

@main
struct FlowApp: App {
    @StateObject private var container: AppContainer
    private let hotkeyMonitor: GlobalHotkeyMonitor
    private let voiceWaveformOverlayCoordinator: VoiceWaveformOverlayCoordinator
    private let holdToTalkCuePlayer: HoldToTalkCuePlayer
    private let launchAtLoginManager: LaunchAtLoginManager

    init() {
        let speechService = NativeSpeechService()
        let insertionService = NativeInsertionService()
        let configStore = FileConfigStore()
        let diagnosticsService = LocalDiagnosticsService(
            loggingEnabled: configStore.config.developerModeEnabled,
            bootstrapRecords: configStore.config.developerModeEnabled
        )
        let appContainer = AppContainer(
            speechService: speechService,
            insertionService: insertionService,
            fallbackInsertionService: insertionService,
            permissionService: NativePermissionService(),
            diagnosticsService: diagnosticsService,
            configStore: configStore,
            textInputMonitorService: NativeTextInputMonitorService(),
            textExpanderStore: FileTextExpanderStore(),
            spokenSnippetStore: FileSpokenSnippetStore(),
            autoFallbackOnInsertionFailure: true
        )
        _container = StateObject(wrappedValue: appContainer)
        voiceWaveformOverlayCoordinator = VoiceWaveformOverlayCoordinator(container: appContainer)
        let cuePlayer = HoldToTalkCuePlayer()
        holdToTalkCuePlayer = cuePlayer
        let loginManager = LaunchAtLoginManager()
        launchAtLoginManager = loginManager

        let configuredHotkeyMonitor = GlobalHotkeyMonitor(
            onPress: {
                let targetApp = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
                if appContainer.handsFreeModeEnabled {
                    appContainer.toggleHandsFreeDictation(
                        triggerSource: .hotkey,
                        targetAppBundleId: targetApp
                    )
                } else {
                    appContainer.beginHoldToTalk(triggerSource: .hotkey, targetAppBundleId: targetApp)
                    if appContainer.isHoldToTalkActive {
                        cuePlayer.playStartCue()
                    }
                }
            },
            onRelease: {
                guard !appContainer.handsFreeModeEnabled else { return }
                let shouldPlayStopCue = appContainer.isHoldToTalkActive
                appContainer.endHoldToTalk(reason: .userRelease)
                if shouldPlayStopCue {
                    cuePlayer.playStopCue()
                }
            }
        )
        hotkeyMonitor = configuredHotkeyMonitor
        DispatchQueue.main.async {
            configuredHotkeyMonitor.start()
            loginManager.apply(enabled: appContainer.launchAtLoginEnabled)
        }
    }

    var body: some Scene {
        MenuBarExtra {
            StatusMenuView()
                .environmentObject(container)
                .frame(width: 340, height: 460)
                .padding(12)
                .preferredColorScheme(preferredColorScheme)
        } label: {
            if let statusImage = MenuBarIconProvider.statusImage(
                isListening: container.isListening,
                activityLevel: container.inputAudioLevel,
                timestamp: ProcessInfo.processInfo.systemUptime
            ) {
                Image(nsImage: statusImage)
            } else {
                Image(systemName: container.isListening ? "mic.fill" : "mic")
            }
        }
        Settings {
            SettingsRootView()
                .environmentObject(container)
                .frame(
                    minWidth: 620,
                    idealWidth: 980,
                    maxWidth: .infinity,
                    minHeight: 420,
                    idealHeight: 700,
                    maxHeight: .infinity
                )
                .preferredColorScheme(preferredColorScheme)
                .onChange(of: container.launchAtLoginEnabled) { _, enabled in
                    launchAtLoginManager.apply(enabled: enabled)
                }
        }
        .defaultSize(width: 980, height: 700)
        .windowResizability(.automatic)

        Window("Quick Entry", id: "quick-entry-panel") {
            QuickEntryPanelView()
                .environmentObject(container)
                .frame(minWidth: 460, minHeight: 320)
                .preferredColorScheme(preferredColorScheme)
        }
        .defaultSize(width: 520, height: 360)
    }

    private var preferredColorScheme: ColorScheme? {
        switch container.appearanceMode {
        case .system:
            return .dark
        case .light:
            return .light
        case .dark:
            return .dark
        }
    }
}
