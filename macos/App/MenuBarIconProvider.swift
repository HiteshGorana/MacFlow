import AppKit

@MainActor
enum MenuBarIconProvider {
    private static let iconSize = NSSize(width: 18, height: 18)
    private static var cachedIdleIcon: NSImage?
    private static var cachedListeningIcons: [String: NSImage] = [:]
    private static let listeningColor = NSColor(calibratedRed: 0.18, green: 0.86, blue: 0.74, alpha: 1)

    static func statusImage(
        isListening: Bool,
        activityLevel: Double,
        timestamp: TimeInterval
    ) -> NSImage? {
        if isListening {
            let clampedActivity = min(max(activityLevel, 0), 1)
            let activityBucket = Int((clampedActivity * 7).rounded())
            let phaseBucket = Int((timestamp * 12).truncatingRemainder(dividingBy: 8))
            let cacheKey = "\(activityBucket)-\(phaseBucket)"
            if let cached = cachedListeningIcons[cacheKey] {
                return cached
            }

            let icon = waveformImage(
                isListening: true,
                activityLevel: clampedActivity,
                phaseBucket: phaseBucket
            )
            if let icon {
                cachedListeningIcons[cacheKey] = icon
            }
            return icon
        }

        if let cachedIdleIcon {
            return cachedIdleIcon
        }

        let icon = waveformImage(
            isListening: false,
            activityLevel: 0,
            phaseBucket: 0
        )
        cachedIdleIcon = icon
        return icon
    }

    private static func waveformImage(
        isListening: Bool,
        activityLevel: Double,
        phaseBucket: Int
    ) -> NSImage? {
        let image = NSImage(size: iconSize)
        image.lockFocus()
        defer { image.unlockFocus() }

        NSColor.clear.setFill()
        NSRect(origin: .zero, size: iconSize).fill()

        let bars = 11
        let barWidth: CGFloat = 1.5
        let gap: CGFloat = 0.9
        let totalWidth = (CGFloat(bars) * barWidth) + (CGFloat(bars - 1) * gap)
        let startX = (iconSize.width - totalWidth) / 2
        let minHeight: CGFloat = isListening ? 3.8 : 3.4
        let maxHeight: CGFloat = isListening ? 12.2 : 10.4
        let center = Double(bars - 1) / 2.0

        let barColor: NSColor = isListening ? listeningColor : .black
        barColor.setFill()
        for index in 0..<bars {
            let distance = abs(Double(index) - center) / max(1.0, center)
            var profile = max(0.25, 1.0 - (distance * (isListening ? 0.78 : 0.88)))
            if isListening {
                // Adds subtle wave motion during active dictation.
                let animatedEnergy = max(0.18, activityLevel)
                let oscillation = sin((Double(index) * 0.92) + (Double(phaseBucket) * 0.88)) * 0.23 * animatedEnergy
                profile = max(0.18, min(1.0, profile + oscillation))
            }
            let barHeight = minHeight + ((maxHeight - minHeight) * CGFloat(profile))
            let x = startX + (CGFloat(index) * (barWidth + gap))
            let y = (iconSize.height - barHeight) / 2
            let rect = NSRect(x: x, y: y, width: barWidth, height: barHeight)
            let path = NSBezierPath(roundedRect: rect, xRadius: barWidth / 2, yRadius: barWidth / 2)
            path.fill()
        }

        image.isTemplate = !isListening
        return image
    }
}
