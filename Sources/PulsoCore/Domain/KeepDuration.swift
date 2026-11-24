import Foundation

/// Cuánto tiempo debe mantenerse activa la presencia.
public enum KeepDuration: Hashable, CaseIterable, Identifiable, Sendable {
    case forever
    case oneHour
    case twoHours
    case fourHours
    /// Hasta la hora de fin de jornada configurada (por defecto 18:00).
    case untilEndOfDay

    public var id: Self { self }

    /// Fecha en la que termina la sesión iniciada en `start`, o `nil` si no tiene límite.
    public func endDate(from start: Date, endHour: Int, calendar: Calendar = .current) -> Date? {
        switch self {
        case .forever: return nil
        case .oneHour: return start.addingTimeInterval(1 * 3600)
        case .twoHours: return start.addingTimeInterval(2 * 3600)
        case .fourHours: return start.addingTimeInterval(4 * 3600)
        case .untilEndOfDay:
            return calendar.date(bySettingHour: endHour, minute: 0, second: 0, of: start)
        }
    }

    /// `false` cuando la duración ya no tiene sentido (p. ej. "hasta 18:00" a las 19:00).
    public func isAvailable(at date: Date, endHour: Int, calendar: Calendar = .current) -> Bool {
        guard let end = endDate(from: date, endHour: endHour, calendar: calendar) else { return true }
        return end > date
    }
}
