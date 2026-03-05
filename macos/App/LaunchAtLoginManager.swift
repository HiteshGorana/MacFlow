import Foundation
import Security
import ServiceManagement

final class LaunchAtLoginManager {
    func apply(enabled: Bool) {
        guard supportsLaunchAtLoginRegistration else {
            NSLog(
                "Flow launch-at-login update skipped: app is not team-signed for ServiceManagement registration."
            )
            return
        }

        let service = SMAppService.mainApp
        do {
            if enabled {
                try service.register()
            } else {
                try service.unregister()
            }
        } catch {
            NSLog("Flow launch-at-login update failed: %@", error.localizedDescription)
        }
    }

    private var supportsLaunchAtLoginRegistration: Bool {
        guard let signingInfo = currentSigningInfo() else {
            return false
        }
        guard let teamIdentifier = signingInfo[kSecCodeInfoTeamIdentifier as String] as? String else {
            return false
        }
        return !teamIdentifier.isEmpty
    }

    private func currentSigningInfo() -> [String: Any]? {
        var staticCodeRef: SecStaticCode?
        let codeStatus = SecStaticCodeCreateWithPath(
            Bundle.main.bundleURL as CFURL,
            SecCSFlags(),
            &staticCodeRef
        )
        guard codeStatus == errSecSuccess, let staticCodeRef else {
            return nil
        }

        var infoRef: CFDictionary?
        let infoStatus = SecCodeCopySigningInformation(
            staticCodeRef,
            SecCSFlags(rawValue: kSecCSSigningInformation),
            &infoRef
        )
        guard infoStatus == errSecSuccess, let infoRef else {
            return nil
        }

        return infoRef as? [String: Any]
    }
}
