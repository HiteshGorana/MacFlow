import FlowCore
import FlowFeatures
import SwiftUI

@main
struct FlowApp: App {
    @StateObject private var container = AppContainer(
        speechService: StubSpeechService(),
        insertionService: StubInsertionService(),
        permissionService: NativePermissionService(),
        diagnosticsService: LocalDiagnosticsService(),
        configStore: InMemoryConfigStore()
    )

    var body: some Scene {
        MenuBarExtra("Flow", systemImage: container.isListening ? "mic.fill" : "mic") {
            StatusMenuView()
                .environmentObject(container)
                .frame(width: 320)
                .padding(12)
        }
        Settings {
            SettingsRootView()
                .environmentObject(container)
                .frame(minWidth: 620, minHeight: 420)
        }
    }
}
