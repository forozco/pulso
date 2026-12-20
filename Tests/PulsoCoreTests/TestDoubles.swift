import Foundation
@testable import PulsoCore

final class FakeIdleTime: IdleTimeProviding {
    var seconds: TimeInterval = 0
    func secondsSinceLastInput() -> TimeInterval { seconds }
}

final class FakeActivity: ActivitySimulating {
    private(set) var count = 0
    func simulateActivity() { count += 1 }
}

final class FakeSleep: SleepPreventing {
    private(set) var prevention: SleepPrevention?
    func setPrevention(_ prevention: SleepPrevention?) { self.prevention = prevention }
}

final class FakeAccessibility: AccessibilityPermissionProviding {
    var isGranted = true
    private(set) var requests = 0
    func requestIfNeeded() -> Bool { requests += 1; return isGranted }
    func openSystemSettings() {}
}

final class FakeLaunchAtLogin: LaunchAtLoginManaging {
    var isEnabled = false
    func setEnabled(_ enabled: Bool) throws { isEnabled = enabled }
}

final class InMemoryStore: PresenceStore {
    var stats: DailyStats?
    var endHour: Int?
    var mode: KeepMode?
    func loadStats() -> DailyStats? { stats }
    func saveStats(_ stats: DailyStats) { self.stats = stats }
}

/// Reloj controlable.
final class TestClock {
    var now: Date
    init(_ now: Date) { self.now = now }
    func advance(_ seconds: TimeInterval) { now = now.addingTimeInterval(seconds) }
}

extension Date {
    /// Fecha fija en el calendario local, para pruebas deterministas.
    static func at(_ year: Int, _ month: Int, _ day: Int, _ hour: Int, _ minute: Int = 0) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: hour, minute: minute))!
    }
}
