import Foundation
import ServiceManagement

/// Abrir al iniciar sesión mediante `SMAppService` (macOS 13+).
public struct LaunchAtLoginService: LaunchAtLoginManaging {
    public init() {}

    public var isEnabled: Bool { SMAppService.mainApp.status == .enabled }

    public func setEnabled(_ enabled: Bool) throws {
        if enabled {
            try SMAppService.mainApp.register()
        } else {
            try SMAppService.mainApp.unregister()
        }
    }
}
