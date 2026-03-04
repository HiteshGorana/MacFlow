import AppKit
import FlowCore
import SwiftUI

@MainActor
final class VoiceWaveformOverlayController {
    private weak var container: AppContainer?
    private var panel: NSPanel?

    init(container: AppContainer) {
        self.container = container
    }

    func setVisible(_ isVisible: Bool) {
        if isVisible {
            show()
        } else {
            hide()
        }
    }

    private func show() {
        guard let container else { return }

        if panel == nil {
            panel = makePanel(container: container)
        }

        guard let panel else { return }
        position(panel: panel)
        panel.orderFrontRegardless()
    }

    private func hide() {
        panel?.orderOut(nil)
    }

    private func makePanel(container: AppContainer) -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 206, height: 66),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.isReleasedWhenClosed = false
        panel.backgroundColor = .clear
        panel.isOpaque = false
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.ignoresMouseEvents = true
        panel.level = .statusBar
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .ignoresCycle]
        panel.becomesKeyOnlyIfNeeded = false
        panel.isMovable = false

        let rootView = VoiceWaveformOverlayView()
            .environmentObject(container)
        panel.contentView = NSHostingView(rootView: rootView)
        return panel
    }

    private func position(panel: NSPanel) {
        let mouseLocation = NSEvent.mouseLocation
        let targetScreen = NSScreen.screens.first { NSMouseInRect(mouseLocation, $0.frame, false) }
            ?? NSScreen.main
            ?? NSScreen.screens.first

        guard let targetScreen else { return }
        let visibleFrame = targetScreen.visibleFrame
        let x = visibleFrame.midX - (panel.frame.width / 2)
        let y = visibleFrame.minY + 78
        panel.setFrameOrigin(NSPoint(x: round(x), y: round(y)))
    }
}
