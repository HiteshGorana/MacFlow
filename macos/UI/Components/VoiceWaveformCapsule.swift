import SwiftUI

public struct VoiceWaveformCapsule: View {
    public enum Phase {
        case listening
        case finalizing
    }

    private let samples: [Double]
    private let phase: Phase
    private let barColor = Color.white.opacity(0.96)
    private let glowColor = Color(red: 0.56, green: 0.68, blue: 1.0)
    private let progressTint = Color(red: 0.50, green: 0.44, blue: 0.82)

    public init(samples: [Double], phase: Phase) {
        self.samples = samples
        self.phase = phase
    }

    public var body: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [Color(white: 0.03), Color(white: 0.07)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.09), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.65)
                )
            content
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
        }
        .frame(width: 202, height: 58)
        .shadow(color: .black.opacity(0.42), radius: 16, x: 0, y: 8)
        .scaleEffect(phase == .listening ? 1 + (averageLevel * 0.02) : 1)
        .animation(.easeOut(duration: 0.14), value: averageLevel)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private var content: some View {
        switch phase {
        case .listening:
            waveformBars
                .frame(maxWidth: .infinity, alignment: .center)
        case .finalizing:
            TimelineView(.animation) { timeline in
                let now = timeline.date.timeIntervalSinceReferenceDate
                HStack(spacing: 14) {
                    HStack(spacing: 4) {
                        ForEach(0..<10, id: \.self) { index in
                            Circle()
                                .fill(Color.white)
                                .frame(width: 3, height: 3)
                                .opacity(finalizingDotOpacity(index: index, time: now))
                        }
                    }
                    .frame(height: 12)
                    .drawingGroup(opaque: false)
                    ProgressView()
                        .controlSize(.small)
                        .tint(progressTint)
                }
                .frame(maxWidth: .infinity, alignment: .center)
            }
        }
    }

    private var waveformBars: some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(glowColor.opacity(0.12 + (averageLevel * 0.24)))
                .blur(radius: 5)
                .frame(height: 16 + (averageLevel * 12))

            HStack(alignment: .center, spacing: 4) {
                ForEach(Array(displaySamples.enumerated()), id: \.offset) { index, sample in
                    RoundedRectangle(cornerRadius: 2, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [barColor.opacity(0.86), barColor],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: 6, height: barHeight(sample: sample, index: index, count: displaySamples.count))
                }
            }
        }
        .animation(.interactiveSpring(response: 0.18, dampingFraction: 0.80), value: displaySamples)
    }

    private var displaySamples: [Double] {
        if samples.isEmpty {
            return Array(repeating: 0.1, count: 11)
        }
        return samples.map { min(max($0, 0.1), 1) }
    }

    private var averageLevel: Double {
        guard !displaySamples.isEmpty else { return 0 }
        return displaySamples.reduce(0, +) / Double(displaySamples.count)
    }

    private func barHeight(sample: Double, index: Int, count: Int) -> CGFloat {
        let centerIndex = Double(max(1, count - 1)) / 2
        let distanceFromCenter = abs(Double(index) - centerIndex)
        let centerBias = 1 - (distanceFromCenter / max(1, centerIndex))
        let amplitude = (0.66 + (centerBias * 0.62)) * pow(sample, 0.92)
        return CGFloat(7 + (amplitude * 24))
    }

    private func finalizingDotOpacity(index: Int, time: TimeInterval) -> Double {
        let phaseOffset = (time * 8.0) - (Double(index) * 0.52)
        let wave = (sin(phaseOffset) + 1) / 2
        return 0.22 + (wave * 0.72)
    }

    private var accessibilityLabel: String {
        switch phase {
        case .listening:
            return "Live dictation waveform"
        case .finalizing:
            return "Finalizing transcript"
        }
    }

    private var accessibilityValue: String {
        switch phase {
        case .listening:
            return "Listening"
        case .finalizing:
            return "Processing"
        }
    }
}
