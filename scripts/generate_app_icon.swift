import AppKit
import Foundation

func drawIcon(size: CGFloat) -> NSImage {
    let image = NSImage(size: NSSize(width: size, height: size))
    image.lockFocus()
    defer { image.unlockFocus() }

    NSColor.clear.setFill()
    NSRect(origin: .zero, size: NSSize(width: size, height: size)).fill()

    let inset = size * 0.07
    let baseRect = NSRect(x: inset, y: inset, width: size - (inset * 2), height: size - (inset * 2))
    let corner = size * 0.23
    let basePath = NSBezierPath(roundedRect: baseRect, xRadius: corner, yRadius: corner)

    NSGraphicsContext.current?.saveGraphicsState()
    basePath.addClip()

    NSColor(calibratedWhite: 0.985, alpha: 1).setFill()
    basePath.fill()

    if let topSheen = NSGradient(
        colorsAndLocations:
        (NSColor(calibratedWhite: 1, alpha: 0.35), 0.0),
        (NSColor(calibratedWhite: 1, alpha: 0.0), 1.0)
    ) {
        let sheenRect = NSRect(x: baseRect.minX, y: baseRect.midY, width: baseRect.width, height: baseRect.height * 0.55)
        topSheen.draw(in: sheenRect, angle: 90)
    }

    // Waveform bars.
    let bars = 17
    let barWidth = baseRect.width * 0.028
    let gap = baseRect.width * 0.014
    let totalWidth = (CGFloat(bars) * barWidth) + (CGFloat(bars - 1) * gap)
    let startX = baseRect.midX - (totalWidth / 2)
    let minBar = baseRect.height * 0.14
    let maxBar = baseRect.height * 0.46
    let center = Double(bars - 1) / 2.0

    NSColor(calibratedWhite: 0.13, alpha: 1).setFill()
    for index in 0..<bars {
        let distance = abs(Double(index) - center) / max(1.0, center)
        let heightFactor = max(0.23, 1.0 - (distance * 0.82))
        let barHeight = minBar + ((maxBar - minBar) * CGFloat(heightFactor))
        let x = startX + (CGFloat(index) * (barWidth + gap))
        let y = baseRect.midY - (barHeight / 2)
        let barRect = NSRect(x: x, y: y, width: barWidth, height: barHeight)
        let barPath = NSBezierPath(roundedRect: barRect, xRadius: barWidth / 2, yRadius: barWidth / 2)
        barPath.fill()
    }

    NSGraphicsContext.current?.restoreGraphicsState()

    NSColor(calibratedWhite: 0.70, alpha: 0.35).setStroke()
    basePath.lineWidth = max(2.0, size * 0.008)
    basePath.stroke()

    return image
}

func writePNG(image: NSImage, to url: URL) throws {
    guard let tiff = image.tiffRepresentation else {
        throw NSError(domain: "FlowIcon", code: 1, userInfo: [NSLocalizedDescriptionKey: "TIFF conversion failed"])
    }
    guard let bitmap = NSBitmapImageRep(data: tiff) else {
        throw NSError(domain: "FlowIcon", code: 2, userInfo: [NSLocalizedDescriptionKey: "Bitmap conversion failed"])
    }
    guard let png = bitmap.representation(using: .png, properties: [:]) else {
        throw NSError(domain: "FlowIcon", code: 3, userInfo: [NSLocalizedDescriptionKey: "PNG conversion failed"])
    }
    try png.write(to: url, options: .atomic)
}

let arguments = CommandLine.arguments
guard arguments.count >= 2 else {
    fputs("Usage: swift scripts/generate_app_icon.swift <output_png_path>\n", stderr)
    exit(1)
}

let outputURL = URL(fileURLWithPath: arguments[1])
let outputDirectory = outputURL.deletingLastPathComponent()
try FileManager.default.createDirectory(at: outputDirectory, withIntermediateDirectories: true)

let icon = drawIcon(size: 1024)
try writePNG(image: icon, to: outputURL)
print("Generated \(outputURL.path)")
