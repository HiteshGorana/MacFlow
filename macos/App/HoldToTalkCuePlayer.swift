import AppKit
import Foundation

@MainActor
final class HoldToTalkCuePlayer {
    private let startCue: NSSound?
    private let stopCue: NSSound?

    init() {
        startCue = Self.loadSystemSound(named: "Pop", volume: 0.58)
        stopCue = Self.loadSystemSound(named: "Tink", volume: 0.44)
    }

    func playStartCue() {
        play(startCue)
    }

    func playStopCue() {
        play(stopCue)
    }

    private func play(_ sound: NSSound?) {
        guard let sound else { return }
        sound.stop()
        sound.play()
    }

    private static func loadSystemSound(named name: String, volume: Float) -> NSSound? {
        let url = URL(fileURLWithPath: "/System/Library/Sounds/\(name).aiff")
        guard let sound = NSSound(contentsOf: url, byReference: true) else { return nil }
        sound.volume = volume
        return sound
    }
}
