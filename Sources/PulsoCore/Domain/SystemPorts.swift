import Foundation

// Puertos hacia el sistema operativo. El controlador solo conoce estos protocolos;
// las implementaciones reales viven en `Services/` y en las pruebas se sustituyen por dobles.

/// Cuánto tiempo lleva el usuario sin tocar teclado, ratón o trackpad.
public protocol IdleTimeProviding {
    func secondsSinceLastInput() -> TimeInterval
}

/// Genera una señal mínima de actividad del usuario.
public protocol ActivitySimulating {
    func simulateActivity()
}

/// Impide que la pantalla se apague por inactividad.
public protocol DisplaySleepPreventing: AnyObject {
    var isPreventing: Bool { get }
    func setPreventing(_ preventing: Bool)
}

/// Permiso de Accesibilidad, necesario para enviar eventos de ratón.
public protocol AccessibilityPermissionProviding {
    var isGranted: Bool { get }
    /// Muestra el diálogo del sistema si aún no se ha concedido. Devuelve el estado actual.
    @discardableResult func requestIfNeeded() -> Bool
    func openSystemSettings()
}

/// Registro de la app como elemento de inicio de sesión.
public protocol LaunchAtLoginManaging {
    var isEnabled: Bool { get }
    func setEnabled(_ enabled: Bool) throws
}

/// Persistencia de estadísticas y preferencias.
public protocol PresenceStore: AnyObject {
    func loadStats() -> DailyStats?
    func saveStats(_ stats: DailyStats)
    var endHour: Int? { get set }
}
