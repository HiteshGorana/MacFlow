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
        if !panel.isVisible {
            panel.alphaValue = 0
            panel.orderFrontRegardless()
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.12
                panel.animator().alphaValue = 1
            }
        } else {
            panel.orderFrontRegardless()
        }
    }

    private func hide() {
        guard let panel, panel.isVisible else { return }
        NSAnimationContext.runAnimationGroup(
            { context in
                context.duration = 0.10
                panel.animator().alphaValue = 0
            },
            completionHandler: { [weak panel] in
                DispatchQueue.main.async {
                    panel?.orderOut(nil)
                    panel?.alphaValue = 1
                }
            }
        )
    }

    private func makePanel(container: AppContainer) -> NSPanel {
        let panel = NSPanel(
            contentRect: NSRect(x: 0, y: 0, width: 132, height: 30),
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
        let hostingView = NSHostingView(rootView: rootView)
        hostingView.wantsLayer = true
        hostingView.layer?.backgroundColor = NSColor.clear.cgColor
        hostingView.layer?.cornerRadius = panel.frame.height / 2
        hostingView.layer?.masksToBounds = true
        panel.contentView = hostingView
        panel.contentView?.wantsLayer = true
        panel.contentView?.layer?.backgroundColor = NSColor.clear.cgColor
        panel.contentView?.layer?.cornerRadius = panel.frame.height / 2
        panel.contentView?.layer?.masksToBounds = true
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
        let y = visibleFrame.minY + 76
        panel.setFrameOrigin(NSPoint(x: round(x), y: round(y)))
    }
}
