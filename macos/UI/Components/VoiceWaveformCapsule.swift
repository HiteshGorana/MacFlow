import SwiftUI

public struct VoiceWaveformCapsule: View {
    public enum Phase {
        case listening
        case finalizing
    }

    private let renderedBarCount = 12
    private let capsuleWidth: CGFloat = 132
    private let capsuleHeight: CGFloat = 30
    private let waveformBarSpacing: CGFloat = 1.4
    private let waveformWidthRatio: CGFloat = 0.72
    private let samples: [Double]
    private let phase: Phase

    private let listeningBarTint = Color.white
    private let finalizingBarTint = Color(red: 0.72, green: 0.67, blue: 0.99)

    public init(samples: [Double], phase: Phase) {
        self.samples = samples
        self.phase = phase
    }

    public var body: some View {
        let renderedSamples = renderedDisplaySamples
        let level = averageLevel(for: renderedSamples)

        ZStack {
            Capsule(style: .continuous)
                .fill(backgroundGradient(level: level))
                .overlay(
                    Capsule(style: .continuous)
                        .stroke(borderColor, lineWidth: 0.8)
                )

            content(displaySamples: renderedSamples)
                .padding(.horizontal, 5)
                .padding(.vertical, 6)
        }
        .frame(width: capsuleWidth, height: capsuleHeight)
        .clipShape(Capsule(style: .continuous))
        .shadow(color: Color.black.opacity(0.18), radius: 7, x: 0, y: 3)
        .scaleEffect(phase == .listening ? 1 + (level * 0.006) : 1)
        .animation(.easeOut(duration: 0.10), value: level)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityValue(accessibilityValue)
    }

    @ViewBuilder
    private func content(displaySamples: [Double]) -> some View {
        switch phase {
        case .listening:
            TimelineView(.periodic(from: .now, by: 1.0 / 30.0)) { timeline in
                listeningWaveform(displaySamples: displaySamples, time: timeline.date)
            }
        case .finalizing:
            TimelineView(.periodic(from: .now, by: 1.0 / 14.0)) { timeline in
                finalizingWaveform(time: timeline.date)
            }
        }
    }

    private func waveformBars(displaySamples: [Double], averageLevel: Double, tint: Color) -> some View {
        GeometryReader { proxy in
            let count = max(1, displaySamples.count)
            let totalSpacing = waveformBarSpacing * CGFloat(max(0, count - 1))
            let waveWidth = max(0, proxy.size.width * waveformWidthRatio)
            let availableWidth = max(0, waveWidth - totalSpacing)
            let barWidth = max(1.25, availableWidth / CGFloat(count))

            HStack(alignment: .center, spacing: waveformBarSpacing) {
                ForEach(Array(displaySamples.enumerated()), id: \.offset) { index, sample in
                    let opacity = barOpacity(sample: sample, index: index, count: displaySamples.count)
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [
                                    tint.opacity(max(0.20, opacity * 0.68)),
                                    tint.opacity(opacity)
                                ],
                                startPoint: .bottom,
                                endPoint: .top
                            )
                        )
                        .frame(
                            width: barWidth,
                            height: barHeight(sample: sample, index: index, count: displaySamples.count)
                        )
                }
            }
            .frame(width: waveWidth, height: proxy.size.height, alignment: .center)
            .frame(width: proxy.size.width, height: proxy.size.height, alignment: .center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .opacity(0.88 + (averageLevel * 0.05))
        .animation(.easeOut(duration: 0.06), value: displaySamples)
    }

    private func listeningWaveform(displaySamples: [Double], time: Date) -> some View {
        let animatedSamples = animatedListeningDisplaySamples(baseSamples: displaySamples, time: time)
        return waveformBars(
            displaySamples: animatedSamples,
            averageLevel: averageLevel(for: animatedSamples),
            tint: listeningBarTint
        )
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private func finalizingWaveform(time: Date) -> some View {
        HStack(spacing: 6) {
            ProgressView()
                .controlSize(.mini)
                .tint(finalizingBarTint.opacity(0.95))
                .scaleEffect(0.90)

            Text("Processing")
                .font(.system(size: 8.5, weight: .semibold, design: .rounded))
                .foregroundStyle(finalizingBarTint.opacity(0.92))
                .lineLimit(1)

            Capsule(style: .continuous)
                .fill(finalizingBarTint.opacity(0.16))
                .frame(width: 34, height: 4)
                .overlay(alignment: .leading) {
                    Capsule(style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [finalizingBarTint.opacity(0.25), finalizingBarTint.opacity(0.90)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: loadingRailWidth(for: time))
                }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
    }

    private func backgroundGradient(level: Double) -> LinearGradient {
        let topLift = min(0.06, level * 0.05)
        switch phase {
        case .listening:
            return LinearGradient(
                colors: [
                    Color(red: 0.10 + topLift, green: 0.11 + (topLift * 0.8), blue: 0.16 + (topLift * 0.5)),
                    Color(red: 0.04, green: 0.05, blue: 0.08)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        case .finalizing:
            return LinearGradient(
                colors: [
                    Color(red: 0.14 + topLift, green: 0.11 + (topLift * 0.7), blue: 0.22 + (topLift * 0.7)),
                    Color(red: 0.06, green: 0.05, blue: 0.12)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }

    private var borderColor: Color {
        switch phase {
        case .listening:
            return Color.white.opacity(0.12)
        case .finalizing:
            return Color(red: 0.76, green: 0.71, blue: 0.98).opacity(0.34)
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
        let amplitude = (0.40 + (centerBias * 0.60)) * pow(sample, 0.92)
        return CGFloat(2.0 + (amplitude * 8.2))
    }

    private func barOpacity(sample: Double, index: Int, count: Int) -> Double {
        let centerIndex = Double(max(1, count - 1)) / 2
        let centerDistance = abs(Double(index) - centerIndex)
        let centerFactor = 1 - (centerDistance / max(1, centerIndex))
        return min(0.92, 0.24 + (pow(sample, 0.84) * 0.48) + (centerFactor * 0.14))
    }

    private func animatedListeningDisplaySamples(baseSamples: [Double], time: Date) -> [Double] {
        guard !baseSamples.isEmpty else { return baseSamples }

        let t = time.timeIntervalSinceReferenceDate
        let centerIndex = Double(max(1, baseSamples.count - 1)) / 2
        let breathingFloor = 0.10 + ((sin(t * 2.2) * 0.5 + 0.5) * 0.010)

        return baseSamples.enumerated().map { index, sample in
            let centerDistance = abs(Double(index) - centerIndex)
            let centerWeight = 1 - (centerDistance / max(1, centerIndex))
            let ripple = sin((t * 8.8) + (Double(index) * 0.40)) * 0.012 * centerWeight
            let shimmer = sin((t * 12.6) + (Double(index) * 0.92)) * 0.0028
            let motionFloor = breathingFloor + (centerWeight * 0.008)
            let mixed = sample + ripple + shimmer
            let responsive = (sample * 0.82) + (mixed * 0.18)
            return min(1, max(motionFloor, responsive))
        }
    }

    private func loadingRailWidth(for time: Date) -> CGFloat {
        let t = time.timeIntervalSinceReferenceDate
        let progress = (sin(t * 3.0) * 0.5) + 0.5
        let minWidth: CGFloat = 8
        let maxWidth: CGFloat = 32
        return minWidth + (CGFloat(progress) * (maxWidth - minWidth))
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
