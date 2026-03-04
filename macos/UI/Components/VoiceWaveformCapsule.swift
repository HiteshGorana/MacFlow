import SwiftUI

public struct VoiceWaveformCapsule: View {
    public enum Phase {
        case listening
        case finalizing
    }

    private let renderedBarCount = 40
    private let samples: [Double]
    private let phase: Phase

    private let waveformTint = Color.white.opacity(0.90)
    private let finalizingTint = Color(red: 0.66, green: 0.59, blue: 0.97)
    private let barColor = Color.white.opacity(0.96)

    public init(samples: [Double], phase: Phase) {
        self.samples = samples
        self.phase = phase
    }

    public var body: some View {
        let renderedSamples = renderedDisplaySamples
        let level = averageLevel(for: renderedSamples)

        ZStack {
            Capsule(style: .continuous)
                .fill(backgroundGradient)
                .overlay(
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.10), .clear],
                                startPoint: .top,
                                endPoint: .center
                            )
                        )
                )
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(Color.white.opacity(0.10), lineWidth: 0.8)
                )

            content(displaySamples: renderedSamples, averageLevel: level)
                .padding(.horizontal, 4)
                .padding(.vertical, 2)
        }
        .frame(width: 132, height: 30)
        .clipShape(Capsule(style: .continuous))
        .scaleEffect(phase == .listening ? 1 + (level * 0.012) : 1)
        .animation(.easeOut(duration: 0.14), value: level)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private func content(displaySamples: [Double], averageLevel: Double) -> some View {
        switch phase {
        case .listening:
            waveformBars(displaySamples: displaySamples, averageLevel: averageLevel)
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        case .finalizing:
            TimelineView(.periodic(from: .now, by: 1.0 / 12.0)) { timeline in
                HStack(spacing: 6) {
                    HStack(spacing: 1.8) {
                        ForEach(0..<14, id: \.self) { index in
                            Circle()
                                .fill(Color.white)
                                .frame(width: 2.2, height: 2.2)
                                .opacity(finalizingDotOpacity(index: index, time: timeline.date))
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    ProgressView()
                        .controlSize(.mini)
                        .tint(finalizingTint)
                        .scaleEffect(0.82)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            }
        }
    }

    private func waveformBars(displaySamples: [Double], averageLevel: Double) -> some View {
        ZStack {
            Capsule(style: .continuous)
                .fill(waveformTint.opacity(0.10 + (averageLevel * 0.10)))
                .blur(radius: 3.8)
                .frame(height: 5 + (averageLevel * 6))

            HStack(alignment: .center, spacing: 0.7) {
                ForEach(Array(displaySamples.enumerated()), id: \.offset) { index, sample in
                    RoundedRectangle(cornerRadius: 1.2, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [barColor.opacity(0.84), barColor],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(width: 2.2, height: barHeight(sample: sample, index: index, count: displaySamples.count))
                }
            }
        }
        .animation(.interactiveSpring(response: 0.20, dampingFraction: 0.84), value: displaySamples)
    }

    private var backgroundGradient: LinearGradient {
        switch phase {
        case .listening:
            return LinearGradient(
                colors: [
                    Color(white: 0.02),
                    Color(white: 0.05),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .finalizing:
            return LinearGradient(
                colors: [
                    Color(white: 0.02),
                    Color(white: 0.05),
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var renderedDisplaySamples: [Double] {
        if samples.isEmpty {
            return Array(repeating: 0.1, count: renderedBarCount)
        }

        let normalized = samples.map { min(max($0, 0.1), 1) }
        guard normalized.count != renderedBarCount else { return normalized }

        guard normalized.count > 1 else {
            return Array(repeating: normalized.first ?? 0.1, count: renderedBarCount)
        }

        var rendered: [Double] = []
        rendered.reserveCapacity(renderedBarCount)
        for index in 0..<renderedBarCount {
            let progress = Double(index) / Double(max(1, renderedBarCount - 1))
            let sourcePosition = progress * Double(normalized.count - 1)
            let lowerIndex = Int(floor(sourcePosition))
            let upperIndex = Int(ceil(sourcePosition))
            if lowerIndex == upperIndex {
                rendered.append(normalized[lowerIndex])
            } else {
                let fraction = sourcePosition - Double(lowerIndex)
                let interpolated = normalized[lowerIndex] + ((normalized[upperIndex] - normalized[lowerIndex]) * fraction)
                rendered.append(interpolated)
            }
        }
        return rendered
    }

    private func averageLevel(for displaySamples: [Double]) -> Double {
        guard !displaySamples.isEmpty else { return 0 }
        return displaySamples.reduce(0, +) / Double(displaySamples.count)
    }

    private func barHeight(sample: Double, index: Int, count: Int) -> CGFloat {
        let centerIndex = Double(max(1, count - 1)) / 2
        let distanceFromCenter = abs(Double(index) - centerIndex)
        let centerBias = 1 - (distanceFromCenter / max(1, centerIndex))
        let amplitude = (0.54 + (centerBias * 0.90)) * pow(sample, 0.94)
        return CGFloat(3 + (amplitude * 8))
    }

    private func finalizingDotOpacity(index: Int, time: Date) -> Double {
        let cycle = Int(time.timeIntervalSinceReferenceDate * 8) % 14
        if cycle == index {
            return 0.92
        }
        let distance = min(abs(cycle - index), 14 - abs(cycle - index))
        switch distance {
        case 0:
            return 0.92
        case 1:
            return 0.62
        case 2:
            return 0.40
        default:
            return 0.22
        }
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
