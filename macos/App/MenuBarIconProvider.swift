import AppKit

@MainActor
enum MenuBarIconProvider {
    private static let iconSize = NSSize(width: 18, height: 18)
    private static var cachedIdleIcon: NSImage?
    private static var cachedListeningIcon: NSImage?

    static func statusImage(isListening: Bool) -> NSImage? {
        if isListening {
            if let cachedListeningIcon {
                return cachedListeningIcon
            }
            let icon = waveformTemplateImage(isListening: true)
            cachedListeningIcon = icon
            return icon
        }

        if let cachedIdleIcon {
            return cachedIdleIcon
        }

        let icon = waveformTemplateImage(isListening: false)
        cachedIdleIcon = icon
        return icon
    }

    private static func waveformTemplateImage(isListening: Bool) -> NSImage? {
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
        let minHeight: CGFloat = isListening ? 4.0 : 3.4
        let maxHeight: CGFloat = isListening ? 12.2 : 10.4
        let center = Double(bars - 1) / 2.0

        NSColor.black.setFill()
        for index in 0..<bars {
            let distance = abs(Double(index) - center) / max(1.0, center)
            let profile = max(0.25, 1.0 - (distance * (isListening ? 0.78 : 0.88)))
            let barHeight = minHeight + ((maxHeight - minHeight) * CGFloat(profile))
            let x = startX + (CGFloat(index) * (barWidth + gap))
            let y = (iconSize.height - barHeight) / 2
            let rect = NSRect(x: x, y: y, width: barWidth, height: barHeight)
            let path = NSBezierPath(roundedRect: rect, xRadius: barWidth / 2, yRadius: barWidth / 2)
            path.fill()
        }

        image.isTemplate = true
        return image
    }
}
