import AppKit
import ApplicationServices
import Combine
import IOKit.pwr_mgt
import ServiceManagement

/// Cuánto tiempo mantenerte activo.
enum KeepDuration: Hashable, CaseIterable, Identifiable {
    case forever, oneHour, twoHours, fourHours, untilEndOfDay

    var id: Self { self }
}

/// El motor: mientras está activo, si llevas un rato sin tocar nada,
/// mueve el cursor 1 px (ida y vuelta) para que Teams y compañía no te pongan "Ausente".
/// También evita que la pantalla se duerma.
final class Keeper: ObservableObject {
    // MARK: Estado publicado
    @Published private(set) var isActive = false
    @Published private(set) var duration: KeepDuration = .forever
    @Published private(set) var endsAt: Date?
    @Published private(set) var nudgesToday = 0
    @Published private(set) var activeSecondsToday: TimeInterval = 0
    @Published private(set) var hasAccessibility = AXIsProcessTrusted()
    @Published private(set) var launchAtLogin = SMAppService.mainApp.status == .enabled
    @Published private(set) var now = Date()
    @Published var endHour: Int {
        didSet { defaults.set(endHour, forKey: Keys.endHour) }
    }

    // MARK: Ajustes
    /// Segundos sin actividad antes de dar un "toque". Teams pone Ausente a los 5 min.
    let idleThreshold: TimeInterval = 60
    /// Separación mínima entre toques.
    let minGapBetweenNudges: TimeInterval = 50

    // MARK: Interno
    private let defaults = UserDefaults.standard
    private var timer: Timer?
    private var assertionID: IOPMAssertionID = 0
    private var lastNudge = Date.distantPast
    private var lastTick = Date()

    private enum Keys {
        static let day = "stats.day"
        static let nudges = "stats.nudges"
        static let seconds = "stats.seconds"
        static let endHour = "settings.endHour"
    }

    init() {
        let storedHour = defaults.object(forKey: Keys.endHour) as? Int
        endHour = storedHour ?? 18
        loadStats()

        let t = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.tick() }
        t.tolerance = 0.2
        RunLoop.main.add(t, forMode: .common)
        timer = t

        // Igual que el original: arranca ya activo.
        start(.forever)
    }

    // MARK: Acciones

    func toggle() {
        isActive ? pause() : start(duration == .untilEndOfDay && !endOfDayAvailable ? .forever : duration)
    }

    func start(_ d: KeepDuration) {
        duration = d
        endsAt = Self.endDate(for: d, from: Date(), endHour: endHour)
        lastTick = Date()
        if !isActive {
            isActive = true
            holdDisplayAwake(true)
        }
        if !AXIsProcessTrusted() { requestAccessibility() }
    }

    func pause() {
        guard isActive else { return }
        isActive = false
        endsAt = nil
        holdDisplayAwake(false)
    }

    func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            NSLog("Pulso: no se pudo cambiar el inicio de sesión: \(error)")
        }
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    func requestAccessibility() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        hasAccessibility = AXIsProcessTrustedWithOptions(options)
    }

    func openAccessibilitySettings() {
        if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility") {
            NSWorkspace.shared.open(url)
        }
    }

    // MARK: Datos derivados para la UI

    var endOfDayAvailable: Bool {
        Self.endDate(for: .untilEndOfDay, from: now, endHour: endHour).map { $0 > now } ?? false
    }

    var remaining: TimeInterval? {
        endsAt.map { max(0, $0.timeIntervalSince(now)) }
    }

    // MARK: Bucle

    private func tick() {
        let current = Date()
        rollDayIfNeeded(current)
        hasAccessibility = AXIsProcessTrusted()
        launchAtLogin = SMAppService.mainApp.status == .enabled

        if isActive {
            activeSecondsToday += min(current.timeIntervalSince(lastTick), 5)

            if let end = endsAt, current >= end {
                pause()
            } else if hasAccessibility,
                      Self.secondsSinceLastInput() >= idleThreshold,
                      current.timeIntervalSince(lastNudge) >= minGapBetweenNudges {
                nudgeCursor()
                lastNudge = current
                nudgesToday += 1
            }
            saveStats()
        }
        lastTick = current
        now = current
    }

    // MARK: Mecánica

    private static func secondsSinceLastInput() -> TimeInterval {
        // kCGAnyInputEventType (~0): cualquier evento de teclado/ratón/trackpad.
        guard let any = CGEventType(rawValue: ~0) else { return 0 }
        return CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: any)
    }

    private func nudgeCursor() {
        guard let origin = CGEvent(source: nil)?.location else { return }
        let source = CGEventSource(stateID: .hidSystemState)
        let shifted = CGPoint(x: origin.x + 1, y: origin.y)
        for point in [shifted, origin] {
            CGEvent(mouseEventSource: source, mouseType: .mouseMoved,
                    mouseCursorPosition: point, mouseButton: .left)?
                .post(tap: .cghidEventTap)
        }
    }

    private func holdDisplayAwake(_ hold: Bool) {
        if hold, assertionID == 0 {
            IOPMAssertionCreateWithName(
                kIOPMAssertionTypePreventUserIdleDisplaySleep as CFString,
                IOPMAssertionLevel(kIOPMAssertionLevelOn),
                "Pulso te mantiene activo" as CFString,
                &assertionID)
        } else if !hold, assertionID != 0 {
            IOPMAssertionRelease(assertionID)
            assertionID = 0
        }
    }

    static func endDate(for d: KeepDuration, from date: Date, endHour: Int) -> Date? {
        switch d {
        case .forever: return nil
        case .oneHour: return date.addingTimeInterval(3600)
        case .twoHours: return date.addingTimeInterval(7200)
        case .fourHours: return date.addingTimeInterval(4 * 3600)
        case .untilEndOfDay:
            return Calendar.current.date(bySettingHour: endHour, minute: 0, second: 0, of: date)
        }
    }

    // MARK: Estadísticas del día

    private static func dayKey(_ d: Date) -> String {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: d)
        return "\(c.year!)-\(c.month!)-\(c.day!)"
    }

    private func loadStats() {
        if defaults.string(forKey: Keys.day) == Self.dayKey(Date()) {
            nudgesToday = defaults.integer(forKey: Keys.nudges)
            activeSecondsToday = defaults.double(forKey: Keys.seconds)
        } else {
            resetStats(Date())
        }
    }

    private func rollDayIfNeeded(_ d: Date) {
        if defaults.string(forKey: Keys.day) != Self.dayKey(d) { resetStats(d) }
    }

    private func resetStats(_ d: Date) {
        nudgesToday = 0
        activeSecondsToday = 0
        defaults.set(Self.dayKey(d), forKey: Keys.day)
        saveStats()
    }

    private func saveStats() {
        defaults.set(nudgesToday, forKey: Keys.nudges)
        defaults.set(activeSecondsToday, forKey: Keys.seconds)
    }

    deinit {
        timer?.invalidate()
        if assertionID != 0 { IOPMAssertionRelease(assertionID) }
    }
}
