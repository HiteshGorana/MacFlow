import FlowCore
import SwiftUI

public struct SettingsRootView: View {
    @EnvironmentObject private var container: AppContainer

    public init() {}

    public var body: some View {
        TabView {
            DictationPlaceholderView()
                .tabItem { Label("Dictation", systemImage: "mic") }

            PermissionsPlaceholderView()
                .tabItem { Label("Permissions", systemImage: "hand.raised") }

            InsertionPlaceholderView()
                .tabItem { Label("Insertion", systemImage: "text.cursor") }

            DiagnosticsPlaceholderView()
                .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
        }
    }
}

private struct DiagnosticsPlaceholderView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Diagnostics")
                .font(.title3.bold())
            Text("Local diagnostics are enabled in bootstrap mode.")
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding()
    }
}
