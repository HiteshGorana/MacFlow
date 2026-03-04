import AppKit
import ApplicationServices
import Foundation

public final class NativeInsertionService:
    InsertionService,
    TextExpansionInsertionService,
    UndoableInsertionService,
    TargetedInsertionService,
    FallbackInsertionService
{
    private static let appSearchDirectories: [URL] = [
        URL(fileURLWithPath: "/Applications", isDirectory: true),
        URL(fileURLWithPath: "/System/Applications", isDirectory: true),
        URL(fileURLWithPath: "/System/Applications/Utilities", isDirectory: true),
        FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Applications", isDirectory: true),
    ]

    private static let dynamicallyDiscoveredBundleIDs: Set<String> = {
        loadInstalledBundleIDs()
    }()

    private static let pastePreferredBundleIDs: Set<String> = [
        "com.apple.terminal",
        "com.googlecode.iterm2",
        "dev.warp.warp-stable",
        "com.github.wez.wezterm",
        "net.kovidgoyal.kitty",
        "io.alacritty",
        "dev.zed.zed",
        "com.google.antigravity",
    ]

    public init() {}

    public func insert(text: String) throws {
        try insert(text: text, targetAppBundleId: nil)
    }

    public func insert(text: String, targetAppBundleId: String?) throws {
        guard !text.isEmpty else { return }
        let resolvedTargetBundleId = resolvedTargetBundleId(preferred: targetAppBundleId)

        if Self.prefersPasteInsertion(for: resolvedTargetBundleId) {
            try insertUsingFallback(text: text, targetAppBundleId: resolvedTargetBundleId)
            return
        }

        guard try insertViaFocusedElement(text, targetAppBundleId: resolvedTargetBundleId) else {
            throw FlowBootstrapError.insertionUnavailable
        }
    }

    public func insertUsingFallback(text: String, targetAppBundleId: String?) throws {
        guard !text.isEmpty else { return }

        try copyToClipboard(text: text)
        guard sendPasteShortcut(to: targetAppBundleId) else {
            throw FlowBootstrapError.fallbackInsertionUnavailable
        }
    }

    public func copyToClipboard(text: String) throws {
        guard !text.isEmpty else { return }
        let pasteboard = NSPasteboard.general
        _ = pasteboard.clearContents()
        guard pasteboard.setString(text, forType: .string) else {
            throw FlowBootstrapError.clipboardUnavailable
        }
    }

    public func undoLastInsertion(targetAppBundleId: String?) throws {
        guard sendShortcut(keyCode: 6, modifiers: .maskCommand, to: targetAppBundleId) else {
            throw FlowBootstrapError.insertionUnavailable
        }
    }

    public func replaceRecentlyTypedText(
        triggerLength: Int,
        boundaryText: String?,
        replacementText: String,
        targetAppBundleId: String?,
        allowFallback: Bool
    ) throws {
        let safeTriggerLength = max(0, triggerLength)
        let boundaryCharacters = boundaryText?.count ?? 0
        let deleteCount = safeTriggerLength + boundaryCharacters
        guard deleteCount > 0 else { return }

        let resolvedTargetBundleId = resolvedTargetBundleId(preferred: targetAppBundleId)
        guard sendDeleteKey(count: deleteCount, to: resolvedTargetBundleId) else {
            throw FlowBootstrapError.insertionUnavailable
        }

        let replacementPayload = replacementText + (boundaryText ?? "")
        do {
            try insert(text: replacementPayload, targetAppBundleId: resolvedTargetBundleId)
        } catch {
            guard allowFallback else { throw error }
            try insertUsingFallback(text: replacementPayload, targetAppBundleId: resolvedTargetBundleId)
        }
    }

    public static func prefersPasteInsertion(for targetAppBundleId: String?) -> Bool {
        guard let targetAppBundleId else { return false }
        let normalized = targetAppBundleId.lowercased()
        if isFlowBundleIdentifier(normalized) {
            return false
        }
        if pastePreferredBundleIDs.contains(normalized) {
            return true
        }
        if normalized.hasPrefix("dev.zed.") {
            return true
        }
        return dynamicallyDiscoveredBundleIDs.contains(normalized)
    }

    private func insertViaFocusedElement(_ text: String, targetAppBundleId: String?) throws -> Bool {
        guard let focusedElement = resolveFocusedElement(targetAppBundleId: targetAppBundleId) else {
            return false
        }

        // Preferred path: replace current selection with transcript text.
        let selectedStatus = AXUIElementSetAttributeValue(
            focusedElement,
            kAXSelectedTextAttribute as CFString,
            text as CFTypeRef
        )
        if selectedStatus == .success {
            return true
        }

        // Fallback AX path: rewrite value + selection range.
        var valueRef: CFTypeRef?
        let valueStatus = AXUIElementCopyAttributeValue(
            focusedElement,
            kAXValueAttribute as CFString,
            &valueRef
        )

        var selectedRangeRef: CFTypeRef?
        let rangeStatus = AXUIElementCopyAttributeValue(
            focusedElement,
            kAXSelectedTextRangeAttribute as CFString,
            &selectedRangeRef
        )

        guard valueStatus == .success,
            let currentValue = valueRef as? String,
            rangeStatus == .success,
            let selectedRangeRef,
            CFGetTypeID(selectedRangeRef) == AXValueGetTypeID()
        else {
            return false
        }

        let selectedRangeValue = unsafeDowncast(selectedRangeRef, to: AXValue.self)
        guard
            AXValueGetType(selectedRangeValue) == .cfRange
        else {
            return false
        }

        var selectedRange = CFRange()
        guard AXValueGetValue(selectedRangeValue, .cfRange, &selectedRange) else { return false }

        let nsValue = currentValue as NSString
        let safeLocation = max(0, min(selectedRange.location, nsValue.length))
        let safeLength = max(0, min(selectedRange.length, nsValue.length - safeLocation))
        let safeRange = NSRange(location: safeLocation, length: safeLength)

        let updated = nsValue.replacingCharacters(in: safeRange, with: text)
        let setValueStatus = AXUIElementSetAttributeValue(
            focusedElement,
            kAXValueAttribute as CFString,
            updated as CFTypeRef
        )
        guard setValueStatus == .success else { return false }

        var newCursorRange = CFRange(location: safeLocation + (text as NSString).length, length: 0)
        guard let newRangeValue = AXValueCreate(.cfRange, &newCursorRange) else { return true }

        _ = AXUIElementSetAttributeValue(
            focusedElement,
            kAXSelectedTextRangeAttribute as CFString,
            newRangeValue
        )

        return true
    }

    private func resolveFocusedElement(targetAppBundleId: String?) -> AXUIElement? {
        if let targetAppBundleId,
            let targetApp = NSRunningApplication.runningApplications(withBundleIdentifier: targetAppBundleId).first
        {
            let appElement = AXUIElementCreateApplication(pid_t(targetApp.processIdentifier))
            var appFocusedRef: CFTypeRef?
            let appFocusedStatus = AXUIElementCopyAttributeValue(
                appElement,
                kAXFocusedUIElementAttribute as CFString,
                &appFocusedRef
            )
            if appFocusedStatus == .success,
                let appFocusedRef,
                CFGetTypeID(appFocusedRef) == AXUIElementGetTypeID()
            {
                return unsafeDowncast(appFocusedRef, to: AXUIElement.self)
            }
        }

        let systemWide = AXUIElementCreateSystemWide()
        var focusedRef: CFTypeRef?
        let focusedStatus = AXUIElementCopyAttributeValue(
            systemWide,
            kAXFocusedUIElementAttribute as CFString,
            &focusedRef
        )
        guard focusedStatus == .success, let focusedRef, CFGetTypeID(focusedRef) == AXUIElementGetTypeID() else {
            return nil
        }
        return unsafeDowncast(focusedRef, to: AXUIElement.self)
    }

    private func sendPasteShortcut(to targetAppBundleId: String?) -> Bool {
        sendShortcut(keyCode: 9, modifiers: .maskCommand, to: targetAppBundleId)
    }

    private func sendDeleteKey(count: Int, to targetAppBundleId: String?) -> Bool {
        guard count > 0 else { return true }
        for _ in 0..<count {
            guard sendShortcut(keyCode: 51, modifiers: CGEventFlags(), to: targetAppBundleId) else {
                return false
            }
            usleep(1_000)
        }
        return true
    }

    private func resolvedTargetBundleId(preferred targetAppBundleId: String?) -> String? {
        if let targetAppBundleId, !targetAppBundleId.isEmpty {
            return targetAppBundleId
        }
        return NSWorkspace.shared.frontmostApplication?.bundleIdentifier
    }

    private static func isFlowBundleIdentifier(_ bundleId: String) -> Bool {
        let normalized = bundleId.lowercased()
        if let appBundleId = Bundle.main.bundleIdentifier?.lowercased(), normalized == appBundleId {
            return true
        }
        return normalized == "com.flowapp.dev"
    }

    private static func loadInstalledBundleIDs() -> Set<String> {
        let fileManager = FileManager.default
        var bundleIDs = Set<String>()

        for root in appSearchDirectories where fileManager.fileExists(atPath: root.path) {
            guard let enumerator = fileManager.enumerator(
                at: root,
                includingPropertiesForKeys: [.isDirectoryKey, .isPackageKey],
                options: [.skipsHiddenFiles, .skipsPackageDescendants]
            ) else {
                continue
            }

            for case let url as URL in enumerator {
                guard url.pathExtension.lowercased() == "app" else { continue }
                if let bundleId = Bundle(url: url)?.bundleIdentifier?.lowercased(), !bundleId.isEmpty {
                    bundleIDs.insert(bundleId)
                }
            }
        }

        return bundleIDs
    }

    private func sendShortcut(
        keyCode: CGKeyCode,
        modifiers: CGEventFlags,
        to targetAppBundleId: String?
    ) -> Bool {
        if let targetAppBundleId,
            let targetApp = NSRunningApplication.runningApplications(withBundleIdentifier: targetAppBundleId).first
        {
            if !targetApp.isActive {
                targetApp.activate(options: [])
                // Give activation a brief moment so shortcut events target the expected app.
                usleep(40_000)
            }
        }

        guard let source = CGEventSource(stateID: .combinedSessionState),
            let keyDown = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: true),
            let keyUp = CGEvent(keyboardEventSource: source, virtualKey: keyCode, keyDown: false)
        else {
            return false
        }

        keyDown.flags = modifiers
        keyUp.flags = modifiers
        keyDown.post(tap: .cghidEventTap)
        keyUp.post(tap: .cghidEventTap)
        return true
    }
}
