import FlowCore
import FlowUI
import Foundation
import SwiftUI

public struct SettingsRootView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var selectedTab: SettingsTab = .general
    @State private var showSaveToast = false
    @State private var saveToastMessage = "Settings saved"

    public init() {}

    public var body: some View {
        VStack(spacing: 0) {
            SettingsTabStrip(
                selectedTab: $selectedTab,
                primaryTabs: SettingsTab.primaryTabs,
                developerTabs: container.developerModeEnabled ? SettingsTab.developerTabs : [],
                tabIssues: tabIssues
            )
            .padding(.horizontal, 14)
            .padding(.top, 12)
            .padding(.bottom, 12)
            .background(Color(nsColor: .windowBackgroundColor))

            Divider()

            ScrollableSettingsPage {
                settingsDetailView
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .overlay(alignment: .topTrailing) {
            if showSaveToast {
                SaveToastView(message: saveToastMessage)
                    .padding(.top, 16)
                    .padding(.trailing, 16)
                    .transition(.move(edge: .top).combined(with: .opacity))
            }
        }
        .animation(.easeInOut(duration: 0.18), value: showSaveToast)
        .background(Color(nsColor: .windowBackgroundColor))
        .tint(Color(red: 0.20, green: 0.74, blue: 0.36))
        .groupBoxStyle(SettingsPanelGroupBoxStyle())
        .onChange(of: container.settingsPersistenceState) { _, state in
            switch state {
            case .saved:
                saveToastMessage = "Settings saved"
                showSaveToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) {
                    withAnimation {
                        showSaveToast = false
                    }
                }
            case .failed:
                saveToastMessage = "Save failed"
                showSaveToast = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 2.2) {
                    withAnimation {
                        showSaveToast = false
                    }
                }
            default:
                break
            }
        }
        .onChange(of: container.developerModeEnabled) { _, isEnabled in
            guard !isEnabled else { return }
            if selectedTab == .recognition || selectedTab == .diagnostics {
                selectedTab = .general
            }
        }
    }

    @ViewBuilder
    private var settingsDetailView: some View {
        switch selectedTab {
        case .general:
            GeneralSettingsView()
        case .textExpander:
            TextExpanderSettingsView()
        case .spokenSnippets:
            SpokenSnippetsSettingsView()
        case .dictation:
            DictationPlaceholderView()
        case .recognition:
            if container.developerModeEnabled {
                RecognitionPreferenceView()
            } else {
                GeneralSettingsView()
            }
        case .permissions:
            PermissionsPlaceholderView()
        case .insertion:
            InsertionPlaceholderView()
        case .diagnostics:
            if container.developerModeEnabled {
                DiagnosticsPlaceholderView()
            } else {
                GeneralSettingsView()
            }
        }
    }

    private var tabIssues: [SettingsTab: SettingsTabIssue] {
        var issues: [SettingsTab: SettingsTabIssue] = [:]

        switch container.permissionOnboardingState {
        case .recoveryRequired(let kind):
            issues[.permissions] = SettingsTabIssue(
                tone: .critical,
                message: "\(kind.displayName) permission needs recovery."
            )
        case .onboarding where !container.missingPermissions.isEmpty:
            issues[.permissions] = SettingsTabIssue(
                tone: .warning,
                message: "Required permissions are pending."
            )
        default:
            break
        }

        switch container.textExpanderRuntimeState {
        case .permissionRequired:
            issues[.textExpander] = SettingsTabIssue(
                tone: .warning,
                message: "Input Monitoring permission required."
            )
        case .failed:
            issues[.textExpander] = SettingsTabIssue(
                tone: .critical,
                message: "Text Expander runtime failed."
            )
        default:
            break
        }

        return issues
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

private struct SettingsTabIssue {
    enum Tone {
        case warning
        case critical
    }

    let tone: Tone
    let message: String

    var color: Color {
        switch tone {
        case .warning:
            return .orange
        case .critical:
            return .red
        }
    }
}

private extension SettingsTab {
    static let primaryTabs: [SettingsTab] = [
        .general,
        .textExpander,
        .spokenSnippets,
        .dictation,
        .permissions,
        .insertion,
    ]

    static let developerTabs: [SettingsTab] = [
        .recognition,
        .diagnostics,
    ]

    var title: String {
        switch self {
        case .general:
            return "General"
        case .textExpander:
            return "Text Expander"
        case .spokenSnippets:
            return "Spoken Snippets"
        case .dictation:
            return "Dictation"
        case .recognition:
            return "Recognition"
        case .permissions:
            return "Permissions"
        case .insertion:
            return "Insertion"
        case .diagnostics:
            return "Diagnostics"
        }
    }

    var systemImage: String {
        switch self {
        case .general:
            return "gearshape"
        case .textExpander:
            return "text.insert"
        case .spokenSnippets:
            return "waveform.and.mic"
        case .dictation:
            return "mic"
        case .recognition:
            return "cpu"
        case .permissions:
            return "hand.raised"
        case .insertion:
            return "text.cursor"
        case .diagnostics:
            return "waveform.path.ecg"
        }
    }

    var tintColor: Color {
        switch self {
        case .general:
            return Color(red: 0.55, green: 0.57, blue: 0.62)
        case .textExpander:
            return Color(red: 0.23, green: 0.58, blue: 0.97)
        case .spokenSnippets:
            return Color(red: 0.51, green: 0.42, blue: 0.94)
        case .dictation:
            return Color(red: 0.95, green: 0.53, blue: 0.18)
        case .recognition:
            return Color(red: 0.23, green: 0.75, blue: 0.57)
        case .permissions:
            return Color(red: 0.92, green: 0.36, blue: 0.35)
        case .insertion:
            return Color(red: 0.35, green: 0.53, blue: 0.95)
        case .diagnostics:
            return Color(red: 0.20, green: 0.70, blue: 0.82)
        }
    }
}

private struct SettingsTabStrip: View {
    @Binding var selectedTab: SettingsTab
    let primaryTabs: [SettingsTab]
    let developerTabs: [SettingsTab]
    let tabIssues: [SettingsTab: SettingsTabIssue]

    var body: some View {
        GeometryReader { proxy in
            let isCompact = proxy.size.width < 840

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(primaryTabs, id: \.self) { tab in
                        SettingsTabChip(
                            tab: tab,
                            isActive: selectedTab == tab,
                            tabIssue: tabIssues[tab],
                            isCompact: isCompact,
                            action: { selectedTab = tab }
                        )
                    }

                    if !developerTabs.isEmpty {
                        Divider()
                            .frame(height: 22)
                            .padding(.horizontal, 2)

                        ForEach(developerTabs, id: \.self) { tab in
                            SettingsTabChip(
                                tab: tab,
                                isActive: selectedTab == tab,
                                tabIssue: tabIssues[tab],
                                isCompact: isCompact,
                                action: { selectedTab = tab }
                            )
                        }
                    }
                }
            }
        }
        .frame(height: 37)
    }
}

private struct SettingsTabChip: View {
    let tab: SettingsTab
    let isActive: Bool
    let tabIssue: SettingsTabIssue?
    let isCompact: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                ZStack(alignment: .topTrailing) {
                    RoundedRectangle(cornerRadius: 5, style: .continuous)
                        .fill(isActive ? tab.tintColor : Color.primary.opacity(0.20))
                        .frame(width: 18, height: 18)
                        .overlay {
                            Image(systemName: tab.systemImage)
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundStyle(.white)
                        }

                    if let tabIssue {
                        Circle()
                            .fill(tabIssue.color)
                            .frame(width: 7, height: 7)
                            .overlay(
                                Circle()
                                    .stroke(.white, lineWidth: 1)
                            )
                            .offset(x: 4, y: -4)
                    }
                }

                if !isCompact {
                    Text(tab.title)
                        .font(.system(size: 13, weight: .semibold))
                }
            }
            .padding(.horizontal, isCompact ? 9 : 12)
            .padding(.vertical, 7)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(isActive ? tab.tintColor.opacity(0.15) : Color.primary.opacity(0.06))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(
                        isActive ? tab.tintColor.opacity(0.35) : Color.primary.opacity(0.10),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
        .help(tabIssue?.message ?? tab.title)
        .accessibilityLabel(
            tabIssue == nil
                ? tab.title
                : "\(tab.title). \(tabIssue?.message ?? "")"
        )
    }
}

private struct SaveToastView: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Color.green)
            Text(message)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.ultraThinMaterial, in: Capsule(style: .continuous))
        .overlay(
            Capsule(style: .continuous)
                .stroke(Color.primary.opacity(0.12), lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.10), radius: 8, x: 0, y: 3)
    }
}

private struct SettingsSectionHeader: View {
    let icon: String
    let title: String
    let tint: Color

    var body: some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 5, style: .continuous)
                .fill(tint.opacity(0.92))
                .frame(width: 18, height: 18)
                .overlay {
                    Image(systemName: icon)
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(.white)
                }

            Text(title)
                .font(.system(size: 16, weight: .semibold))
        }
    }
}

private struct SettingsSecondaryText: View {
    let text: String

    init(_ text: String) {
        self.text = text
    }

    var body: some View {
        Text(text)
            .font(.system(size: 11, weight: .regular))
            .foregroundStyle(.secondary.opacity(0.9))
            .fixedSize(horizontal: false, vertical: true)
    }
}

private struct SettingsInlineBadge: View {
    enum Tone {
        case neutral
        case success
        case warning
    }

    let title: String
    let tone: Tone

    var body: some View {
        Text(title)
            .font(.caption2.weight(.semibold))
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(backgroundColor, in: Capsule(style: .continuous))
            .foregroundStyle(foregroundColor)
    }

    private var backgroundColor: Color {
        switch tone {
        case .neutral:
            return Color.primary.opacity(0.10)
        case .success:
            return Color.green.opacity(0.16)
        case .warning:
            return Color.orange.opacity(0.18)
        }
    }

    private var foregroundColor: Color {
        switch tone {
        case .neutral:
            return .secondary
        case .success:
            return .green
        case .warning:
            return .orange
        }
    }
}

private struct SettingsPersistenceBadge: View {
    let title: String
    let tone: StatusPill.Tone

    var body: some View {
        HStack(spacing: 6) {
            Circle()
                .fill(dotColor)
                .frame(width: 7, height: 7)
                .overlay(
                    Circle()
                        .stroke(dotColor.opacity(0.34), lineWidth: 3)
                        .opacity(tone == .active ? 1 : 0)
                )
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(backgroundColor, in: Capsule(style: .continuous))
        .foregroundStyle(textColor)
        .animation(.easeInOut(duration: 0.18), value: tone)
    }

    private var backgroundColor: Color {
        switch tone {
        case .neutral:
            return Color.primary.opacity(0.10)
        case .active:
            return Color.orange.opacity(0.18)
        case .success:
            return Color.green.opacity(0.17)
        case .error:
            return Color.red.opacity(0.17)
        }
    }

    private var dotColor: Color {
        switch tone {
        case .neutral:
            return .secondary
        case .active:
            return .orange
        case .success:
            return .green
        case .error:
            return .red
        }
    }

    private var textColor: Color {
        switch tone {
        case .neutral:
            return .secondary
        case .active:
            return .orange
        case .success:
            return .green
        case .error:
            return .red
        }
    }
}

private struct SettingsThemeSelector: View {
    let selectedMode: AppearanceMode
    let onSelect: (AppearanceMode) -> Void

    private let options: [AppearanceMode] = [.light, .dark]

    var body: some View {
        HStack(spacing: 8) {
            ForEach(options, id: \.self) { mode in
                Button {
                    onSelect(mode)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: iconName(for: mode))
                            .font(.system(size: 11, weight: .semibold))
                        Text(label(for: mode))
                            .font(.system(size: 12, weight: .semibold))
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(buttonFill(for: mode))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .stroke(buttonBorder(for: mode), lineWidth: 1)
                    )
                    .foregroundStyle(buttonForeground(for: mode))
                }
                .buttonStyle(.plain)
            }
        }
        .accessibilityLabel("Theme preference")
    }

    private var effectiveSelectedMode: AppearanceMode {
        // Legacy "system" mode maps to dark now that only Light/Dark are supported.
        selectedMode == .system ? .dark : selectedMode
    }

    private func iconName(for mode: AppearanceMode) -> String {
        switch mode {
        case .system:
            return "circle.lefthalf.filled"
        case .light:
            return "sun.max.fill"
        case .dark:
            return "moon.stars.fill"
        }
    }

    private func label(for mode: AppearanceMode) -> String {
        switch mode {
        case .system:
            return "System"
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        }
    }

    private func buttonFill(for mode: AppearanceMode) -> Color {
        guard effectiveSelectedMode == mode else {
            return Color.primary.opacity(0.06)
        }
        switch mode {
        case .light:
            return Color.orange.opacity(0.20)
        case .dark:
            return Color.indigo.opacity(0.23)
        case .system:
            return Color.indigo.opacity(0.23)
        }
    }

    private func buttonBorder(for mode: AppearanceMode) -> Color {
        guard effectiveSelectedMode == mode else {
            return Color.primary.opacity(0.12)
        }
        switch mode {
        case .light:
            return Color.orange.opacity(0.46)
        case .dark:
            return Color.indigo.opacity(0.48)
        case .system:
            return Color.indigo.opacity(0.48)
        }
    }

    private func buttonForeground(for mode: AppearanceMode) -> Color {
        guard effectiveSelectedMode == mode else {
            return .primary
        }
        switch mode {
        case .light:
            return .orange
        case .dark:
            return .indigo
        case .system:
            return .indigo
        }
    }
}

private struct ScrollableSettingsPage<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        ScrollView {
            content
                .frame(maxWidth: 920, alignment: .topLeading)
                .frame(maxWidth: .infinity, alignment: .center)
                .padding(.horizontal, 20)
                .padding(.top, 14)
                .padding(.bottom, 18)
        }
        .background(Color(nsColor: .windowBackgroundColor))
        .scrollIndicators(.visible)
    }
}

private struct GeneralSettingsView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var showDeveloperModeHelp = false
    @State private var showAdvancedSettings = false

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("General")
                .font(.system(size: 29, weight: .bold, design: .rounded))
            Text("Set appearance, startup behavior, and simple/advanced settings visibility.")
                .font(.system(size: 12))
                .foregroundStyle(.secondary.opacity(0.9))

            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    SettingsThemeSelector(
                        selectedMode: container.appearanceMode,
                        onSelect: { container.setAppearanceMode($0) }
                    )

                    SettingsSecondaryText(
                        "Choose Light or Dark theme. Dark is the default for Flow."
                    )
                }
            } label: {
                SettingsSectionHeader(
                    icon: "paintpalette.fill",
                    title: "Appearance",
                    tint: .pink
                )
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(
                        "Launch Flow at login",
                        isOn: Binding(
                            get: { container.launchAtLoginEnabled },
                            set: { container.setLaunchAtLoginEnabled($0) }
                        )
                    )
                    .disabled(!launchAtLoginSupported)
                    .accessibilityLabel("Launch Flow at login")
                    .help(
                        launchAtLoginSupported
                            ? "Flow can launch at login."
                            : "Install Flow in /Applications to enable launch at login."
                    )

                    SettingsSecondaryText(
                        launchAtLoginSupported
                            ? "Flow will start automatically when you sign in."
                            : "Install the app in /Applications to enable this setting."
                    )
                    .padding(.leading, 24)

                    if !launchAtLoginSupported {
                        SettingsInlineBadge(
                            title: "Unavailable in current install location",
                            tone: .warning
                        )
                    }
                }
            } label: {
                SettingsSectionHeader(
                    icon: "bolt.fill",
                    title: "Startup",
                    tint: .orange
                )
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 12) {
                    DisclosureGroup(isExpanded: $showAdvancedSettings) {
                        VStack(alignment: .leading, spacing: 12) {
                            Toggle(
                                "Enable Developer Mode",
                                isOn: Binding(
                                    get: { container.developerModeEnabled },
                                    set: { container.setDeveloperModeEnabled($0) }
                                )
                            )
                            .accessibilityLabel("Enable developer mode")

                            if container.developerModeEnabled {
                                SettingsSecondaryText(
                                    "Developer Mode shows Recognition and Diagnostics tabs plus extra runtime controls."
                                )
                            } else {
                                SettingsSecondaryText(
                                    "Developer Mode is off. Only everyday dictation and insertion settings are shown."
                                )
                            }

                            Button(showDeveloperModeHelp ? "Hide details" : "What does this unlock?") {
                                showDeveloperModeHelp.toggle()
                            }
                            .buttonStyle(.link)
                            .font(.caption)

                            if showDeveloperModeHelp {
                                VStack(alignment: .leading, spacing: 4) {
                                    SettingsSecondaryText("1. Recognition tab: language and runtime controls")
                                    SettingsSecondaryText("2. Diagnostics tab: local logs, privacy checks, and exports")
                                    SettingsSecondaryText("3. Additional runtime details in feature tabs")
                                }
                                .padding(.leading, 10)
                                .overlay(alignment: .leading) {
                                    Rectangle()
                                        .fill(Color.primary.opacity(0.12))
                                        .frame(width: 2)
                                }
                            }
                        }
                        .padding(.top, 8)
                    } label: {
                        HStack(spacing: 8) {
                            Text("Advanced Controls")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(.secondary)
                            SettingsInlineBadge(
                                title: container.developerModeEnabled ? "Enabled" : "Optional",
                                tone: container.developerModeEnabled ? .success : .neutral
                            )
                        }
                    }
                    .disclosureGroupStyle(.automatic)
                }
            } label: {
                SettingsSectionHeader(
                    icon: "wrench.and.screwdriver.fill",
                    title: "Experience Level",
                    tint: .blue
                )
            }

            GroupBox {
                VStack(alignment: .leading, spacing: 10) {
                    HStack(spacing: 8) {
                        SettingsPersistenceBadge(
                            title: settingsStatusTitle,
                            tone: settingsStatusTone
                        )
                        .accessibilityValue(settingsStatusMessage)

                        if container.settingsPersistenceState == .saving {
                            ProgressView()
                                .controlSize(.small)
                        }
                    }

                    SettingsSecondaryText(settingsStatusMessage)
                        .accessibilityLabel("Settings persistence status")
                }
            } label: {
                SettingsSectionHeader(
                    icon: "checkmark.seal.fill",
                    title: "Persistence",
                    tint: .green
                )
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 6)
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
            return .success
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
            return "All changes are saved."
        case .saving:
            return "Saving settings to local storage."
        case .saved:
            return "Latest settings change has been saved."
        case .failed:
            return "Unable to save settings. Try again."
        }
    }

    private var launchAtLoginSupported: Bool {
        Bundle.main.bundlePath.contains("/Applications/")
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
