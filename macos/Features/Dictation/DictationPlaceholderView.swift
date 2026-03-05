import FlowCore
import FlowUI
import Foundation
import SwiftUI

public struct DictationPlaceholderView: View {
    @EnvironmentObject private var container: AppContainer
    @State private var triggerControlMode: TriggerControlMode = .holdToTalk

    public init() {}

    public var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dictation")
                .font(.title3.bold())
            Text("Control trigger behavior, live transcription, and commit settings.")
                .font(.caption)
                .foregroundStyle(.secondary)

            GroupBox("Trigger & Control") {
                VStack(alignment: .leading, spacing: 12) {
                    Toggle(
                        "Enable Hold-to-Talk",
                        isOn: Binding(
                            get: { container.holdToTalkEnabled },
                            set: { container.setHoldToTalkEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable hold to talk dictation")

                    Toggle(
                        "Enable Optional Hands-Free Mode",
                        isOn: Binding(
                            get: { container.handsFreeModeEnabled },
                            set: { container.setHandsFreeModeEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable optional hands free mode")

                    HStack(spacing: 10) {
                        if container.handsFreeModeEnabled {
                            Button(container.isListening ? "Stop Hands-Free" : "Start Hands-Free") {
                                container.toggleHandsFreeDictation(triggerSource: .ui)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(!container.missingPermissions.isEmpty)
                            .accessibilityLabel("Toggle hands free dictation")

                            Button(container.isListening ? "Stop Trigger" : "Start Trigger") {
                                container.toggleHandsFreeDictation(triggerSource: .hotkey)
                            }
                            .keyboardShortcut(.space, modifiers: [.command, .shift])
                            .accessibilityLabel("Keyboard hands-free trigger")
                        } else {
                            VStack(alignment: .leading, spacing: 8) {
                                Picker("Trigger Mode", selection: $triggerControlMode) {
                                    ForEach(TriggerControlMode.allCases, id: \.self) { mode in
                                        Text(mode.label).tag(mode)
                                    }
                                }
                                .pickerStyle(.segmented)
                                .frame(maxWidth: 340)
                                .accessibilityLabel("Trigger mode selector")

                                if triggerControlMode == .holdToTalk {
                                    HoldToTalkButton(
                                        isEnabled: container.holdToTalkEnabled && container.missingPermissions.isEmpty,
                                        isActive: container.isHoldToTalkActive,
                                        onPress: { container.beginHoldToTalk(triggerSource: .ui) },
                                        onRelease: { container.endHoldToTalk(reason: .userRelease) }
                                    )
                                    .frame(maxWidth: 220)
                                } else {
                                    Button(container.isHoldToTalkActive ? "Stop Trigger" : "Start Trigger") {
                                        if container.isHoldToTalkActive {
                                            container.endHoldToTalk(reason: .userRelease)
                                        } else {
                                            container.beginHoldToTalk(triggerSource: .hotkey)
                                        }
                                    }
                                    .buttonStyle(.borderedProminent)
                                    .accessibilityLabel("Toggle dictation trigger once")
                                }
                            }

                            Button("Keyboard Trigger") {
                                if container.isHoldToTalkActive {
                                    container.endHoldToTalk(reason: .userRelease)
                                } else {
                                    container.beginHoldToTalk(triggerSource: .hotkey)
                                }
                            }
                            .buttonStyle(.bordered)
                            .keyboardShortcut(.space, modifiers: [.command, .shift])
                            .accessibilityLabel("Keyboard hold-to-talk trigger")
                        }
                    }

                    if !container.missingPermissions.isEmpty {
                        Text(
                            "Permissions required: \(container.missingPermissions.map(\.displayName).joined(separator: ", "))"
                        )
                        .font(.caption)
                        .foregroundStyle(.orange)
                        if let blocked = container.missingPermissions.first {
                            Button("Open \(blocked.displayName) Settings") {
                                container.openPermissionSettings(for: blocked)
                            }
                            .font(.caption)
                        }
                    }
                }
            }

            GroupBox("Transcription Behavior") {
                VStack(alignment: .leading, spacing: 10) {
                    Toggle(
                        "Enable Real-Time Partial Transcription",
                        isOn: Binding(
                            get: { container.partialTranscriptionEnabled },
                            set: { container.setPartialTranscriptionEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Enable real-time partial transcription")

                    if container.developerModeEnabled {
                        Toggle(
                            "Enable Adaptive Trigger Coaching",
                            isOn: Binding(
                                get: { container.adaptiveTriggerCoachingEnabled },
                                set: { container.setAdaptiveTriggerCoachingEnabled($0) }
                            )
                        )
                        .accessibilityLabel("Enable adaptive trigger coaching")

                        Toggle(
                            "Enable Confidence-Based Highlighting",
                            isOn: Binding(
                                get: { container.confidenceHighlightingEnabled },
                                set: { container.setConfidenceHighlightingEnabled($0) }
                            )
                        )
                        .accessibilityLabel("Enable confidence based highlighting")
                    }

                    Toggle(
                        "Auto-Commit Final Transcript On Stop",
                        isOn: Binding(
                            get: { container.finalTranscriptCommitEnabled },
                            set: { container.setFinalTranscriptCommitEnabled($0) }
                        )
                    )
                    .accessibilityLabel("Auto commit final transcript on stop")

                    if !container.developerModeEnabled {
                        Text("Enable Developer Mode in General to show runtime tuning controls.")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            if container.developerModeEnabled {
                GroupBox("Runtime Status") {
                    VStack(alignment: .leading, spacing: 10) {
                        StatusPill(title: statusTitle, tone: statusTone)
                            .accessibilityValue(statusDescription)
                        Text(statusDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        StatusPill(title: handsFreeTitle, tone: handsFreeTone)
                            .accessibilityValue(handsFreeDescription)
                        Text(handsFreeDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Hands-free mode status")

                        StatusPill(title: coachingTitle, tone: coachingTone)
                            .accessibilityValue(coachingDescription)
                        Text(coachingDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Adaptive trigger coaching status")

                        if let tip = container.adaptiveTriggerCoachingTip {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(tip.title)
                                    .font(.caption.weight(.semibold))
                                    .accessibilityLabel("Adaptive trigger coaching tip title")

                                Text(tip.recommendedAction)
                                    .font(.caption2)
                                    .foregroundStyle(.secondary)
                                    .accessibilityLabel("Adaptive trigger coaching tip action")

                                Button("Dismiss Coaching Tip") {
                                    container.dismissAdaptiveTriggerCoachingTip()
                                }
                                .font(.caption)
                                .accessibilityLabel("Dismiss adaptive trigger coaching tip")
                            }
                            .padding(8)
                            .background(.orange.opacity(0.12), in: RoundedRectangle(cornerRadius: 8))
                        }

                        StatusPill(title: confidenceTitle, tone: confidenceTone)
                            .accessibilityValue(confidenceDescription)
                        Text(confidenceDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Confidence highlighting status")

                        StatusPill(title: performanceTitle, tone: performanceTone)
                            .accessibilityValue(performanceDescription)
                        Text(performanceDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Performance baseline status")

                        StatusPill(title: finalCommitTitle, tone: finalCommitTone)
                            .accessibilityValue(finalCommitDescription)
                        Text(finalCommitDescription)
                            .font(.caption)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Final transcript commit status")

                        Text(performanceSummaryLine)
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                            .accessibilityLabel("Performance summary metrics")

                        if !container.performanceOverBudgetReasons.isEmpty {
                            Text(container.performanceOverBudgetReasons.joined(separator: " | "))
                                .font(.caption2)
                                .foregroundStyle(.red)
                                .accessibilityLabel("Performance budget violations")
                        }
                    }
                }
            }

            if container.developerModeEnabled {
                GroupBox("Live Preview") {
                    VStack(alignment: .leading, spacing: 10) {
                        if container.partialTranscriptionEnabled {
                            if container.isListening && !container.partialTranscript.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Live Partial")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.secondary)
                                    Text(
                                        highlightedTranscript(
                                            text: container.partialTranscript,
                                            spans: container.partialTranscriptConfidenceSpans
                                        )
                                    )
                                    .font(.caption)
                                    .lineLimit(3)
                                    .textSelection(.enabled)
                                    .accessibilityLabel("Live partial transcript")
                                    if let stability = container.partialTranscriptStability {
                                        Text("Stability: \(Int(stability * 100))%")
                                            .font(.caption2)
                                            .foregroundStyle(.secondary)
                                    }
                                }
                                .padding(8)
                                .background(.gray.opacity(0.08), in: RoundedRectangle(cornerRadius: 8))
                            } else if container.isListening {
                                Text("Listening for partial transcript...")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                                    .accessibilityLabel("Listening for partial transcript")
                            }
                        } else {
                            Text("Real-time partial transcription is disabled.")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }

                        if !container.lastTranscript.isEmpty {
                            Text(
                                highlightedTranscript(
                                    text: container.lastTranscript,
                                    spans: container.lastTranscriptConfidenceSpans
                                )
                            )
                            .font(.caption)
                            .lineLimit(3)
                            .textSelection(.enabled)
                            .accessibilityLabel("Last transcript")
                        }

                        if !container.recentTranscriptSnippets.isEmpty {
                            VStack(alignment: .leading, spacing: 4) {
                                Text("Recent Final Snippets")
                                    .font(.caption.weight(.semibold))
                                    .foregroundStyle(.secondary)

                                ForEach(container.recentTranscriptSnippets) { snippet in
                                    Text(snippet.text)
                                        .font(.caption2)
                                        .lineLimit(1)
                                        .textSelection(.enabled)
                                        .accessibilityLabel("Recent transcript snippet")
                                }
                            }
                            .padding(8)
                            .background(.gray.opacity(0.06), in: RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }

                DisclosureGroup("Advanced Tools") {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 10) {
                            Button("Simulate Interruption") {
                                container.handleInterruption()
                            }
                            .accessibilityLabel("Simulate dictation interruption")

                            Button("Run Performance Check") {
                                container.refreshPerformanceBaseline()
                            }
                            .accessibilityLabel("Run performance baseline check")

                            if container.isListening && container.partialTranscriptionEnabled {
                                Button("Simulate Partial") {
                                    let seed = Int.random(in: 100...999)
                                    container.handlePartialTranscript(
                                        "Simulated live partial chunk \(seed)",
                                        stability: 0.82
                                    )
                                }
                                .accessibilityLabel("Simulate partial transcript update")
                            }

                            if container.lastError != nil {
                                Button("Clear Error") {
                                    container.clearError()
                                }
                                .accessibilityLabel("Clear last error")
                            }
                        }

                        if let sessionId = container.activeSessionId {
                            Text("Active Session: \(sessionId.uuidString)")
                                .font(.caption2)
                                .textSelection(.enabled)
                        }

                        if let holdDuration = container.lastHoldToTalkDurationMs {
                            Text("Last hold duration: \(holdDuration) ms")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }

                        if let lastError = container.lastError {
                            Text(lastError)
                                .font(.caption)
                                .foregroundStyle(.red)
                                .accessibilityLabel("Last error")
                        }
                    }
                    .padding(.top, 8)
                }
            }

            Spacer(minLength: 0)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
    }

    private var statusTitle: String {
        switch container.sessionState {
        case .idle:
            return "Idle"
        case .listening:
            return "Listening"
        case .completed:
            return "Last Session Succeeded"
        case .failed:
            return "Attention Required"
        }
    }

    private var statusTone: StatusPill.Tone {
        switch container.sessionState {
        case .idle:
            return .neutral
        case .listening:
            return .active
        case .completed:
            return .success
        case .failed:
            return .error
        }
    }

    private var statusDescription: String {
        switch container.sessionState {
        case .idle:
            if container.handsFreeModeEnabled {
                return "Hands-free mode is enabled. Press the trigger once to start and once to stop."
            }
            if !container.holdToTalkEnabled {
                return "Hold-to-talk is disabled. Enable it to start press-and-hold dictation."
            }
            return "No active dictation session. Press and hold the trigger to dictate."
        case .listening(let sessionId):
            if container.handsFreeModeEnabled {
                return "Hands-free dictation is active for session \(sessionId.uuidString). Press trigger to stop."
            }
            if container.isHoldToTalkActive {
                return "Hold trigger active for session \(sessionId.uuidString). Release to stop."
            }
            return "Dictation is active for session \(sessionId.uuidString)."
        case .completed(let sessionId):
            return "Session \(sessionId.uuidString) ended successfully."
        case .failed:
            return container.lastError ?? "Session failed. Retry dictation."
        }
    }

    private var finalCommitTitle: String {
        switch container.finalTranscriptCommitState {
        case .idle:
            return "Final Commit Idle"
        case .pending:
            return "Finalizing Transcript"
        case .committed:
            return "Final Transcript Committed"
        case .failed:
            return "Final Commit Failed"
        }
    }

    private var handsFreeTitle: String {
        switch container.handsFreeModeState {
        case .disabled:
            return "Hands-Free Disabled"
        case .ready:
            return "Hands-Free Ready"
        case .listening:
            return "Hands-Free Listening"
        case .success:
            return "Hands-Free Session Complete"
        case .failed:
            return "Hands-Free Attention Required"
        }
    }

    private var handsFreeTone: StatusPill.Tone {
        switch container.handsFreeModeState {
        case .disabled, .ready:
            return .neutral
        case .listening:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var handsFreeDescription: String {
        if let message = container.handsFreeModeMessage, !message.isEmpty {
            return message
        }
        switch container.handsFreeModeState {
        case .disabled:
            return "Hands-free mode is disabled."
        case .ready:
            return "Press the trigger once to start and once to stop."
        case .listening:
            return "Hands-free dictation is active."
        case .success:
            return "Hands-free session completed."
        case .failed:
            return "Hands-free session needs attention."
        }
    }

    private var confidenceTitle: String {
        switch container.confidenceHighlightingState {
        case .disabled:
            return "Confidence Hints Off"
        case .idle:
            return "Confidence Hints Ready"
        case .active:
            return "Confidence Hints Active"
        case .success:
            return "Confidence Hints Applied"
        case .failed:
            return "Confidence Hints Unavailable"
        }
    }

    private var coachingTitle: String {
        switch container.adaptiveTriggerCoachingState {
        case .disabled:
            return "Trigger Coaching Off"
        case .monitoring:
            return "Trigger Coaching Monitoring"
        case .tipAvailable:
            return "Trigger Coaching Tip Ready"
        case .resolved:
            return "Trigger Coaching Resolved"
        case .failed:
            return "Trigger Coaching Failed"
        }
    }

    private var coachingTone: StatusPill.Tone {
        switch container.adaptiveTriggerCoachingState {
        case .disabled:
            return .neutral
        case .monitoring, .tipAvailable:
            return .active
        case .resolved:
            return .success
        case .failed:
            return .error
        }
    }

    private var coachingDescription: String {
        if let message = container.adaptiveTriggerCoachingMessage, !message.isEmpty {
            return message
        }
        switch container.adaptiveTriggerCoachingState {
        case .disabled:
            return "Adaptive trigger coaching is disabled."
        case .monitoring:
            return "Monitoring short failed trigger sessions."
        case .tipAvailable:
            return "A coaching tip is available for repeated short failed sessions."
        case .resolved:
            return "Trigger pattern has recovered."
        case .failed:
            return "Adaptive coaching could not produce a tip for this pattern."
        }
    }

    private var confidenceTone: StatusPill.Tone {
        switch container.confidenceHighlightingState {
        case .disabled, .idle:
            return .neutral
        case .active:
            return .active
        case .success:
            return .success
        case .failed:
            return .error
        }
    }

    private var confidenceDescription: String {
        if let message = container.confidenceHighlightingMessage, !message.isEmpty {
            return message
        }
        switch container.confidenceHighlightingState {
        case .disabled:
            return "Confidence-based highlighting is disabled."
        case .idle:
            return "Confidence-based highlighting is enabled."
        case .active:
            return "Listening for low-confidence words."
        case .success:
            return "Low-confidence highlights are available for correction."
        case .failed:
            return "Confidence metadata was unavailable for this transcript."
        }
    }

    private var finalCommitTone: StatusPill.Tone {
        switch container.finalTranscriptCommitState {
        case .idle:
            return .neutral
        case .pending:
            return .active
        case .committed:
            return .success
        case .failed:
            return .error
        }
    }

    private var finalCommitDescription: String {
        if let finalMessage = container.finalTranscriptCommitMessage, !finalMessage.isEmpty {
            return finalMessage
        }

        if !container.finalTranscriptCommitEnabled {
            return "Automatic final transcript commit is disabled."
        }

        switch container.finalTranscriptCommitState {
        case .idle:
            if container.handsFreeModeEnabled {
                return "Press trigger again to stop and commit the final transcript."
            }
            return "Release the trigger to commit the final transcript."
        case .pending:
            return "Preparing stable final text."
        case .committed:
            return "Final transcript is ready."
        case .failed:
            return "Final transcript failed to insert. Use recovery actions."
        }
    }

    private var performanceTitle: String {
        switch container.performanceBaselineState {
        case .idle:
            return "Performance Idle"
        case .evaluating:
            return "Performance Evaluating"
        case .healthy:
            return "Performance Healthy"
        case .warning:
            return "Performance Warning"
        case .critical:
            return "Performance Critical"
        }
    }

    private var performanceTone: StatusPill.Tone {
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

    private var performanceDescription: String {
        if let message = container.performanceStatusMessage, !message.isEmpty {
            return message
        }
        switch container.performanceBaselineState {
        case .idle:
            return "Run a dictation session to capture baseline metrics."
        case .evaluating:
            return "Sampling runtime CPU, memory, and latency."
        case .healthy:
            return "Performance baseline is within budget."
        case .warning:
            return "Performance drift detected. Review profile or settings."
        case .critical:
            return "Performance budget exceeded. Switch to Efficiency profile."
        }
    }

    private var performanceSummaryLine: String {
        let p50 = container.performanceFirstPartialP50Ms.map { "\($0)ms" } ?? "--"
        let p95 = container.performanceFirstPartialP95Ms.map { "\($0)ms" } ?? "--"
        let cpu = container.performanceLastCPUPercent.map { String(format: "%.1f%%", $0) } ?? "--"
        let memory = container.performanceLastMemoryMB.map { String(format: "%.0fMB", $0) } ?? "--"
        return "First partial p50: \(p50) · p95: \(p95) · CPU: \(cpu) · Memory: \(memory)"
    }

    private func highlightedTranscript(
        text: String,
        spans: [TranscriptConfidenceSpan]
    ) -> AttributedString {
        var attributed = AttributedString(text)
        guard container.confidenceHighlightingEnabled else { return attributed }

        for span in spans {
            let range = NSRange(location: span.location, length: span.length)
            guard let stringRange = Range(range, in: text) else { continue }
            guard
                let lowerBound = AttributedString.Index(stringRange.lowerBound, within: attributed),
                let upperBound = AttributedString.Index(stringRange.upperBound, within: attributed)
            else {
                continue
            }
            let attributedRange = lowerBound..<upperBound
            attributed[attributedRange].backgroundColor = .yellow.opacity(0.35)
            attributed[attributedRange].foregroundColor = .orange
            attributed[attributedRange].underlineStyle = .single
        }
        return attributed
    }
}

private enum TriggerControlMode: CaseIterable {
    case holdToTalk
    case pressTrigger

    var label: String {
        switch self {
        case .holdToTalk:
            return "Hold to Talk"
        case .pressTrigger:
            return "Press Trigger"
        }
    }
}
