import Foundation

/// Parámetros de comportamiento. Teams marca "Ausente" a los 5 min sin actividad,
/// así que los valores por defecto dejan mucho margen.
public struct PresenceConfiguration: Sendable {
    /// Segundos sin entrada del usuario antes de simular actividad.
    public var idleThreshold: TimeInterval
    /// Separación mínima entre dos simulaciones seguidas.
    public var minimumNudgeInterval: TimeInterval
    /// Cada cuánto se evalúa el estado.
    public var tickInterval: TimeInterval
    /// Hora de fin de jornada por defecto para `.untilEndOfDay`.
    public var defaultEndHour: Int

    public init(
        idleThreshold: TimeInterval = 60,
        minimumNudgeInterval: TimeInterval = 50,
        tickInterval: TimeInterval = 1,
        defaultEndHour: Int = 18
    ) {
        self.idleThreshold = idleThreshold
        self.minimumNudgeInterval = minimumNudgeInterval
        self.tickInterval = tickInterval
        self.defaultEndHour = defaultEndHour
    }

    public static let standard = PresenceConfiguration()
}
