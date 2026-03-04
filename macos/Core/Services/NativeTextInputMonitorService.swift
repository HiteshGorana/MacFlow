import AppKit
import ApplicationServices
import Foundation

public final class NativeTextInputMonitorService: TextInputMonitorService {
    public var textInputEventHandler: ((TextInputEvent) -> Void)?

    public var isMonitoring: Bool {
        monitorToken != nil || startPending
    }

    private var monitorToken: Any?
    private var startPending = false
    private var deferredStartWorkItem: DispatchWorkItem?
    private let timestampProvider: () -> Int64

    public init(
        timestampProvider: @escaping () -> Int64 = {
            Int64(Date().timeIntervalSince1970 * 1000)
        }
    ) {
        self.timestampProvider = timestampProvider
    }

    public func startMonitoring() throws {
        guard monitorToken == nil, !startPending else { return }

        guard CGPreflightListenEventAccess() else {
            throw FlowBootstrapError.startUnavailable
        }

        startPending = true
        let workItem = DispatchWorkItem { [weak self] in
            self?.installGlobalMonitorIfNeeded()
        }
        deferredStartWorkItem = workItem
        DispatchQueue.main.async(execute: workItem)
    }

    public func stopMonitoring() {
        deferredStartWorkItem?.cancel()
        deferredStartWorkItem = nil
        startPending = false

        guard let monitorToken else { return }
        NSEvent.removeMonitor(monitorToken)
        self.monitorToken = nil
    }

    private func installGlobalMonitorIfNeeded() {
        guard monitorToken == nil else {
            deferredStartWorkItem = nil
            startPending = false
            return
        }
        guard CGPreflightListenEventAccess() else {
            deferredStartWorkItem = nil
            startPending = false
            return
        }

        monitorToken = NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            guard let self else { return }
            // Ignore command/control combinations; those are usually shortcuts.
            if event.modifierFlags.contains(.command) || event.modifierFlags.contains(.control) {
                return
            }

            let characters = event.characters ?? ""
            let targetBundleId = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
            let payload = TextInputEvent(
                characters: characters,
                keyCode: event.keyCode,
                targetAppBundleId: targetBundleId,
                timestampMs: self.timestampProvider()
            )
            self.textInputEventHandler?(payload)
        }

        deferredStartWorkItem = nil
        startPending = false
    }
}
