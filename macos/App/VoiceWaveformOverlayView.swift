import FlowCore
import FlowUI
import SwiftUI

struct VoiceWaveformOverlayView: View {
    @EnvironmentObject private var container: AppContainer

    var body: some View {
        VoiceWaveformCapsule(
            samples: container.waveformSamples,
            phase: phase
        )
        .padding(4)
        .allowsHitTesting(false)
        .background(Color.clear)
        .accessibilityIdentifier("voice-waveform-overlay")
    }

    private var phase: VoiceWaveformCapsule.Phase {
        container.isHoldToTalkFinalizingWaveformVisible ? .finalizing : .listening
    }
}
