import Foundation
import ServiceManagement

final class LaunchAtLoginManager {
    func apply(enabled: Bool) {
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
}
