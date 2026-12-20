import Foundation

/// Agrupa los adaptadores del sistema que necesita `PresenceController`.
/// La app usa `.live`; las pruebas construyen uno con dobles.
public struct PresenceDependencies {
    public var idleTime: IdleTimeProviding
    public var activity: ActivitySimulating
    public var sleep: SleepPreventing
    public var accessibility: AccessibilityPermissionProviding
    public var launchAtLogin: LaunchAtLoginManaging
    public var store: PresenceStore
    public var clock: () -> Date

    public init(
        idleTime: IdleTimeProviding,
        activity: ActivitySimulating,
        sleep: SleepPreventing,
        accessibility: AccessibilityPermissionProviding,
        launchAtLogin: LaunchAtLoginManaging,
        store: PresenceStore,
        clock: @escaping () -> Date = Date.init
    ) {
        self.idleTime = idleTime
        self.activity = activity
        self.sleep = sleep
        self.accessibility = accessibility
        self.launchAtLogin = launchAtLogin
        self.store = store
        self.clock = clock
    }

    /// Implementaciones reales de macOS.
    public static var live: PresenceDependencies {
        PresenceDependencies(
            idleTime: SystemIdleTimeProvider(),
            activity: CursorNudger(),
            sleep: PowerAssertion(),
            accessibility: SystemAccessibilityPermission(),
            launchAtLogin: LaunchAtLoginService(),
            store: UserDefaultsPresenceStore()
        )
    }
}
