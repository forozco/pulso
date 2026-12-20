import Combine
import Foundation
import os

/// Corazón de la app: mantiene la Mac despierta (y, en modo presencia, tu estado en verde)
/// mientras está encendido.
///
/// Cada `tick` (1 s por defecto):
/// 1. Reinicia las estadísticas si cambió el día.
/// 2. Si la sesión tiene fin y ya pasó, se pausa.
/// 3. En modo presencia, si el usuario lleva `idleThreshold` segundos sin actividad,
///    simula un movimiento mínimo.
///
/// No conoce SwiftUI ni APIs del sistema: todo entra por `PresenceDependencies`.
@MainActor
public final class PresenceController: ObservableObject {
    // MARK: Estado observable

    @Published public private(set) var isActive = false
    @Published public private(set) var duration: KeepDuration = .forever
    @Published public private(set) var mode: KeepMode
    @Published public private(set) var endsAt: Date?
    @Published public private(set) var stats: DailyStats
    @Published public private(set) var hasAccessibility: Bool
    @Published public private(set) var launchAtLogin: Bool
    @Published public private(set) var now: Date
    @Published public var endHour: Int {
        didSet { dependencies.store.endHour = endHour }
    }

    // MARK: Dependencias

    public let configuration: PresenceConfiguration
    private let dependencies: PresenceDependencies
    private let logger = Logger(subsystem: "com.fernando.pulso", category: "presence")

    // MARK: Estado interno

    private var timer: Timer?
    private var lastTick: Date
    private var lastNudge = Date.distantPast
    private var lastSave = Date.distantPast
    /// Evita sumar un salto enorme de "tiempo activo" tras dormir la Mac.
    private let maxCountedTickGap: TimeInterval = 5
    private let saveInterval: TimeInterval = 30

    public init(configuration: PresenceConfiguration = .standard, dependencies: PresenceDependencies) {
        self.configuration = configuration
        self.dependencies = dependencies
        let current = dependencies.clock()
        self.now = current
        self.lastTick = current
        self.stats = (dependencies.store.loadStats() ?? .empty(for: current)).current(at: current)
        self.endHour = dependencies.store.endHour ?? configuration.defaultEndHour
        self.mode = dependencies.store.mode ?? .presence
        self.hasAccessibility = dependencies.accessibility.isGranted
        self.launchAtLogin = dependencies.launchAtLogin.isEnabled
    }

    // MARK: Ciclo de vida

    /// Arranca el temporizador y activa la presencia (sin límite), como al abrir la app.
    public func launch() {
        startTicking()
        start(.forever)
    }

    /// Libera la aserción de energía y guarda estadísticas. Llamar al cerrar la app.
    public func shutdown() {
        stopTicking()
        dependencies.sleep.setPrevention(nil)
        persistStats()
    }

    public func startTicking() {
        guard timer == nil else { return }
        let timer = Timer(timeInterval: configuration.tickInterval, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        timer.tolerance = configuration.tickInterval * 0.2
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    public func stopTicking() {
        timer?.invalidate()
        timer = nil
    }

    // MARK: Acciones

    /// Pausa si está activo; si no, reanuda con la última duración elegida (si sigue disponible).
    public func toggle() {
        if isActive {
            pause()
        } else {
            start(isAvailable(duration) ? duration : .forever)
        }
    }

    /// Activa la presencia durante `duration`, reiniciando el temporizador de fin.
    public func start(_ duration: KeepDuration) {
        let current = dependencies.clock()
        self.duration = duration
        endsAt = duration.endDate(from: current, endHour: endHour)
        lastTick = current
        if !isActive {
            isActive = true
            dependencies.sleep.setPrevention(mode.sleepPrevention)
        }
        requestAccessibilityIfNeeded()
    }

    /// Cambia de modo. Si estaba en pausa, arranca con la última duración elegida;
    /// si ya estaba activo, solo cambia la aserción de energía sin tocar el temporizador.
    public func select(_ mode: KeepMode) {
        if mode != self.mode {
            self.mode = mode
            dependencies.store.mode = mode
            lastNudge = .distantPast
        }
        if isActive {
            dependencies.sleep.setPrevention(mode.sleepPrevention)
            requestAccessibilityIfNeeded()
        } else {
            toggle()
        }
    }

    public func pause() {
        guard isActive else { return }
        isActive = false
        endsAt = nil
        dependencies.sleep.setPrevention(nil)
        persistStats()
    }

    public func setLaunchAtLogin(_ enabled: Bool) {
        do {
            try dependencies.launchAtLogin.setEnabled(enabled)
        } catch {
            logger.error("No se pudo cambiar 'abrir al iniciar sesión': \(error.localizedDescription, privacy: .public)")
        }
        launchAtLogin = dependencies.launchAtLogin.isEnabled
    }

    public func requestAccessibility() {
        hasAccessibility = dependencies.accessibility.requestIfNeeded()
    }

    public func openAccessibilitySettings() {
        dependencies.accessibility.openSystemSettings()
    }

    // MARK: Consultas

    /// Si hay que mostrar el aviso de Accesibilidad: solo cuando el modo actual lo necesita.
    public var needsAccessibilityPrompt: Bool {
        mode.needsAccessibility && !hasAccessibility
    }

    public func isAvailable(_ duration: KeepDuration) -> Bool {
        duration.isAvailable(at: now, endHour: endHour)
    }

    /// Tiempo restante de la sesión, o `nil` si no tiene límite o está en pausa.
    public var remaining: TimeInterval? {
        endsAt.map { max(0, $0.timeIntervalSince(now)) }
    }

    // MARK: Bucle

    /// Un paso del bucle. Interno para poder probarlo sin temporizador.
    func tick() {
        let current = dependencies.clock()
        stats = stats.current(at: current)
        hasAccessibility = dependencies.accessibility.isGranted
        launchAtLogin = dependencies.launchAtLogin.isEnabled

        if isActive {
            stats.activeSeconds += min(max(current.timeIntervalSince(lastTick), 0), maxCountedTickGap)

            if let end = endsAt, current >= end {
                pause()
            } else if shouldNudge(at: current) {
                dependencies.activity.simulateActivity()
                lastNudge = current
                stats.nudges += 1
                persistStats()
            }

            if current.timeIntervalSince(lastSave) >= saveInterval { persistStats() }
        }

        lastTick = current
        now = current
    }

    private func requestAccessibilityIfNeeded() {
        guard mode.needsAccessibility, !dependencies.accessibility.isGranted else { return }
        hasAccessibility = dependencies.accessibility.requestIfNeeded()
    }

    private func shouldNudge(at date: Date) -> Bool {
        mode.simulatesActivity
            && hasAccessibility
            && dependencies.idleTime.secondsSinceLastInput() >= configuration.idleThreshold
            && date.timeIntervalSince(lastNudge) >= configuration.minimumNudgeInterval
    }

    private func persistStats() {
        dependencies.store.saveStats(stats)
        lastSave = dependencies.clock()
    }
}
