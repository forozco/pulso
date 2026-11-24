import Foundation

/// Estadísticas del día en curso. Se reinician solas al cambiar de día.
public struct DailyStats: Codable, Equatable, Sendable {
    /// Día al que pertenecen, en formato `yyyy-MM-dd` (calendario local).
    public var day: String
    /// Veces que se simuló actividad.
    public var nudges: Int
    /// Segundos que la presencia estuvo activa.
    public var activeSeconds: TimeInterval

    public init(day: String, nudges: Int = 0, activeSeconds: TimeInterval = 0) {
        self.day = day
        self.nudges = nudges
        self.activeSeconds = activeSeconds
    }

    public static func empty(for date: Date, calendar: Calendar = .current) -> DailyStats {
        DailyStats(day: dayKey(for: date, calendar: calendar))
    }

    /// Devuelve estas mismas estadísticas si siguen siendo del día de `date`, o unas vacías si no.
    public func current(at date: Date, calendar: Calendar = .current) -> DailyStats {
        day == Self.dayKey(for: date, calendar: calendar) ? self : .empty(for: date, calendar: calendar)
    }

    public static func dayKey(for date: Date, calendar: Calendar = .current) -> String {
        let c = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
