import FlowCore
import FlowUI
import Foundation
import SwiftUI

public struct SettingsRootView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var selectedTab: SettingsTab = .general

    public init() {}

    public var body: some View {
        TabView(selection: $selectedTab) {
            ScrollableSettingsPage {
                GeneralSettingsView()
            }
                .tag(SettingsTab.general)
                .tabItem { Label("General", systemImage: "gearshape") }

            ScrollableSettingsPage {
                TextExpanderSettingsView()
            }
                .tag(SettingsTab.textExpander)
                .tabItem { Label("Text Expander", systemImage: "text.insert") }

            ScrollableSettingsPage {
                SpokenSnippetsSettingsView()
            }
                .tag(SettingsTab.spokenSnippets)
                .tabItem { Label("Spoken Snippets", systemImage: "waveform.and.mic") }

            ScrollableSettingsPage {
                DictationPlaceholderView()
            }
                .tag(SettingsTab.dictation)
                .tabItem { Label("Dictation", systemImage: "mic") }

            if container.developerModeEnabled {
                ScrollableSettingsPage {
                    RecognitionPreferenceView()
                }
                    .tag(SettingsTab.recognition)
                    .tabItem { Label("Recognition", systemImage: "cpu") }
            }

            ScrollableSettingsPage {
                PermissionsPlaceholderView()
            }
                .tag(SettingsTab.permissions)
                .tabItem { Label("Permissions", systemImage: "hand.raised") }

            ScrollableSettingsPage {
                InsertionPlaceholderView()
            }
                .tag(SettingsTab.insertion)
                .tabItem { Label("Insertion", systemImage: "text.cursor") }

            if container.developerModeEnabled {
                ScrollableSettingsPage {
                    DiagnosticsPlaceholderView()
                }
                    .tag(SettingsTab.diagnostics)
                    .tabItem { Label("Diagnostics", systemImage: "waveform.path.ecg") }
            }
        }
        .groupBoxStyle(SettingsPanelGroupBoxStyle())
        .onChange(of: container.developerModeEnabled) { _, isEnabled in
            guard !isEnabled else { return }
            if selectedTab == .recognition || selectedTab == .diagnostics {
                selectedTab = .general
            }
        }
    }
}

private enum SettingsTab: Hashable {
    case general
    case textExpander
    case spokenSnippets
    case dictation
    case recognition
    case permissions
    case insertion
    case diagnostics
}

private struct ScrollableSettingsPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: 920, alignment: .topLeading)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 16)
                .padding(.bottom, 18)
        }
        .scrollIndicators(.visible)
    }
}

private struct GeneralSettingsView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("General")
                .font(.title3.bold())
            Text("Set appearance, startup behavior, and simple/advanced settings visibility.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Appearance") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker(
                        "Theme",
                        selection: Binding(
                            get: { container.appearanceMode },
                            set: { container.setAppearanceMode($0) }
                        )
                    ) {
                        ForEach(AppearanceMode.allCases, id: \.self) { mode in
                            Text(appearanceLabel(for: mode)).tag(mode)
                        }
                    }
                    .pickerStyle(.segmented)
                    .accessibilityLabel("Theme preference")

                    Text("System follows macOS appearance. Light and Dark force app theme.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            GroupBox("Startup") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Launch Flow at login",
                        isOn: Binding(
                            get: { container.launchAtLoginEnabled },
                            set: { container.setLaunchAtLoginEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Launch Flow at login")

                    Text("Launch at login requires a bundled app install. Dev bundle runs may ignore this setting.")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }

            GroupBox("Experience Level") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Developer Mode",
                        isOn: Binding(
                            get: { container.developerModeEnabled },
                            set: { container.setDeveloperModeEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable developer mode")

                    if container.developerModeEnabled {
                        Text("Developer Mode shows Recognition and Diagnostics tabs plus extra runtime controls.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    } else {
                        Text("Developer Mode is off. Only everyday dictation and insertion settings are shown.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            GroupBox("Persistence") {
                VStack(alignment: .leading, spacing: 8) {
                    StatusPill(title: settingsStatusTitle, tone: settingsStatusTone)
                        .accessibilityValue(settingsStatusMessage)

                    Text(settingsStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Settings persistence status")
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    private func appearanceLabel(for mode: AppearanceMode) -> String {
        switch mode {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        }
    }

    private var settingsStatusTitle: String {
        switch container.settingsPersistenceState {
        case .idle:
            return "No Pending Changes"
        case .saving:
            return "Saving Settings"
        case .saved:
            return "Settings Saved"
        case .failed:
            return "Save Failed"
        }
    }

    private var settingsStatusTone: StatusPill.Tone {
        switch container.settingsPersistenceState {
        case .idle:
            return .neutral
        case .saving:
            return .active
        case .saved:
            return .success
        case .failed:
            return .error
        }
    }

    private var settingsStatusMessage: String {
        if let message = container.settingsPersistenceMessage, !message.isEmpty {
            return message
        }
        switch container.settingsPersistenceState {
        case .idle:
            return "Settings will persist automatically."
        case .saving:
            return "Saving settings to local storage."
        case .saved:
            return "Latest settings change has been saved."
        case .failed:
            return "Unable to save settings. Try again."
        }
    }
}

private struct RecognitionPreferenceView: View {
    @EnvironmentObject private var container: AppContainer
    @Environment(\.openWindow) private var openWindow

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Recognition")
                .font(.title3.bold())

            GroupBox("Speech Runtime") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker(
                        "Recognition Language",
                        selection: Binding(
                            get: { container.languageCode },
                            set: { container.setLanguageCode($0) }
                        )
                    ) {
                        ForEach(LanguageOption.defaults) { option in
                            Text(option.label).tag(option.code)
                        }
                    }
                    .accessibilityLabel("Recognition language")

                    Toggle(
                        "Prefer On-Device Recognition",
                        isOn: Binding(
                            get: { container.preferOnDeviceRecognition },
                            set: { container.setPreferOnDeviceRecognition($0) }
                        )
                    )
                    .accessibilityLabel("Prefer on-device recognition")

                    StatusPill(title: preferenceTitle, tone: preferenceTone)
                        .accessibilityValue(preferenceMessage)

                    Text(preferenceMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("On-device recognition status")

                    Button("Refresh Recognition Capability") {
                        container.refreshOnDeviceRecognitionStatus()
                    }
                    .accessibilityLabel("Refresh on-device recognition capability")
                }
            }

            GroupBox("Performance") {
                VStack(alignment: .leading, spacing: 10) {
                    Picker(
                        "Performance Profile",
                        selection: Binding(
                            get: { container.performanceProfile },
                            set: { container.setPerformanceProfile($0) }
                        )
                    ) {
                        ForEach(PerformanceProfile.allCases, id: \.self) { profile in
                            Text(performanceProfileLabel(for: profile)).tag(profile)
                        }
                    }
                    .accessibilityLabel("Performance profile")

                    StatusPill(title: performanceStatusTitle, tone: performanceStatusTone)
                        .accessibilityValue(performanceStatusMessage)

                    Text(performanceStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Performance baseline status")

                    Text(performanceSummaryLine)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Performance summary metrics")

                    Button("Run Performance Check") {
                        container.refreshPerformanceBaseline()
                    }
                    .accessibilityLabel("Run performance baseline check")
                }
            }

            GroupBox("Workflow") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Quick Entry Panel",
                        isOn: Binding(
                            get: { container.quickEntryPanelEnabled },
                            set: { container.setQuickEntryPanelEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable quick entry panel")

                    Button("Open Quick Entry Panel") {
                        container.openQuickEntryPanel()
                        openWindow(id: "quick-entry-panel")
                    }
                    .disabled(!container.quickEntryPanelEnabled)
                    .accessibilityLabel("Open quick entry panel")

                    if !container.quickEntryPanelEnabled {
                        Text("Enable Quick Entry to open it from this tab.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            GroupBox("Persistence") {
                VStack(alignment: .leading, spacing: 8) {
                    StatusPill(title: settingsStatusTitle, tone: settingsStatusTone)
                        .accessibilityValue(settingsStatusMessage)

                    Text(settingsStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Settings persistence status")
                }
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    private var preferenceTitle: String {
        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return "On-Device Active"
        case .preferredFallback:
            return "Fallback Active"
        case .disabled:
            return "On-Device Disabled"
        }
    }

    private var preferenceTone: StatusPill.Tone {
        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return .success
        case .preferredFallback:
            return .error
        case .disabled:
            return .neutral
        }
    }

    private var preferenceMessage: String {
        if let message = container.onDeviceRecognitionMessage, !message.isEmpty {
            return message
        }

        switch container.onDeviceRecognitionStatus {
        case .preferredAndAvailable:
            return "On-device recognition is active."
        case .preferredFallback:
            return "On-device recognition is unavailable. Fallback recognition is active."
        case .disabled:
            return "On-device recognition preference is disabled."
        }
    }

    private var settingsStatusTitle: String {
        switch container.settingsPersistenceState {
        case .idle:
            return "No Pending Changes"
        case .saving:
            return "Saving Settings"
        case .saved:
            return "Settings Saved"
        case .failed:
            return "Save Failed"
        }
    }

    private var settingsStatusTone: StatusPill.Tone {
        switch container.settingsPersistenceState {
        case .idle:
            return .neutral
        case .saving:
            return .active
        case .saved:
            return .success
        case .failed:
            return .error
        }
    }

    private var settingsStatusMessage: String {
        if let message = container.settingsPersistenceMessage, !message.isEmpty {
            return message
        }
        switch container.settingsPersistenceState {
        case .idle:
            return "Settings will persist automatically."
        case .saving:
            return "Saving settings to local storage."
        case .saved:
            return "Latest settings change has been saved."
        case .failed:
            return "Unable to save settings. Try again."
        }
    }

    private var performanceStatusTitle: String {
        switch container.performanceBaselineState {
        case .idle:
            return "Baseline Idle"
        case .evaluating:
            return "Evaluating"
        case .healthy:
            return "Within Budget"
        case .warning:
            return "Drift Detected"
        case .critical:
            return "Budget Exceeded"
        }
    }

    private var performanceStatusTone: StatusPill.Tone {
        switch container.performanceBaselineState {
        case .idle:
            return .neutral
        case .evaluating:
            return .active
        case .healthy:
            return .success
        case .warning, .critical:
            return .error
        }
    }

    private var performanceStatusMessage: String {
        if let message = container.performanceStatusMessage, !message.isEmpty {
            return message
        }
        switch container.performanceBaselineState {
        case .idle:
            return "Run a dictation session to capture baseline metrics."
        case .evaluating:
            return "Sampling CPU, memory, and latency budgets..."
        case .healthy:
            return "Performance baseline is healthy."
        case .warning:
            return "Performance drift detected."
        case .critical:
            return "Performance budget exceeded."
        }
    }

    private var performanceSummaryLine: String {
        let p50 = container.performanceFirstPartialP50Ms.map { "\($0)ms" } ?? "--"
        let p95 = container.performanceFirstPartialP95Ms.map { "\($0)ms" } ?? "--"
        let cpu = container.performanceLastCPUPercent.map { String(format: "%.1f%%", $0) } ?? "--"
        let memory = container.performanceLastMemoryMB.map { String(format: "%.0fMB", $0) } ?? "--"
        return "First partial p50: \(p50) · p95: \(p95) · CPU: \(cpu) · Memory: \(memory)"
    }

    private func performanceProfileLabel(for profile: PerformanceProfile) -> String {
        switch profile {
        case .balanced:
            return "Balanced"
        case .lowLatency:
            return "Low Latency"
        case .efficiency:
            return "Efficiency"
        }
    }
}

private struct LanguageOption: Identifiable {
    let code: String
    let label: String
    var id: String { code }

    static let defaults: [LanguageOption] = [
        .init(code: "en-US", label: "English (US)"),
        .init(code: "en-GB", label: "English (UK)"),
        .init(code: "en-IN", label: "English (India)"),
        .init(code: "es-ES", label: "Spanish (Spain)"),
        .init(code: "fr-FR", label: "French (France)"),
        .init(code: "de-DE", label: "German (Germany)")
    ]
}

private struct DiagnosticsPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("Diagnostics")
                .font(.title3.bold())
            Text("Local-only diagnostics, privacy checks, and retention controls.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Privacy & Retention") {
                VStack(alignment: .leading, spacing: 10) {
                    StatusPill(title: privacyStatusTitle, tone: privacyStatusTone)
                        .accessibilityValue(privacyStatusMessage)

                    Text(privacyStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Privacy retention status message")

                    Text(rawAudioMessage)
                        .font(.caption)
                        .foregroundStyle(rawAudioToneColor)
                        .accessibilityLabel("Raw audio storage policy status")

                    HStack(spacing: 10) {
                        Button("Run Privacy Check") {
                            container.runPrivacyRetentionMaintenance()
                        }
                        .accessibilityLabel("Run privacy and retention checks")

                        Button("Clear Snippets") {
                            container.clearRecentTranscriptSnippets()
                        }
                        .accessibilityLabel("Clear recent transcript snippets")
                    }

                    Text("Snippet retention: \(container.recentTranscriptSnippets.count) / 3 local snippets")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Current snippet retention count")
                }
            }

            GroupBox("Diagnostics Operations") {
                VStack(alignment: .leading, spacing: 10) {
                    StatusPill(title: diagnosticsStatusTitle, tone: diagnosticsStatusTone)
                        .accessibilityValue(diagnosticsStatusMessage)

                    Text(diagnosticsStatusMessage)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .accessibilityLabel("Diagnostics status message")

                    HStack(spacing: 10) {
                        Button("Refresh") {
                            container.refreshDiagnosticsSnapshot()
                        }
                        .accessibilityLabel("Refresh local diagnostics")

                        Button("Export") {
                            container.exportDiagnostics()
                        }
                        .accessibilityLabel("Export local diagnostics")

                        Button("Clear Logs") {
                            container.clearDiagnostics()
                        }
                        .accessibilityLabel("Clear local diagnostics logs")
                    }
                }
            }

            GroupBox("Local Files") {
                VStack(alignment: .leading, spacing: 8) {
                    if let path = container.diagnosticsLogFilePath, !path.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Log File")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(path)
                                .font(.caption2.monospaced())
                                .textSelection(.enabled)
                                .accessibilityLabel("Diagnostics log file path")
                        }
                    }

                    if let exportPath = container.diagnosticsLastExportPath, !exportPath.isEmpty {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Last Export")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            Text(exportPath)
                                .font(.caption2.monospaced())
                                .textSelection(.enabled)
                                .accessibilityLabel("Last diagnostics export file path")
                        }
                    }
                }
            }

            GroupBox("Recent Entries") {
                if container.diagnosticsRecords.isEmpty {
                    Text("No local diagnostics events yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                } else {
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(container.diagnosticsRecords.suffix(8).reversed())) { entry in
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("\(entry.level.rawValue.uppercased()) • \(entry.message)")
                                        .font(.caption2)
                                        .foregroundStyle(entry.level == .error ? .red : .primary)
                                        .accessibilityLabel("Diagnostics \(entry.level.rawValue) \(entry.message)")
                                    Text(formattedTimestamp(entry.timestampMs))
                                        .font(.caption2)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(6)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 6))
                            }
                        }
                    }
                    .frame(maxHeight: 180)
                }
            }

            Text("Recent error count: \(container.errorHistory.count)")
                .font(.caption)
                .foregroundStyle(.secondary)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .onAppear {
            container.refreshDiagnosticsSnapshot()
            container.runPrivacyRetentionMaintenance()
        }
    }

    private var privacyStatusTitle: String {
        switch container.privacyRetentionState {
        case .idle:
            return "Privacy Idle"
        case .active:
            return "Privacy Check Active"
        case .success:
            return "Privacy Verified"
        case .failed:
            return "Privacy Check Failed"
        }
    }

    private var privacyStatusTone: StatusPill.Tone {
        switch container.privacyRetentionState {
        case .idle:
            return .neutral
        case .active:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var privacyStatusMessage: String {
        if let message = container.privacyRetentionMessage, !message.isEmpty {
            return message
        }
        switch container.privacyRetentionState {
        case .idle:
            return "Privacy checks are available."
        case .active:
            return "Running privacy checks..."
        case .success:
            return "Privacy baseline checks passed."
        case .failed:
            return "Privacy baseline checks failed."
        }
    }

    private var rawAudioMessage: String {
        if let message = container.rawAudioStorageMessage, !message.isEmpty {
            return message
        }
        return "Raw audio policy status unavailable."
    }

    private var rawAudioToneColor: Color {
        switch container.rawAudioStorageStatus {
        case .compliant:
            return .green
        case .unsupported:
            return .secondary
        case .nonCompliant:
            return .red
        }
    }

    private var diagnosticsStatusTitle: String {
        switch container.diagnosticsOperationState {
        case .idle:
            return "Diagnostics Idle"
        case .active:
            return "Diagnostics Active"
        case .success:
            return "Diagnostics Ready"
        case .failed:
            return "Diagnostics Failed"
        }
    }

    private var diagnosticsStatusTone: StatusPill.Tone {
        switch container.diagnosticsOperationState {
        case .idle:
            return .neutral
        case .active:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var diagnosticsStatusMessage: String {
        if let message = container.diagnosticsStatusMessage, !message.isEmpty {
            return message
        }
        switch container.diagnosticsOperationState {
        case .idle:
            return "Diagnostics are available."
        case .active:
            return "Running diagnostics operation..."
        case .success:
            return "Diagnostics operation completed."
        case .failed:
            return "Diagnostics operation failed."
        }
    }

    private func formattedTimestamp(_ timestampMs: Int64) -> String {
        let date = Date(timeIntervalSince1970: TimeInterval(timestampMs) / 1000)
        return Self.timestampFormatter.string(from: date)
    }

    private static let timestampFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .medium
        return formatter
    }()
}
